#include "lr_audio.h"

#include "lr_miniaudio.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <mutex>

namespace lr
{
    // ----------------------------------------------------------------------------------------------------------------
    // Ring
    // ----------------------------------------------------------------------------------------------------------------
    void Ring::allocate(std::size_t frames)
    {
        std::size_t cap = 1024;
        while (cap < frames) cap *= 2;
        if (cap != cap_)
        {
            data_.assign(cap * 2, 0);
            cap_ = cap;
        }
        clear();
    }

    void Ring::clear()
    {
        read_.store(0, std::memory_order_relaxed);
        write_.store(0, std::memory_order_release);
    }

    std::size_t Ring::count() const
    {
        const std::size_t w = write_.load(std::memory_order_acquire);
        return w - read_.load(std::memory_order_acquire);
    }

    std::size_t Ring::push(const std::int16_t* samples, std::size_t frames)
    {
        if (cap_ == 0) return 0;
        const std::size_t w = write_.load(std::memory_order_relaxed);
        const std::size_t n = std::min(frames, cap_ - (w - read_.load(std::memory_order_acquire)));
        const std::size_t at = w & (cap_ - 1);
        const std::size_t first = std::min(n, cap_ - at);
        std::memcpy(&data_[at * 2], samples, first * 4);
        if (n > first) std::memcpy(&data_[0], samples + first * 2, (n - first) * 4);
        write_.store(w + n, std::memory_order_release);
        return n;
    }

    std::size_t Ring::pop(std::int16_t* samples, std::size_t frames)
    {
        if (cap_ == 0) return 0;
        const std::size_t r = read_.load(std::memory_order_relaxed);
        const std::size_t n = std::min(frames, write_.load(std::memory_order_acquire) - r);
        const std::size_t at = r & (cap_ - 1);
        const std::size_t first = std::min(n, cap_ - at);
        std::memcpy(samples, &data_[at * 2], first * 4);
        if (n > first) std::memcpy(samples + first * 2, &data_[0], (n - first) * 4);
        read_.store(r + n, std::memory_order_release);
        return n;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Resampler
    // ----------------------------------------------------------------------------------------------------------------
    struct Resampler::Impl
    {
        ma_linear_resampler r{};
        bool ready = false;
        double ratio = 0;
        std::vector<std::int16_t> in;

        ~Impl()
        {
            if (ready) ma_linear_resampler_uninit(&r, nullptr);
        }
    };

    Resampler::Resampler() : impl_(std::make_unique<Impl>()) {}
    Resampler::~Resampler() = default;

    void Resampler::reset()
    {
        if (impl_->ready) ma_linear_resampler_reset(&impl_->r);
    }

    std::size_t Resampler::process(Ring& ring, double ratio, std::int16_t* out, std::size_t out_frames)
    {
        Impl& d = *impl_;
        ratio = std::clamp(ratio, 0.001, 64.0);
        constexpr ma_uint32 kUnit = 100000; // the ratio as two whole numbers
        if (!d.ready)
        {
            ma_linear_resampler_config c = ma_linear_resampler_config_init(ma_format_s16, 2, static_cast<ma_uint32>(ratio * kUnit + 0.5), kUnit);
            c.lpfOrder = 8;
            if (ma_linear_resampler_init(&c, nullptr, &d.r) != MA_SUCCESS) return 0;
            d.ready = true;
            d.ratio = ratio;
        }
        else if (std::abs(ratio - d.ratio) > d.ratio * 0.00005)
        {
            ma_linear_resampler_set_rate(&d.r, static_cast<ma_uint32>(ratio * kUnit + 0.5), kUnit);
            d.ratio = ratio;
        }
        std::size_t done = 0;
        while (done < out_frames)
        {
            const std::size_t want = std::min<std::size_t>(out_frames - done, 512);
            ma_uint64 need = 0;
            ma_linear_resampler_get_required_input_frame_count(&d.r, want, &need);
            if (d.in.size() < static_cast<std::size_t>(need) * 2) d.in.resize(static_cast<std::size_t>(need) * 2);
            const std::size_t got = need ? ring.pop(d.in.data(), static_cast<std::size_t>(need)) : 0;
            ma_uint64 in_count = got, out_count = want;
            if (ma_linear_resampler_process_pcm_frames(&d.r, d.in.data(), &in_count, out + done * 2, &out_count) != MA_SUCCESS) break;
            done += static_cast<std::size_t>(out_count);
            if (got < need || out_count == 0) break;
        }
        return done;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Voice
    // ----------------------------------------------------------------------------------------------------------------
    std::size_t Voice::target_frames() const
    {
        // faster or slower machines use up the sound at their speed
        const double s = std::max(0.1, speed.load(std::memory_order_relaxed));
        return static_cast<std::size_t>(rate.load(std::memory_order_relaxed) * (latency.load(std::memory_order_relaxed) + extra.load(std::memory_order_relaxed)) * s);
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Mixer
    // ----------------------------------------------------------------------------------------------------------------
    namespace
    {
        constexpr int kDeviceRate = 48000;

        std::mutex g_mutex; // guards g_voices and the device-thread fields of every voice
        std::vector<std::shared_ptr<Voice>> g_voices;
        std::atomic<float> g_master{1};

        // game's thread only
        ma_context g_context;
        ma_device g_device;
        bool g_open = false;
        bool g_failed = false;
        bool g_suspended = false;

        void mix_voice(Voice& v, float* out, std::size_t frames, float master)
        {
            const double rate = v.rate.load(std::memory_order_relaxed);
            const double speed = v.speed.load(std::memory_order_relaxed);
            const double target = static_cast<double>(std::max<std::size_t>(v.target_frames(), 64));
            const double count = static_cast<double>(v.ring.count());
            std::size_t got = 0;
            if (v.scratch.size() < frames * 2) v.scratch.resize(frames * 2);

            if (!v.playing && rate > 0 && speed > 0 && count >= target)
            {
                v.playing = true;
                v.fill = count;
                v.gain_l = v.gain_r = 0; // fades in
                v.last_l = v.last_r = 0;
                v.resampler.reset();
            }
            if (speed <= 0) v.playing = false; // paused
            if (v.playing)
            {
                // The game's clock, the machine's and the sound card's are never quite the same: play up to 0.5 % faster
                // or slower (nobody hears it) to keep the ring near its target
                v.fill += (count - v.fill) * 0.1;
                v.extra.store(std::max(0.0, v.extra.load(std::memory_order_relaxed) - static_cast<double>(frames) / kDeviceRate * 0.002), std::memory_order_relaxed);
                const double adjust = std::clamp((v.fill - target) / target, -1.0, 1.0) * 0.005;
                const std::size_t before = v.ring.count();
                got = v.resampler.process(v.ring, rate * speed * (1 + adjust) / kDeviceRate, v.scratch.data(), frames);
                v.consumed.fetch_add(before - std::min(before, v.ring.count()), std::memory_order_relaxed);
                if (got < frames)
                {
                    v.playing = false;
                    v.underruns.fetch_add(1, std::memory_order_relaxed);
                    // The game's steps are longer than what was ready (a slow or busy machine): keep more for a while.
                    // It goes back by 2 ms per second
                    v.extra.store(std::min(0.15, v.extra.load(std::memory_order_relaxed) + 0.03), std::memory_order_relaxed);
                }
            }

            const float volume = v.volume.load(std::memory_order_relaxed) * master / 32768.0f;
            const float pan = v.pan.load(std::memory_order_relaxed);
            const float to_l = volume * std::min(1.0f, 1.0f - pan);
            const float to_r = volume * std::min(1.0f, 1.0f + pan);
            for (std::size_t i = 0; i < got; ++i)
            {
                v.gain_l += (to_l - v.gain_l) * 0.003f;
                v.gain_r += (to_r - v.gain_r) * 0.003f;
                v.last_l = static_cast<float>(v.scratch[i * 2]) * v.gain_l;
                v.last_r = static_cast<float>(v.scratch[i * 2 + 1]) * v.gain_r;
                out[i * 2] += v.last_l;
                out[i * 2 + 1] += v.last_r;
            }
            // Ran empty: slide to silence instead of a click
            for (std::size_t i = got; i < frames && (v.last_l != 0 || v.last_r != 0); ++i)
            {
                v.last_l *= 0.99f;
                v.last_r *= 0.99f;
                if (std::abs(v.last_l) < 1e-5f) v.last_l = 0;
                if (std::abs(v.last_r) < 1e-5f) v.last_r = 0;
                out[i * 2] += v.last_l;
                out[i * 2 + 1] += v.last_r;
            }
        }

        void device_callback(ma_device*, void* output, const void*, ma_uint32 frames)
        {
            float* out = static_cast<float*>(output); // miniaudio hands it over silent, and clips it afterwards
            const std::lock_guard<std::mutex> lock(g_mutex);
            const float master = g_master.load(std::memory_order_relaxed);
            for (const auto& v : g_voices) mix_voice(*v, out, frames, master);
        }

        bool open_device()
        {
            if (g_open) return true;
            if (g_failed) return false;
            ma_context_config cc = ma_context_config_init();
            cc.coreaudio.sessionCategory = ma_ios_session_category_none; // GameMaker sets up the iOS audio session
            cc.coreaudio.noAudioSessionActivate = MA_TRUE;
            cc.coreaudio.noAudioSessionDeactivate = MA_TRUE; // closing would mute the game
            if (ma_context_init(nullptr, 0, &cc, &g_context) != MA_SUCCESS)
            {
                g_failed = true;
                return false;
            }
            ma_device_config dc = ma_device_config_init(ma_device_type_playback);
            dc.playback.format = ma_format_f32;
            dc.playback.channels = 2;
            dc.sampleRate = kDeviceRate;
            dc.dataCallback = device_callback;
            if (ma_device_init(&g_context, &dc, &g_device) != MA_SUCCESS)
            {
                ma_context_uninit(&g_context);
                g_failed = true;
                return false;
            }
            g_open = true;
            if (!g_suspended) ma_device_start(&g_device);
            return true;
        }
    }

    namespace mixer
    {
        bool add(const std::shared_ptr<Voice>& voice)
        {
            {
                const std::lock_guard<std::mutex> lock(g_mutex);
                if (std::find(g_voices.begin(), g_voices.end(), voice) == g_voices.end()) g_voices.push_back(voice);
            }
            return open_device();
        }

        void remove(const std::shared_ptr<Voice>& voice)
        {
            const std::lock_guard<std::mutex> lock(g_mutex);
            g_voices.erase(std::remove(g_voices.begin(), g_voices.end(), voice), g_voices.end());
        }

        void restart(const std::shared_ptr<Voice>& voice)
        {
            const std::lock_guard<std::mutex> lock(g_mutex);
            voice->ring.clear();
            voice->playing = false;
            voice->resampler.reset();
        }

        void set_master(float volume) { g_master.store(volume, std::memory_order_relaxed); }

        bool suspend(bool suspended)
        {
            if (suspended == g_suspended) return true;
            g_suspended = suspended;
            if (!g_open) return true;
            return (suspended ? ma_device_stop(&g_device) : ma_device_start(&g_device)) == MA_SUCCESS;
        }

        int device_rate() { return g_open ? kDeviceRate : 0; }

        void shutdown()
        {
            if (g_open)
            {
                ma_device_uninit(&g_device);
                ma_context_uninit(&g_context);
                g_open = false;
            }
            g_failed = false;
            g_suspended = false;
            const std::lock_guard<std::mutex> lock(g_mutex);
            g_voices.clear();
        }
    }
}
