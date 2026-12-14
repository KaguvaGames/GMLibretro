// Sound of the cores: one ring buffer per core (a Voice), one output device that mixes them.
//
// Threads: the game's thread pushes samples and changes settings; the device's thread takes them in Speaker mode.
// The ring is lock-free for that pair (one writer, one reader). Adding or removing a voice, or restarting one, takes
// the mixer's mutex, which the device's thread also holds while it mixes.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

namespace lr
{
    // Interleaved stereo s16, one writer and one reader
    class Ring
    {
    public:
        // Room for at least this many stereo samples. Not safe while the other side runs
        void allocate(std::size_t frames);
        void clear();
        std::size_t capacity() const { return cap_; }
        std::size_t count() const;
        // Writer: copies what fits, returns how many
        std::size_t push(const std::int16_t* samples, std::size_t frames);
        // Reader: copies up to frames out, returns how many
        std::size_t pop(std::int16_t* samples, std::size_t frames);

    private:
        std::vector<std::int16_t> data_;
        std::size_t cap_ = 0; // a power of two
        std::atomic<std::size_t> write_{0};
        std::atomic<std::size_t> read_{0};
    };

    // Rate conversion with a low-pass filter (some cores make 384000 samples per second)
    class Resampler
    {
    public:
        Resampler();
        ~Resampler();
        Resampler(const Resampler&) = delete;
        Resampler& operator=(const Resampler&) = delete;
        // Makes up to out_frames stereo samples from the ring. ratio = input rate / output rate. Returns how many
        std::size_t process(Ring& ring, double ratio, std::int16_t* out, std::size_t out_frames);
        void reset();

    private:
        struct Impl;
        std::unique_ptr<Impl> impl_;
    };

    struct Voice
    {
        Ring ring;
        std::atomic<double> rate{0};    // samples per second of the core
        std::atomic<double> speed{1};   // of libretro_update
        std::atomic<float> volume{1};
        std::atomic<float> pan{0};
        std::atomic<double> latency{0.064}; // seconds
        std::atomic<double> extra{0}; // added to the latency after the sound ran empty (device thread)
        std::atomic<std::uint32_t> underruns{0};
        std::atomic<std::uint64_t> consumed{0};

        // device thread only (or under the mixer's mutex)
        Resampler resampler;
        bool playing = false;
        double fill = 0;            // smoothed
        float gain_l = 0, gain_r = 0;
        float last_l = 0, last_r = 0; // fades out from here when the ring runs empty
        std::vector<std::int16_t> scratch;

        std::size_t target_frames() const;
    };

    namespace mixer
    {
        // Opens the device when needed and adds the voice. false: no device could be opened (the voice stays silent)
        bool add(const std::shared_ptr<Voice>& voice);
        void remove(const std::shared_ptr<Voice>& voice);
        // Empties the voice and makes it wait for its latency again
        void restart(const std::shared_ptr<Voice>& voice);
        void set_master(float volume);
        bool suspend(bool suspended);
        int device_rate(); // 0 = not open
        void shutdown();
    }
}
