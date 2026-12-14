#include "lr_core.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <exception>
#include <typeinfo>
#include <utility>

#if !defined(_MSC_VER)
#include <cxxabi.h>
#endif
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace lr
{
    namespace
    {
        std::int32_t g_code = kOk;
        std::string g_message;

        std::string str(const char* s) { return s ? std::string(s) : std::string(); }

#if defined(_MSC_VER)
        std::string foreign_exception() { return {}; }
#else
        // In a catch (...): the text of an exception whose type comes from another copy of the C++ runtime. Android's
        // cores have their own, and there catch (const std::exception&) doesn't recognise theirs: the linker keeps the
        // libraries' types apart, and they are compared by address. The names are the same, and what() is the core's own
        // virtual function. Both runtimes (libc++abi, libstdc++) follow the Itanium C++ ABI, which fixes these layouts
        std::string foreign_exception()
        {
            const std::exception_ptr current = std::current_exception();
            void* object = nullptr;
            static_assert(sizeof(current) == sizeof(object), "an exception_ptr is a pointer to the object");
            std::memcpy(&object, &current, sizeof(object));
            const std::type_info* type = abi::__cxa_current_exception_type();
            if (!object || !type) return {};
            const std::string thrown = type->name();
            // Up through the classes with one base, until std::exception (it then is at the object's start)
            for (int depth = 0; type && depth < 16; ++depth)
            {
                if (std::strcmp(type->name(), typeid(std::exception).name()) == 0)
                {
                    const char* text = static_cast<const std::exception*>(object)->what();
                    return text ? text : thrown;
                }
                if (std::strcmp(typeid(*type).name(), "N10__cxxabiv120__si_class_type_infoE") != 0) break;
                // __si_class_type_info: the virtual table, the name, the base's type
                const void* fields[3];
                std::memcpy(fields, static_cast<const void*>(type), sizeof(fields));
                type = static_cast<const std::type_info*>(fields[2]);
            }
            return "type " + thrown;
        }
#endif

        std::string lower(std::string s)
        {
            for (char& c : s)
                if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
            return s;
        }

        // "gb|GBC" -> { "gb", "gbc" }
        std::vector<std::string> split(const std::string& s, char by)
        {
            std::vector<std::string> out;
            std::size_t at = 0;
            while (at <= s.size())
            {
                std::size_t end = s.find(by, at);
                if (end == std::string::npos) end = s.size();
                if (end > at) out.push_back(s.substr(at, end - at));
                at = end + 1;
            }
            return out;
        }

        std::string extension_of(const std::string& path)
        {
            const std::string name = file_name(path);
            const std::size_t dot = name.find_last_of('.');
            return dot == std::string::npos ? std::string() : lower(name.substr(dot + 1));
        }

        // ------------------------------------------------------------------------------------------------------------
        // Trampolines. libretro's callbacks have no user pointer, and some cores call them from threads of their own, so
        // each of the 16 slots has its own set of functions that know which core they belong to.
        // ------------------------------------------------------------------------------------------------------------
        std::array<std::atomic<Core*>, kMaxCores> g_slots{};

        template<int N>
        struct Slot
        {
            static bool RETRO_CALLCONV environment(unsigned cmd, void* data)
            {
                Core* c = g_slots[N].load();
                return c && c->on_environment(cmd, data);
            }
            static void RETRO_CALLCONV video(const void* data, unsigned w, unsigned h, std::size_t pitch)
            {
                if (Core* c = g_slots[N].load()) c->on_video(data, w, h, pitch);
            }
            static void RETRO_CALLCONV sample(std::int16_t l, std::int16_t r)
            {
                if (Core* c = g_slots[N].load()) c->on_audio_sample(l, r);
            }
            static std::size_t RETRO_CALLCONV batch(const std::int16_t* data, std::size_t frames)
            {
                Core* c = g_slots[N].load();
                return c ? c->on_audio_batch(data, frames) : frames;
            }
            static void RETRO_CALLCONV poll() {}
            static std::int16_t RETRO_CALLCONV input(unsigned port, unsigned device, unsigned index, unsigned id)
            {
                Core* c = g_slots[N].load();
                return c ? c->on_input_state(port, device, index, id) : std::int16_t{0};
            }
            static void RETRO_CALLCONV log(retro_log_level level, const char* fmt, ...)
            {
                Core* c = g_slots[N].load();
                if (!c || !fmt) return;
                char text[4096];
                va_list args;
                va_start(args, fmt);
                std::vsnprintf(text, sizeof(text), fmt, args);
                va_end(args);
                c->on_log(level, text);
            }
            static bool RETRO_CALLCONV rumble(unsigned port, retro_rumble_effect effect, std::uint16_t strength)
            {
                Core* c = g_slots[N].load();
                return c && c->on_rumble(port, effect, strength);
            }
        };

        struct SlotFunctions
        {
            retro_environment_t environment;
            retro_video_refresh_t video;
            retro_audio_sample_t sample;
            retro_audio_sample_batch_t batch;
            retro_input_poll_t poll;
            retro_input_state_t input;
            retro_log_printf_t log;
            retro_set_rumble_state_t rumble;
        };

        template<int... N>
        std::array<SlotFunctions, sizeof...(N)> make_slots(std::integer_sequence<int, N...>)
        {
            return {{{Slot<N>::environment, Slot<N>::video, Slot<N>::sample, Slot<N>::batch, Slot<N>::poll, Slot<N>::input,
                      Slot<N>::log, Slot<N>::rumble}...}};
        }

        const std::array<SlotFunctions, kMaxCores> kSlots = make_slots(std::make_integer_sequence<int, kMaxCores>());

        // ------------------------------------------------------------------------------------------------------------
        // Performance interface (some cores refuse to work without it)
        // ------------------------------------------------------------------------------------------------------------
        retro_time_t RETRO_CALLCONV perf_usec()
        {
            return std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now().time_since_epoch()).count();
        }
        retro_perf_tick_t RETRO_CALLCONV perf_counter()
        {
            return static_cast<retro_perf_tick_t>(std::chrono::steady_clock::now().time_since_epoch().count());
        }
        std::uint64_t RETRO_CALLCONV perf_features()
        {
#if defined(_M_X64) || defined(__x86_64__)
            return RETRO_SIMD_SSE | RETRO_SIMD_SSE2; // what every x64 CPU has
#elif defined(_M_ARM64) || defined(__aarch64__)
            return RETRO_SIMD_NEON | RETRO_SIMD_ASIMD;
#else
            return 0;
#endif
        }
        void RETRO_CALLCONV perf_register(retro_perf_counter* c)
        {
            if (c) c->registered = true;
        }
        void RETRO_CALLCONV perf_start(retro_perf_counter* c)
        {
            if (c)
            {
                c->call_cnt++;
                c->start = perf_counter();
            }
        }
        void RETRO_CALLCONV perf_stop(retro_perf_counter* c)
        {
            if (c) c->total += perf_counter() - c->start;
        }
        void RETRO_CALLCONV perf_log() {}

        const char* hardware_name(retro_hw_context_type t)
        {
            switch (t)
            {
                case RETRO_HW_CONTEXT_OPENGL:
                case RETRO_HW_CONTEXT_OPENGL_CORE: return "OpenGL";
                case RETRO_HW_CONTEXT_OPENGLES2:
                case RETRO_HW_CONTEXT_OPENGLES3:
                case RETRO_HW_CONTEXT_OPENGLES_VERSION: return "OpenGL ES";
                case RETRO_HW_CONTEXT_VULKAN: return "Vulkan";
                case RETRO_HW_CONTEXT_D3D9:
                case RETRO_HW_CONTEXT_D3D10:
                case RETRO_HW_CONTEXT_D3D11:
                case RETRO_HW_CONTEXT_D3D12: return "Direct3D";
                default: return "a GPU context";
            }
        }
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Errors and settings
    // ----------------------------------------------------------------------------------------------------------------
    std::int32_t fail(std::int32_t code, std::string message)
    {
        g_code = code;
        g_message = std::move(message);
        return code;
    }
    std::int32_t ok()
    {
        g_code = kOk;
        g_message.clear();
        return kOk;
    }
    std::int32_t last_code() { return g_code; }
    const std::string& last_message() { return g_message; }

    Settings& settings()
    {
        static Settings s;
        return s;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Loading
    // ----------------------------------------------------------------------------------------------------------------
    Core::Core(std::int32_t id, int slot) : id_(id), slot_(slot), voice_(std::make_shared<Voice>())
    {
        devices_.fill(-1);
        g_slots[static_cast<std::size_t>(slot_)].store(this);
    }

    Core::~Core()
    {
        content_unload();
        if (inited_ && !broken_)
        {
            guard("retro_deinit", [&] { api_.deinit(); });
        }
        mixer::remove(voice_);
        // The library goes first: a core that still has threads must not find its slot taken by another one
        lib_.close();
        g_slots[static_cast<std::size_t>(slot_)].store(nullptr);
    }

    template<class F>
    std::int32_t Core::guard(const char* where, F&& f)
    {
        try
        {
            f();
            return kOk;
        }
        catch (const std::exception& e)
        {
            broken_ = true;
            return fail(kCoreException, std::string("the core threw an exception in ") + where + ": " + e.what());
        }
        catch (...)
        {
            broken_ = true;
            const std::string what = foreign_exception();
            return fail(kCoreException, std::string("the core threw an exception in ") + where + (what.empty() ? "" : ": ") + what);
        }
    }

    std::int32_t Core::broken(const char* where)
    {
        return fail(kCoreException, std::string(where) + ": this core threw an exception before: unload it");
    }

    bool Core::bind(Library& lib, Api& api, std::string& missing)
    {
        const auto get = [&](auto& f, const char* name) {
            void* s = lib.symbol(name);
            if (!s) missing += (missing.empty() ? "" : ", ") + std::string(name);
            std::memcpy(&f, &s, sizeof(s)); // an object pointer to a function pointer
        };
        get(api.init, "retro_init");
        get(api.deinit, "retro_deinit");
        get(api.api_version, "retro_api_version");
        get(api.get_system_info, "retro_get_system_info");
        get(api.get_system_av_info, "retro_get_system_av_info");
        get(api.set_environment, "retro_set_environment");
        get(api.set_video_refresh, "retro_set_video_refresh");
        get(api.set_audio_sample, "retro_set_audio_sample");
        get(api.set_audio_sample_batch, "retro_set_audio_sample_batch");
        get(api.set_input_poll, "retro_set_input_poll");
        get(api.set_input_state, "retro_set_input_state");
        get(api.set_controller_port_device, "retro_set_controller_port_device");
        get(api.reset, "retro_reset");
        get(api.run, "retro_run");
        get(api.serialize_size, "retro_serialize_size");
        get(api.serialize, "retro_serialize");
        get(api.unserialize, "retro_unserialize");
        get(api.cheat_reset, "retro_cheat_reset");
        get(api.cheat_set, "retro_cheat_set");
        get(api.load_game, "retro_load_game");
        get(api.unload_game, "retro_unload_game");
        get(api.get_memory_data, "retro_get_memory_data");
        get(api.get_memory_size, "retro_get_memory_size");
        return missing.empty();
    }

    SystemInfo Core::read_info(const Api& api)
    {
        retro_system_info si{};
        api.get_system_info(&si);
        SystemInfo info;
        info.name = str(si.library_name);
        info.version = str(si.library_version);
        for (const std::string& e : split(str(si.valid_extensions), '|')) info.extensions.push_back(lower(e));
        info.need_fullpath = si.need_fullpath;
        info.block_extract = si.block_extract;
        return info;
    }

    std::int32_t Core::probe(const std::string& path, SystemInfo& info, std::string& real_path)
    {
        Library lib;
        std::string error;
        if (!lib.open(path, false, settings().dirs[kDirTemp], error)) return fail(kLoadFailed, "could not load " + path + ": " + error);
        Api api;
        if (!bind(lib, api, error)) return fail(kNotACore, path + " is not a libretro core: it has no " + error);
        if (api.api_version() != RETRO_API_VERSION) return fail(kNotACore, path + " speaks another libretro API version");
        info = read_info(api);
        real_path = lib.path();
        return ok();
    }

    std::int32_t Core::load(const std::string& path, bool separate)
    {
        std::string error;
        if (!lib_.open(path, separate, settings().dirs[kDirTemp], error)) return fail(kLoadFailed, "could not load " + path + ": " + error);
        if (!bind(lib_, api_, error)) return fail(kNotACore, path + " is not a libretro core: it has no " + error);
        source_path_ = separate ? path : lib_.path();
        const SlotFunctions& s = kSlots[static_cast<std::size_t>(slot_)];
        bool version_ok = true;
        const std::int32_t r = guard("loading", [&] {
            if (api_.api_version() != RETRO_API_VERSION)
            {
                version_ok = false;
                return;
            }
            info_ = read_info(api_);
            api_.set_environment(s.environment);
            api_.init();
            inited_ = true;
            api_.set_video_refresh(s.video);
            api_.set_audio_sample(s.sample);
            api_.set_audio_sample_batch(s.batch);
            api_.set_input_poll(s.poll);
            api_.set_input_state(s.input);
        });
        if (r != kOk) return r;
        if (!version_ok) return fail(kNotACore, path + " speaks another libretro API version");
        return ok();
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Content
    // ----------------------------------------------------------------------------------------------------------------
    bool Core::needs_file(const std::string& extension) const
    {
        for (const Override& o : overrides_)
            if (std::find(o.extensions.begin(), o.extensions.end(), extension) != o.extensions.end()) return o.need_fullpath;
        return info_.need_fullpath;
    }

    std::int32_t Core::content_file(const std::string& path)
    {
        if (broken_) return broken("libretro_content_load");
        std::vector<std::uint8_t> data;
        if (!file_exists(path)) return fail(kFileNotFound, "file not found: " + path);
        if (!needs_file(extension_of(path)) && !read_file(path, data)) return fail(kFileNotFound, "could not read " + path);
        content_unload();
        return start_content(path, true, std::move(data));
    }

    std::int32_t Core::content_memory(const void* data, std::size_t size, const std::string& name)
    {
        if (broken_) return broken("libretro_content_load_buffer");
        const std::uint8_t* bytes = static_cast<const std::uint8_t*>(data);
        content_unload();
        if (needs_file(extension_of(name)))
        {
            // This core opens the file itself: give it one
            const std::string dir = settings().dirs[kDirTemp] + "/core" + std::to_string(id_);
            const std::string path = dir + "/" + file_name(name);
            if (!make_dir(dir) || !write_file(path, data, size)) return fail(kFileFailed, "could not write " + path);
            content_copy_ = path;
            return start_content(path, true, {});
        }
        return start_content(file_name(name), false, std::vector<std::uint8_t>(bytes, bytes + size));
    }

    std::int32_t Core::content_none()
    {
        if (broken_) return broken("libretro_content_load_none");
        if (!no_game_) return fail(kNeedsContent, info_.name + " can't start without a game");
        content_unload();
        return start_content("", false, {});
    }

    std::int32_t Core::start_content(const std::string& path, bool real_file, std::vector<std::uint8_t>&& data)
    {
        content_ = std::move(data);
        content_path_ = path;
        const std::string file = file_name(path);
        content_ext_ = extension_of(path);
        const std::size_t dot = file.find_last_of('.');
        content_name_ = dot == std::string::npos ? file : file.substr(0, dot);
        content_dir_ = real_file && path.size() > file.size() ? path.substr(0, path.size() - file.size() - 1) : std::string();

        info_ext_ = {};
        info_ext_.full_path = real_file ? content_path_.c_str() : nullptr;
        info_ext_.dir = content_dir_.c_str();
        info_ext_.name = content_name_.c_str();
        info_ext_.ext = content_ext_.c_str();
        info_ext_.data = content_.empty() ? nullptr : content_.data();
        info_ext_.size = content_.size();
        info_ext_.persistent_data = !content_.empty(); // kept until the game is unloaded

        set_core_error({});
        hw_refused_ = false;
        frames_run_ = 0;
        frame_ = 0;
        width_ = height_ = 0;
        rotation_ = 0;
        clock_ = 0;
        audio_produced_ = audio_dropped_ = 0;
        samples_.clear();
        for (PortInput& p : ports_) p.rumble[0] = p.rumble[1] = std::uint16_t{0};

        retro_game_info gi{};
        gi.path = content_path_.c_str();
        gi.data = info_ext_.data;
        gi.size = content_.size();
        bool accepted = false;
        std::int32_t r = guard("retro_load_game", [&] { accepted = api_.load_game(path.empty() ? nullptr : &gi); });
        if (r == kOk && !accepted)
        {
            std::string why = path.empty() ? info_.name + " did not start" : info_.name + " refused " + file;
            if (hw_refused_) why += " (it needs hardware rendering, which GMLibretro does not give)";
            else if (const std::string said = core_error(); !said.empty()) why += ": " + said;
            r = fail(kContentRefused, why);
        }
        if (r != kOk)
        {
            if (!content_copy_.empty()) delete_file(content_copy_);
            content_copy_.clear();
            content_.clear();
            info_ext_ = {};
            return r;
        }
        loaded_ = true;
        retro_system_av_info av{};
        r = guard("retro_get_system_av_info", [&] {
            api_.get_system_av_info(&av);
            apply_av(av);
            for (unsigned i = 0; i < kPorts; ++i)
                if (devices_[i] >= 0) api_.set_controller_port_device(i, static_cast<unsigned>(devices_[i]));
        });
        if (r != kOk) return r;
        if (audio_callback_.set_state) guard("audio_set_state", [&] { audio_callback_.set_state(true); });
        update_option_visibility();
        return broken_ ? g_code : ok();
    }

    void Core::content_unload()
    {
        if (!loaded_) return;
        loaded_ = false;
        mixer::remove(voice_);
        if (!broken_)
        {
            if (audio_callback_.set_state) guard("audio_set_state", [&] { audio_callback_.set_state(false); });
            if (!broken_) guard("retro_unload_game", [&] { api_.unload_game(); });
        }
        if (!content_copy_.empty()) delete_file(content_copy_);
        content_copy_.clear();
        content_.clear();
        content_.shrink_to_fit();
        info_ext_ = {};
        av_ = {};
        picture_.clear();
        width_ = height_ = 0;
        format_ = RETRO_PIXEL_FORMAT_0RGB1555;
        descriptions_.clear();
        disc_ = {};
        audio_callback_ = {};
        frame_time_ = {};
        buffer_status_ = nullptr;
        min_latency_ = 0;
        voice_->ring.clear();
    }

    void Core::apply_av(const retro_system_av_info& av)
    {
        av_.geometry = av.geometry;
        av_.fps = av.timing.fps > 0 && av.timing.fps < 1000 ? av.timing.fps : 60.0;
        av_.sample_rate = av.timing.sample_rate >= 1000 && av.timing.sample_rate < 10000000 ? av.timing.sample_rate : 48000.0;
        mixer::remove(voice_); // the ring is about to change
        voice_->rate = av_.sample_rate;
        voice_->ring.allocate(static_cast<std::size_t>(av_.sample_rate * 0.8));
        mixer::restart(voice_);
        if (audio_mode_ == 1) mixer::add(voice_);
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Running
    // ----------------------------------------------------------------------------------------------------------------
    void Core::run_one()
    {
        for (PortInput& p : ports_)
        {
            const double x = std::trunc(std::clamp(p.mouse_dx, -32767.0, 32767.0)), y = std::trunc(std::clamp(p.mouse_dy, -32767.0, 32767.0));
            p.mouse_x = static_cast<std::int16_t>(x);
            p.mouse_y = static_cast<std::int16_t>(y);
            p.mouse_dx -= x;
            p.mouse_dy -= y;
        }
        if (frame_time_.callback) frame_time_.callback(frame_time_.reference > 0 ? frame_time_.reference : static_cast<retro_usec_t>(1000000.0 / av_.fps));
        if (buffer_status_)
        {
            const bool active = audio_mode_ == 1 && mixer::device_rate() > 0;
            const double target = static_cast<double>(std::max<std::size_t>(1, voice_->target_frames()));
            const double fill = static_cast<double>(voice_->ring.count()) / (target * 2);
            buffer_status_(active, static_cast<unsigned>(std::clamp(fill, 0.0, 1.0) * 100), active && frames_run_ > 30 && fill < 0.125);
        }
        api_.run();
        if (audio_callback_.callback) audio_callback_.callback();
        flush_samples();
        ++frames_run_;
        for (PortInput& p : ports_) p.mouse_wheel = 0;
    }

    std::int32_t Core::run(int frames)
    {
        if (broken_) return broken("libretro_run");
        if (!loaded_) return fail(kNoContent, "no game is running in this core");
        audio_peak_ = 0;
        const std::int32_t r = guard("retro_run", [&] {
            for (int i = 0; i < frames; ++i) run_one();
        });
        if (r != kOk) return r;
        ok();
        return frames;
    }

    std::int32_t Core::update(double seconds)
    {
        if (broken_) return broken("libretro_update");
        if (!loaded_) return fail(kNoContent, "no game is running in this core");
        clock_ += std::clamp(seconds, 0.0, 1.0) * speed_ * av_.fps;
        int frames = static_cast<int>(std::floor(clock_ + 1e-6));
        const int most = static_cast<int>(6 * std::max(1.0, speed_));
        if (frames > most)
        {
            frames = most;
            clock_ = 0; // a hitch: don't try to catch up
        }
        else clock_ = std::max(0.0, clock_ - frames);
        if (frames == 0)
        {
            ok();
            return 0;
        }
        return run(frames);
    }

    void Core::set_speed(double speed)
    {
        speed_ = speed;
        voice_->speed = speed;
    }

    std::int32_t Core::reset()
    {
        if (broken_) return broken("libretro_core_reset");
        if (!loaded_) return fail(kNoContent, "no game is running in this core");
        const std::int32_t r = guard("retro_reset", [&] { api_.reset(); });
        return r == kOk ? ok() : r;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Video
    // ----------------------------------------------------------------------------------------------------------------
    void Core::on_video(const void* data, unsigned width, unsigned height, std::size_t pitch)
    {
        // null: the same picture again. RETRO_HW_FRAME_BUFFER_VALID can't come, no GPU context is ever given
        if (!data || data == RETRO_HW_FRAME_BUFFER_VALID || width == 0 || height == 0 || width > 16384 || height > 16384) return;
        const std::size_t row = static_cast<std::size_t>(width) * (format_ == RETRO_PIXEL_FORMAT_XRGB8888 ? 4u : 2u);
        picture_.resize(row * height);
        const std::uint8_t* from = static_cast<const std::uint8_t*>(data);
        for (unsigned y = 0; y < height; ++y) std::memcpy(&picture_[row * y], from + pitch * y, row);
        picture_format_ = format_;
        const bool changed = width != width_ || height != height_;
        width_ = width;
        height_ = height;
        ++frame_;
        if (changed && frame_ > 1) send_event(EventType::VideoChanged, id_, 0, 0, "");
    }

    void Core::convert(std::uint8_t* out, bool bgra) const
    {
        const std::size_t count = static_cast<std::size_t>(width_) * height_;
        const std::size_t ri = bgra ? 2 : 0, bi = bgra ? 0 : 2;
        const auto put = [&](std::size_t i, unsigned r, unsigned g, unsigned b) {
            std::uint8_t* p = out + i * 4;
            p[ri] = static_cast<std::uint8_t>(r);
            p[1] = static_cast<std::uint8_t>(g);
            p[bi] = static_cast<std::uint8_t>(b);
            p[3] = 255;
        };
        // 5 and 6 bits are stretched over 0-255 by repeating their top bits, so white stays white
        if (picture_format_ == RETRO_PIXEL_FORMAT_XRGB8888)
        {
            for (std::size_t i = 0; i < count; ++i)
            {
                std::uint32_t v;
                std::memcpy(&v, &picture_[i * 4], 4);
                put(i, (v >> 16) & 255, (v >> 8) & 255, v & 255);
            }
        }
        else if (picture_format_ == RETRO_PIXEL_FORMAT_RGB565)
        {
            for (std::size_t i = 0; i < count; ++i)
            {
                std::uint16_t v;
                std::memcpy(&v, &picture_[i * 2], 2);
                const unsigned r = (v >> 11) & 31u, g = (v >> 5) & 63u, b = v & 31u;
                put(i, r << 3 | r >> 2, g << 2 | g >> 4, b << 3 | b >> 2);
            }
        }
        else
        {
            for (std::size_t i = 0; i < count; ++i)
            {
                std::uint16_t v;
                std::memcpy(&v, &picture_[i * 2], 2);
                const unsigned r = (v >> 10) & 31u, g = (v >> 5) & 31u, b = v & 31u;
                put(i, r << 3 | r >> 2, g << 3 | g >> 2, b << 3 | b >> 2);
            }
        }
    }

    std::uint32_t Core::hash() const
    {
        static const std::array<std::uint32_t, 256> table = [] {
            std::array<std::uint32_t, 256> t{};
            for (std::uint32_t i = 0; i < 256; ++i)
            {
                std::uint32_t c = i;
                for (int k = 0; k < 8; ++k) c = c & 1 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
                t[i] = c;
            }
            return t;
        }();
        std::vector<std::uint8_t> rgba(static_cast<std::size_t>(width_) * height_ * 4);
        convert(rgba.data(), false);
        std::uint32_t c = 0xFFFFFFFFu;
        for (const std::uint8_t b : rgba) c = table[(c ^ b) & 255] ^ (c >> 8);
        return c ^ 0xFFFFFFFFu;
    }

    void Core::set_geometry(const retro_game_geometry& g)
    {
        const unsigned mw = av_.geometry.max_width, mh = av_.geometry.max_height;
        av_.geometry = g;
        av_.geometry.max_width = std::max(mw, g.base_width); // SET_GEOMETRY can't change the largest size
        av_.geometry.max_height = std::max(mh, g.base_height);
        send_event(EventType::VideoChanged, id_, 0, 0, "");
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Audio
    // ----------------------------------------------------------------------------------------------------------------
    void Core::on_audio_sample(std::int16_t left, std::int16_t right)
    {
        samples_.push_back(left);
        samples_.push_back(right);
        if (samples_.size() >= 2048) flush_samples();
    }

    std::size_t Core::on_audio_batch(const std::int16_t* data, std::size_t frames)
    {
        flush_samples();
        if (data) push_audio(data, frames);
        return frames; // always takes everything: the machine must not wait
    }

    void Core::flush_samples()
    {
        if (samples_.empty()) return;
        push_audio(samples_.data(), samples_.size() / 2);
        samples_.clear();
    }

    void Core::push_audio(const std::int16_t* data, std::size_t frames)
    {
        audio_produced_ += frames;
        for (std::size_t i = 0; i < frames * 2; ++i) audio_peak_ = std::max(audio_peak_, std::abs(static_cast<int>(data[i])));
        if (audio_mode_ == 0) return;
        std::size_t room = frames;
        if (audio_mode_ == 1)
        {
            // More than three times the latency waiting: the game runs the machine faster than real time. Don't let
            // the sound fall behind the picture
            const std::size_t most = std::max(voice_->target_frames() * 3, voice_->target_frames() + static_cast<std::size_t>(av_.sample_rate / av_.fps * 3));
            const std::size_t now = voice_->ring.count();
            room = now >= most ? 0 : std::min(frames, most - now);
        }
        audio_dropped_ += frames - voice_->ring.push(data, room);
    }

    std::int32_t Core::set_audio_mode(int mode)
    {
        audio_mode_ = mode;
        mixer::remove(voice_);
        mixer::restart(voice_);
        read_resampler_.reset();
        if (mode == 1 && loaded_) mixer::add(voice_);
        return ok();
    }

    void Core::set_latency(double seconds)
    {
        latency_ = seconds;
        voice_->latency = std::max(latency_, min_latency_);
    }

    std::size_t Core::read_audio(std::int16_t* out, std::size_t frames, int channels, int rate)
    {
        std::int16_t* to = out;
        if (channels == 1)
        {
            read_scratch_.resize(frames * 2);
            to = read_scratch_.data();
        }
        const std::size_t before = voice_->ring.count();
        const std::size_t n = rate == 0 || std::abs(rate - av_.sample_rate) < 0.01
            ? voice_->ring.pop(to, frames)
            : read_resampler_.process(voice_->ring, av_.sample_rate / rate, to, frames);
        voice_->consumed += before - voice_->ring.count();
        if (channels == 1)
            for (std::size_t i = 0; i < n; ++i) out[i] = static_cast<std::int16_t>((static_cast<int>(to[i * 2]) + to[i * 2 + 1]) / 2);
        return n;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Input
    // ----------------------------------------------------------------------------------------------------------------
    std::int16_t Core::on_input_state(unsigned port, unsigned device, unsigned index, unsigned id)
    {
        if (port >= kPorts) return 0;
        const PortInput& p = ports_[port];
        const auto yes = [](bool b) { return static_cast<std::int16_t>(b ? 1 : 0); };
        switch (device & RETRO_DEVICE_MASK)
        {
            case RETRO_DEVICE_JOYPAD:
                if (id == RETRO_DEVICE_ID_JOYPAD_MASK) return static_cast<std::int16_t>(p.joypad);
                return yes(id < 16 && (p.joypad >> id & 1));
            case RETRO_DEVICE_ANALOG:
                if (index == RETRO_DEVICE_INDEX_ANALOG_BUTTON) return id < 16 ? p.buttons[id] : std::int16_t{0};
                return index < 2 && id < 2 ? p.sticks[index][id] : std::int16_t{0};
            case RETRO_DEVICE_MOUSE:
            {
                const std::uint32_t wheel = p.mouse_buttons | p.mouse_wheel;
                switch (id)
                {
                    case RETRO_DEVICE_ID_MOUSE_X: return p.mouse_x;
                    case RETRO_DEVICE_ID_MOUSE_Y: return p.mouse_y;
                    case RETRO_DEVICE_ID_MOUSE_LEFT: return yes(p.mouse_buttons & 1);
                    case RETRO_DEVICE_ID_MOUSE_RIGHT: return yes(p.mouse_buttons & 2);
                    case RETRO_DEVICE_ID_MOUSE_MIDDLE: return yes(p.mouse_buttons & 4);
                    case RETRO_DEVICE_ID_MOUSE_BUTTON_4: return yes(p.mouse_buttons & 8);
                    case RETRO_DEVICE_ID_MOUSE_BUTTON_5: return yes(p.mouse_buttons & 16);
                    case RETRO_DEVICE_ID_MOUSE_WHEELUP: return yes(wheel & 32);
                    case RETRO_DEVICE_ID_MOUSE_WHEELDOWN: return yes(wheel & 64);
                    case RETRO_DEVICE_ID_MOUSE_HORIZ_WHEELUP: return yes(wheel & 128);
                    case RETRO_DEVICE_ID_MOUSE_HORIZ_WHEELDOWN: return yes(wheel & 256);
                    default: return 0;
                }
            }
            case RETRO_DEVICE_LIGHTGUN:
                switch (id)
                {
                    case RETRO_DEVICE_ID_LIGHTGUN_SCREEN_X: return p.gun_x;
                    case RETRO_DEVICE_ID_LIGHTGUN_SCREEN_Y: return p.gun_y;
                    case RETRO_DEVICE_ID_LIGHTGUN_IS_OFFSCREEN: return yes(p.gun_outside);
                    case RETRO_DEVICE_ID_LIGHTGUN_TRIGGER: return yes(p.gun_buttons & 1);
                    case RETRO_DEVICE_ID_LIGHTGUN_RELOAD: return yes(p.gun_buttons & 2);
                    case RETRO_DEVICE_ID_LIGHTGUN_AUX_A: return yes(p.gun_buttons & 4);
                    case RETRO_DEVICE_ID_LIGHTGUN_AUX_B: return yes(p.gun_buttons & 8);
                    case RETRO_DEVICE_ID_LIGHTGUN_AUX_C: return yes(p.gun_buttons & 16);
                    case RETRO_DEVICE_ID_LIGHTGUN_START: return yes(p.gun_buttons & 32);
                    case RETRO_DEVICE_ID_LIGHTGUN_SELECT: return yes(p.gun_buttons & 64);
                    case RETRO_DEVICE_ID_LIGHTGUN_DPAD_UP: return yes(p.gun_buttons & 128);
                    case RETRO_DEVICE_ID_LIGHTGUN_DPAD_DOWN: return yes(p.gun_buttons & 256);
                    case RETRO_DEVICE_ID_LIGHTGUN_DPAD_LEFT: return yes(p.gun_buttons & 512);
                    case RETRO_DEVICE_ID_LIGHTGUN_DPAD_RIGHT: return yes(p.gun_buttons & 1024);
                    default: return 0;
                }
            case RETRO_DEVICE_POINTER:
                if (id == RETRO_DEVICE_ID_POINTER_COUNT)
                {
                    std::int16_t n = 0;
                    for (const auto& f : p.pointers) n = static_cast<std::int16_t>(n + (f.pressed ? 1 : 0));
                    return n;
                }
                if (index >= kPointers) return 0;
                if (id == RETRO_DEVICE_ID_POINTER_X) return p.pointers[index].x;
                if (id == RETRO_DEVICE_ID_POINTER_Y) return p.pointers[index].y;
                return yes(id == RETRO_DEVICE_ID_POINTER_PRESSED && p.pointers[index].pressed);
            case RETRO_DEVICE_KEYBOARD: return yes(id < RETROK_LAST && keys_[id]);
            default: return 0;
        }
    }

    void Core::key(unsigned code, bool down, std::uint32_t character, std::uint16_t modifiers)
    {
        keys_[code] = down;
        if (keyboard_ && loaded_ && !broken_) guard("keyboard callback", [&] { keyboard_(down, code, character, modifiers); });
    }

    void Core::clear_input()
    {
        for (unsigned k = 0; k < RETROK_LAST; ++k)
            if (keys_[k]) key(k, false, 0, 0);
        for (PortInput& p : ports_)
        {
            p.joypad = 0;
            p.buttons.fill(0);
            std::memset(p.sticks, 0, sizeof(p.sticks));
            p.mouse_dx = p.mouse_dy = 0;
            p.mouse_buttons = p.mouse_wheel = 0;
            for (auto& f : p.pointers) f.pressed = false;
            p.gun_buttons = 0;
            p.gun_outside = true;
        }
    }

    std::int32_t Core::set_device(unsigned port, unsigned device)
    {
        if (broken_) return broken("libretro_input_set_device");
        devices_[port] = static_cast<int>(device);
        if (!loaded_) return ok(); // given to the game when it starts
        const std::int32_t r = guard("retro_set_controller_port_device", [&] { api_.set_controller_port_device(port, device); });
        return r == kOk ? ok() : r;
    }

    const std::vector<ControllerType>* Core::controllers(unsigned port) const
    {
        return port < controllers_.size() ? &controllers_[port] : nullptr;
    }

    bool Core::on_rumble(unsigned port, retro_rumble_effect effect, std::uint16_t strength)
    {
        if (port >= kPorts || (effect != RETRO_RUMBLE_STRONG && effect != RETRO_RUMBLE_WEAK)) return false;
        ports_[port].rumble[effect == RETRO_RUMBLE_STRONG ? 0 : 1] = strength;
        return true;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Options
    // ----------------------------------------------------------------------------------------------------------------
    const Option* Core::option(const std::string& key) const
    {
        for (const Option& o : options_)
            if (o.key == key) return &o;
        return nullptr;
    }

    std::int32_t Core::set_option(const std::string& key, const std::string& value)
    {
        for (Option& o : options_)
        {
            if (o.key != key) continue;
            const bool known = std::any_of(o.values.begin(), o.values.end(), [&](const OptionValue& v) { return v.value == value; });
            if (!known) return fail(kInvalidArgument, "option " + key + " has no value \"" + value + "\"");
            if (o.value != value)
            {
                o.value = value;
                options_updated_ = true;
                update_option_visibility();
            }
            return ok();
        }
        return fail(kNotFound, "the core has no option \"" + key + "\"");
    }

    void Core::reset_options()
    {
        for (Option& o : options_)
        {
            if (o.value == o.default_value) continue;
            o.value = o.default_value;
            options_updated_ = true;
        }
        update_option_visibility();
    }

    void Core::update_option_visibility()
    {
        if (!update_display_ || broken_) return;
        bool changed = false;
        guard("options display callback", [&] { changed = update_display_(); });
        if (changed) send_event(EventType::OptionsChanged, id_, 0, 0, "");
    }

    std::string Core::category_name(const std::string& key) const
    {
        for (const auto& c : categories_)
            if (c.first == key) return c.second;
        return key;
    }

    void Core::install_options(std::vector<Option>&& list)
    {
        for (Option& o : list)
        {
            if (o.values.empty()) continue;
            const auto has = [&](const std::string& v) {
                return std::any_of(o.values.begin(), o.values.end(), [&](const OptionValue& x) { return x.value == v; });
            };
            if (!has(o.default_value)) o.default_value = o.values[0].value;
            o.value = o.default_value;
            // A core can send its list again (another game): what was chosen stays
            if (const Option* old = option(o.key))
                if (has(old->value)) o.value = old->value;
        }
        list.erase(std::remove_if(list.begin(), list.end(), [](const Option& o) { return o.values.empty(); }), list.end());
        options_ = std::move(list);
        options_updated_ = true;
        send_event(EventType::OptionsChanged, id_, 0, 0, "");
    }

    // "Name; default|other|another"
    void Core::set_options_legacy(const retro_variable* vars)
    {
        std::vector<Option> list;
        for (; vars && vars->key; ++vars)
        {
            Option o;
            o.key = vars->key;
            const std::string text = str(vars->value);
            const std::size_t at = text.find(';');
            o.name = at == std::string::npos ? o.key : text.substr(0, at);
            std::size_t from = at == std::string::npos ? 0 : at + 1;
            while (from < text.size() && text[from] == ' ') ++from;
            for (const std::string& v : split(text.substr(from), '|')) o.values.push_back({v, v});
            if (!o.values.empty()) o.default_value = o.values[0].value;
            list.push_back(std::move(o));
        }
        install_options(std::move(list));
    }

    namespace
    {
        void copy_values(Option& o, const retro_core_option_value* values)
        {
            for (int i = 0; i < RETRO_NUM_CORE_OPTION_VALUES_MAX && values[i].value; ++i)
                o.values.push_back({values[i].value, values[i].label ? values[i].label : values[i].value});
        }
        // A translation may lack entries, and its values may lack labels: the US one has them all
        void translate_values(Option& o, const retro_core_option_value* values)
        {
            for (int i = 0; i < RETRO_NUM_CORE_OPTION_VALUES_MAX && values[i].value; ++i)
                for (OptionValue& v : o.values)
                    if (v.value == values[i].value && values[i].label) v.label = values[i].label;
        }
    }

    void Core::set_options_v1(const retro_core_option_definition* us, const retro_core_option_definition* local)
    {
        std::vector<Option> list;
        for (; us && us->key; ++us)
        {
            Option o;
            o.key = us->key;
            o.name = us->desc ? us->desc : us->key;
            o.info = str(us->info);
            copy_values(o, us->values);
            o.default_value = str(us->default_value);
            for (const auto* l = local; l && l->key; ++l)
            {
                if (o.key != l->key) continue;
                if (l->desc) o.name = l->desc;
                if (l->info) o.info = l->info;
                translate_values(o, l->values);
            }
            list.push_back(std::move(o));
        }
        install_options(std::move(list));
    }

    void Core::set_options_v2(const retro_core_options_v2* us, const retro_core_options_v2* local)
    {
        if (!us) return;
        categories_.clear();
        for (const auto* c = us->categories; c && c->key; ++c)
        {
            std::string name = c->desc ? c->desc : c->key;
            for (const auto* l = local ? local->categories : nullptr; l && l->key; ++l)
                if (std::strcmp(l->key, c->key) == 0 && l->desc) name = l->desc;
            categories_.emplace_back(c->key, name);
        }
        std::vector<Option> list;
        for (const auto* d = us->definitions; d && d->key; ++d)
        {
            Option o;
            o.key = d->key;
            o.category = str(d->category_key);
            const bool grouped = !o.category.empty();
            const auto fill = [&](const retro_core_option_v2_definition* x) {
                const char* name = grouped && x->desc_categorized && *x->desc_categorized ? x->desc_categorized : x->desc;
                const char* info = grouped && x->info_categorized && *x->info_categorized ? x->info_categorized : x->info;
                if (name) o.name = name;
                if (info) o.info = info;
            };
            o.name = o.key;
            fill(d);
            copy_values(o, d->values);
            o.default_value = str(d->default_value);
            for (const auto* l = local ? local->definitions : nullptr; l && l->key; ++l)
            {
                if (o.key != l->key) continue;
                fill(l);
                translate_values(o, l->values);
            }
            list.push_back(std::move(o));
        }
        install_options(std::move(list));
    }

    // ----------------------------------------------------------------------------------------------------------------
    // States, memory, cheats
    // ----------------------------------------------------------------------------------------------------------------
    std::size_t Core::state_size()
    {
        if (broken_ || !loaded_) return 0;
        std::size_t size = 0;
        guard("retro_serialize_size", [&] { size = api_.serialize_size(); });
        return size;
    }

    std::int32_t Core::state_save(void* data, std::size_t size)
    {
        bool done = false;
        const std::int32_t r = guard("retro_serialize", [&] { done = api_.serialize(data, size); });
        if (r != kOk) return r;
        return done ? ok() : fail(kStateFailed, "the core could not save its state");
    }

    std::int32_t Core::state_load(const void* data, std::size_t size)
    {
        if (broken_) return broken("libretro_state_load");
        bool done = false;
        const std::int32_t r = guard("retro_unserialize", [&] { done = api_.unserialize(data, size); });
        if (r != kOk) return r;
        return done ? ok() : fail(kStateFailed, "the core refused this state (another game, core version or options?)");
    }

    std::uint8_t* Core::memory(unsigned id, std::size_t& size)
    {
        size = 0;
        if (broken_ || !loaded_) return nullptr;
        void* data = nullptr;
        guard("retro_get_memory_data", [&] {
            size = api_.get_memory_size(id);
            data = size ? api_.get_memory_data(id) : nullptr;
        });
        if (!data) size = 0;
        return static_cast<std::uint8_t*>(data);
    }

    std::int32_t Core::cheat_set(unsigned index, bool enabled, const std::string& code)
    {
        if (broken_) return broken("libretro_cheat_set");
        if (!loaded_) return fail(kNoContent, "no game is running in this core");
        const std::int32_t r = guard("retro_cheat_set", [&] { api_.cheat_set(index, enabled, code.c_str()); });
        return r == kOk ? ok() : r;
    }

    std::int32_t Core::cheat_reset()
    {
        if (broken_) return broken("libretro_cheat_reset");
        if (!loaded_) return fail(kNoContent, "no game is running in this core");
        const std::int32_t r = guard("retro_cheat_reset", [&] { api_.cheat_reset(); });
        return r == kOk ? ok() : r;
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Discs
    // ----------------------------------------------------------------------------------------------------------------
    unsigned Core::disc_count()
    {
        unsigned n = 0;
        guard("get_num_images", [&] { n = disc_.get_num_images(); });
        return n;
    }

    unsigned Core::disc_index()
    {
        unsigned n = 0;
        guard("get_image_index", [&] { n = disc_.get_image_index(); });
        return n;
    }

    std::int32_t Core::disc_set(unsigned index)
    {
        bool done = false;
        const std::int32_t r = guard("set_image_index", [&] {
            done = disc_.set_eject_state(true) && disc_.set_image_index(index);
            disc_.set_eject_state(false);
        });
        if (r != kOk) return r;
        return done ? ok() : fail(kNotSupported, "the core did not change the disc");
    }

    std::string Core::disc_label(unsigned index)
    {
        char text[512] = "";
        guard("get_image_label", [&] {
            if (disc_.get_image_label && disc_.get_image_label(index, text, sizeof(text)) && text[0]) return;
            text[0] = 0;
            char path[2048] = "";
            if (disc_.get_image_path && disc_.get_image_path(index, path, sizeof(path))) std::snprintf(text, sizeof(text), "%s", file_name(path).c_str());
        });
        return text;
    }

    std::int32_t Core::disc_add(const std::string& path)
    {
        std::vector<std::uint8_t> data;
        if (!file_exists(path)) return fail(kFileNotFound, "file not found: " + path);
        if (!needs_file(extension_of(path)) && !read_file(path, data)) return fail(kFileNotFound, "could not read " + path);
        bool done = false;
        unsigned index = 0;
        const std::int32_t r = guard("add_image_index", [&] {
            retro_game_info gi{};
            gi.path = path.c_str();
            gi.data = data.empty() ? nullptr : data.data();
            gi.size = data.size();
            const bool was_open = disc_.get_eject_state();
            disc_.set_eject_state(true);
            if (disc_.add_image_index())
            {
                index = disc_.get_num_images() - 1;
                done = disc_.replace_image_index(index, &gi);
            }
            if (!was_open) disc_.set_eject_state(false);
        });
        if (r != kOk) return r;
        if (!done) return fail(kNotSupported, "the core did not take the disc");
        ok();
        return static_cast<std::int32_t>(index);
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Environment: what cores ask the frontend
    // ----------------------------------------------------------------------------------------------------------------
    // Cores log from threads of their own too
    void Core::set_core_error(const std::string& text)
    {
        const std::lock_guard<std::mutex> lock(error_mutex_);
        last_core_error_ = text;
    }
    std::string Core::core_error()
    {
        const std::lock_guard<std::mutex> lock(error_mutex_);
        return last_core_error_;
    }

    void Core::on_log(retro_log_level level, const char* text)
    {
        std::string s(text);
        while (!s.empty() && (s.back() == '\n' || s.back() == '\r' || s.back() == ' ')) s.pop_back();
        if (s.empty()) return;
        const int l = std::clamp(static_cast<int>(level), 0, 3);
        if (l == 3) set_core_error(s);
        if (wants_log(l)) send_event(EventType::Log, id_, l, 0, s);
    }

    bool Core::on_environment(unsigned cmd, void* data)
    {
        const Settings& set = settings();
        switch (cmd)
        {
            // --- video
            case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
            {
                const retro_pixel_format f = *static_cast<const retro_pixel_format*>(data);
                if (f != RETRO_PIXEL_FORMAT_0RGB1555 && f != RETRO_PIXEL_FORMAT_XRGB8888 && f != RETRO_PIXEL_FORMAT_RGB565) return false;
                format_ = f;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_ROTATION:
                rotation_ = *static_cast<const unsigned*>(data) % 4 * 90;
                if (loaded_) send_event(EventType::VideoChanged, id_, 0, 0, "");
                return true;
            case RETRO_ENVIRONMENT_GET_OVERSCAN: *static_cast<bool*>(data) = false; return true;
            case RETRO_ENVIRONMENT_GET_CAN_DUPE: *static_cast<bool*>(data) = true; return true;
            case RETRO_ENVIRONMENT_SET_GEOMETRY: set_geometry(*static_cast<const retro_game_geometry*>(data)); return true;
            case RETRO_ENVIRONMENT_SET_SYSTEM_AV_INFO:
                apply_av(*static_cast<const retro_system_av_info*>(data));
                send_event(EventType::VideoChanged, id_, 0, 0, "");
                return true;
            case RETRO_ENVIRONMENT_SET_HW_RENDER:
            {
                const auto* hw = static_cast<const retro_hw_render_callback*>(data);
                if (hw && hw->context_type == RETRO_HW_CONTEXT_NONE) return true; // "no GPU after all"
                if (!hw_refused_) send_event(EventType::HardwareRefused, id_, 0, 0, hw ? hardware_name(hw->context_type) : "a GPU context");
                hw_refused_ = true;
                return false; // many cores then draw in software
            }
            case RETRO_ENVIRONMENT_GET_TARGET_REFRESH_RATE: *static_cast<float*>(data) = 60.0f; return true;

            // --- folders
            case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY: *static_cast<const char**>(data) = set.dirs[kDirSystem].c_str(); return true;
            case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY: *static_cast<const char**>(data) = set.dirs[kDirSave].c_str(); return true;
            case RETRO_ENVIRONMENT_GET_CORE_ASSETS_DIRECTORY: *static_cast<const char**>(data) = set.dirs[kDirAssets].c_str(); return true;
            case RETRO_ENVIRONMENT_GET_LIBRETRO_PATH: *static_cast<const char**>(data) = lib_.path().c_str(); return true;

            // --- the player
            case RETRO_ENVIRONMENT_GET_USERNAME: *static_cast<const char**>(data) = set.username.empty() ? nullptr : set.username.c_str(); return true;
            case RETRO_ENVIRONMENT_GET_LANGUAGE: *static_cast<unsigned*>(data) = set.language; return true;
            case RETRO_ENVIRONMENT_SET_MESSAGE:
            {
                const auto* m = static_cast<const retro_message*>(data);
                if (m && m->msg) send_event(EventType::Message, id_, 1, m->frames * 1000.0 / (av_.fps > 0 ? av_.fps : 60.0), m->msg);
                return true;
            }
            case RETRO_ENVIRONMENT_GET_MESSAGE_INTERFACE_VERSION: *static_cast<unsigned*>(data) = 1; return true;
            case RETRO_ENVIRONMENT_SET_MESSAGE_EXT:
            {
                const auto* m = static_cast<const retro_message_ext*>(data);
                if (!m || !m->msg) return true;
                if (m->target == RETRO_MESSAGE_TARGET_LOG) on_log(m->level, m->msg);
                else send_event(EventType::Message, id_, std::clamp(static_cast<int>(m->level), 0, 3), m->duration, m->msg);
                return true;
            }
            case RETRO_ENVIRONMENT_SHUTDOWN: send_event(EventType::Shutdown, id_, 0, 0, ""); return true;

            // --- the core itself
            case RETRO_ENVIRONMENT_SET_PERFORMANCE_LEVEL: performance_ = *static_cast<const unsigned*>(data); return true;
            case RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME: no_game_ = *static_cast<const bool*>(data); return true;
            case RETRO_ENVIRONMENT_GET_LOG_INTERFACE: static_cast<retro_log_callback*>(data)->log = kSlots[static_cast<std::size_t>(slot_)].log; return true;
            case RETRO_ENVIRONMENT_GET_PERF_INTERFACE:
                *static_cast<retro_perf_callback*>(data) = {perf_usec, perf_features, perf_counter, perf_register, perf_start, perf_stop, perf_log};
                return true;
            case RETRO_ENVIRONMENT_SET_CONTENT_INFO_OVERRIDE:
            {
                overrides_.clear();
                for (const auto* o = static_cast<const retro_system_content_info_override*>(data); o && o->extensions; ++o)
                {
                    Override v{{}, o->need_fullpath};
                    for (const std::string& e : split(o->extensions, '|')) v.extensions.push_back(lower(e));
                    overrides_.push_back(std::move(v));
                }
                return true;
            }
            case RETRO_ENVIRONMENT_GET_GAME_INFO_EXT:
                if (content_path_.empty()) return false;
                *static_cast<const retro_game_info_ext**>(data) = &info_ext_;
                return true;
            case RETRO_ENVIRONMENT_SET_SERIALIZATION_QUIRKS: return true;
            case RETRO_ENVIRONMENT_SET_MEMORY_MAPS: return true;
            case RETRO_ENVIRONMENT_SET_SUPPORT_ACHIEVEMENTS: return true;
            case RETRO_ENVIRONMENT_GET_SAVESTATE_CONTEXT:
                if (data) *static_cast<int*>(data) = RETRO_SAVESTATE_CONTEXT_NORMAL;
                return true;
            case RETRO_ENVIRONMENT_GET_JIT_CAPABLE:
#if defined(__APPLE__) && TARGET_OS_IPHONE
                *static_cast<bool*>(data) = false; // iOS apps can't make code
#else
                *static_cast<bool*>(data) = true;
#endif
                return true;

            // --- time and sound
            case RETRO_ENVIRONMENT_GET_AUDIO_VIDEO_ENABLE:
                if (data) *static_cast<int*>(data) = 3;
                return true;
            case RETRO_ENVIRONMENT_GET_FASTFORWARDING: *static_cast<bool*>(data) = speed_ > 1; return true;
            case RETRO_ENVIRONMENT_GET_THROTTLE_STATE:
            {
                auto* t = static_cast<retro_throttle_state*>(data);
                t->mode = speed_ > 1 ? RETRO_THROTTLE_FAST_FORWARD : speed_ < 1 ? RETRO_THROTTLE_SLOW_MOTION : RETRO_THROTTLE_NONE;
                t->rate = static_cast<float>(av_.fps * speed_);
                return true;
            }
            case RETRO_ENVIRONMENT_SET_FRAME_TIME_CALLBACK:
                frame_time_ = data ? *static_cast<const retro_frame_time_callback*>(data) : retro_frame_time_callback{};
                return true;
            case RETRO_ENVIRONMENT_SET_AUDIO_CALLBACK: // called once per frame, on the game's thread
                audio_callback_ = data ? *static_cast<const retro_audio_callback*>(data) : retro_audio_callback{};
                return true;
            case RETRO_ENVIRONMENT_SET_AUDIO_BUFFER_STATUS_CALLBACK:
                buffer_status_ = data ? static_cast<const retro_audio_buffer_status_callback*>(data)->callback : nullptr;
                return true;
            case RETRO_ENVIRONMENT_SET_MINIMUM_AUDIO_LATENCY:
                min_latency_ = data ? std::min(*static_cast<const unsigned*>(data), 500u) / 1000.0 : 0;
                set_latency(latency_);
                return true;
            case RETRO_ENVIRONMENT_GET_TARGET_SAMPLE_RATE: *static_cast<unsigned*>(data) = 48000; return true;

            // --- input
            case RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS:
                descriptions_.clear();
                for (const auto* d = static_cast<const retro_input_descriptor*>(data); d && d->description; ++d)
                    descriptions_.push_back({d->port, d->device, d->index, d->id, d->description});
                return true;
            case RETRO_ENVIRONMENT_SET_KEYBOARD_CALLBACK:
                keyboard_ = data ? static_cast<const retro_keyboard_callback*>(data)->callback : nullptr;
                return true;
            case RETRO_ENVIRONMENT_GET_RUMBLE_INTERFACE:
                static_cast<retro_rumble_interface*>(data)->set_rumble_state = kSlots[static_cast<std::size_t>(slot_)].rumble;
                return true;
            case RETRO_ENVIRONMENT_GET_INPUT_DEVICE_CAPABILITIES:
                *static_cast<std::uint64_t*>(data) = 1u << RETRO_DEVICE_JOYPAD | 1u << RETRO_DEVICE_MOUSE | 1u << RETRO_DEVICE_KEYBOARD |
                    1u << RETRO_DEVICE_LIGHTGUN | 1u << RETRO_DEVICE_ANALOG | 1u << RETRO_DEVICE_POINTER;
                return true;
            case RETRO_ENVIRONMENT_SET_CONTROLLER_INFO:
                controllers_.clear();
                for (const auto* p = static_cast<const retro_controller_info*>(data); p && p->types; ++p)
                {
                    std::vector<ControllerType> types;
                    for (unsigned i = 0; i < p->num_types; ++i)
                        if (p->types[i].desc) types.push_back({p->types[i].id, p->types[i].desc});
                    controllers_.push_back(std::move(types));
                }
                return true;
            case RETRO_ENVIRONMENT_GET_INPUT_BITMASKS:
                if (data) *static_cast<bool*>(data) = true;
                return true;
            case RETRO_ENVIRONMENT_GET_INPUT_MAX_USERS: *static_cast<unsigned*>(data) = kPorts; return true;

            // --- options
            case RETRO_ENVIRONMENT_GET_CORE_OPTIONS_VERSION: *static_cast<unsigned*>(data) = 2; return true;
            case RETRO_ENVIRONMENT_SET_VARIABLES: set_options_legacy(static_cast<const retro_variable*>(data)); return true;
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS: set_options_v1(static_cast<const retro_core_option_definition*>(data), nullptr); return true;
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS_INTL:
            {
                const auto* o = static_cast<const retro_core_options_intl*>(data);
                if (o) set_options_v1(o->us, o->local);
                return true;
            }
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS_V2: set_options_v2(static_cast<const retro_core_options_v2*>(data), nullptr); return true;
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS_V2_INTL:
            {
                const auto* o = static_cast<const retro_core_options_v2_intl*>(data);
                if (o) set_options_v2(o->us, o->local);
                return true;
            }
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS_DISPLAY:
            {
                const auto* d = static_cast<const retro_core_option_display*>(data);
                for (Option& o : options_)
                    if (d && d->key && o.key == d->key) o.visible = d->visible;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_CORE_OPTIONS_UPDATE_DISPLAY_CALLBACK:
                update_display_ = data ? static_cast<const retro_core_options_update_display_callback*>(data)->callback : nullptr;
                return true;
            case RETRO_ENVIRONMENT_GET_VARIABLE:
            {
                auto* v = static_cast<retro_variable*>(data);
                if (!v || !v->key) return false;
                const Option* o = option(v->key);
                v->value = o ? o->value.c_str() : nullptr;
                return o != nullptr;
            }
            case RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE:
                *static_cast<bool*>(data) = options_updated_;
                options_updated_ = false;
                return true;
            case RETRO_ENVIRONMENT_SET_VARIABLE:
            {
                const auto* v = static_cast<const retro_variable*>(data);
                if (!v) return true; // "do you have this?"
                if (!v->key || !v->value) return false;
                for (Option& o : options_)
                {
                    if (o.key != v->key) continue;
                    for (const OptionValue& x : o.values)
                    {
                        if (x.value != v->value) continue;
                        o.value = x.value;
                        options_updated_ = true;
                        send_event(EventType::OptionsChanged, id_, 0, 0, "");
                        return true;
                    }
                }
                return false;
            }

            // --- discs
            case RETRO_ENVIRONMENT_SET_DISK_CONTROL_INTERFACE:
            {
                disc_ = {};
                if (data) std::memcpy(static_cast<void*>(&disc_), data, sizeof(retro_disk_control_callback)); // the same first fields
                return true;
            }
            case RETRO_ENVIRONMENT_GET_DISK_CONTROL_INTERFACE_VERSION: *static_cast<unsigned*>(data) = 1; return true;
            case RETRO_ENVIRONMENT_SET_DISK_CONTROL_EXT_INTERFACE:
                disc_ = data ? *static_cast<const retro_disk_control_ext_callback*>(data) : retro_disk_control_ext_callback{};
                return true;

            // Not given, the core does without: file system, sensors, camera, microphone, location, MIDI, LEDs,
            // netplay, subsystems, shared frame buffers, power state
            default: return false;
        }
    }
}
