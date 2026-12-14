// One loaded libretro core: its library, its game, and everything the frontend side of the libretro API needs.
// No GameMaker here: GMLibretro_native.cpp translates between this and the generated API.
#pragma once

#include "libretro.h"
#include "lr_audio.h"

#include <array>
#include <atomic>
#include <bitset>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

namespace lr
{
    // The same numbers as LibretroError in spec.gmidl
    enum Err : std::int32_t
    {
        kOk = 0,
        kInvalidHandle = -1,
        kInvalidArgument = -2,
        kFileNotFound = -3,
        kLoadFailed = -4,
        kNotACore = -5,
        kTooManyCores = -6,
        kNoContent = -7,
        kContentRefused = -8,
        kNeedsContent = -9,
        kBufferTooSmall = -10,
        kNotSupported = -11,
        kNotFound = -12,
        kStateFailed = -13,
        kFileFailed = -14,
        kCoreException = -15
    };

    // Remembers the error for libretro_last_error and returns its code
    std::int32_t fail(std::int32_t code, std::string message);
    std::int32_t ok();
    std::int32_t last_code();
    const std::string& last_message();

    enum class EventType : std::int32_t
    {
        Log = 0,
        Message = 1,
        Shutdown = 2,
        VideoChanged = 3,
        OptionsChanged = 4,
        HardwareRefused = 5
    };

    // Any thread. Implemented by GMLibretro_native.cpp
    void send_event(EventType type, std::int32_t core, std::int32_t level, double value, const std::string& text);
    bool wants_log(std::int32_t level);

    // Folders and user, shared by every core
    enum Dir
    {
        kDirSystem = 0,
        kDirSave = 1,
        kDirAssets = 2,
        kDirTemp = 3,
        kDirCount = 4
    };
    struct Settings
    {
        std::array<std::string, kDirCount> dirs;
        std::string username = "player";
        unsigned language = RETRO_LANGUAGE_ENGLISH;
    };
    Settings& settings();

    // ----------------------------------------------------------------------------------------------------------------
    // Shared libraries (lr_library.cpp)
    // ----------------------------------------------------------------------------------------------------------------
    class Library
    {
    public:
        Library() = default;
        ~Library();
        Library(const Library&) = delete;
        Library& operator=(const Library&) = delete;

        // separate: give it memory of its own although the same file is loaded already
        bool open(const std::string& path, bool separate, const std::string& temp_dir, std::string& error);
        void close();
        void* symbol(const char* name) const;
        // The file it really came from (asks the system after opening)
        const std::string& path() const { return path_; }

    private:
        void* handle_ = nullptr;
        std::string path_;
        std::string copy_; // deleted when it closes
    };

    // Files with UTF-8 names
    bool file_exists(const std::string& path);
    bool read_file(const std::string& path, std::vector<std::uint8_t>& out);
    bool write_file(const std::string& path, const void* data, std::size_t size);
    bool make_dir(const std::string& path);
    void delete_file(const std::string& path);
    std::string absolute_path(const std::string& path);
    std::string file_name(const std::string& path); // "folder/game.gb" -> "game.gb"

    // ----------------------------------------------------------------------------------------------------------------
    // Core
    // ----------------------------------------------------------------------------------------------------------------
    struct SystemInfo
    {
        std::string name, version;
        std::vector<std::string> extensions;
        bool need_fullpath = false;
        bool block_extract = false;
    };

    struct OptionValue
    {
        std::string value, label;
    };

    struct Option
    {
        std::string key, name, info, category;
        std::vector<OptionValue> values;
        std::string value, default_value;
        bool visible = true;
    };

    struct InputDescription
    {
        unsigned port, device, index, id;
        std::string text;
    };

    struct ControllerType
    {
        unsigned id;
        std::string name;
    };

    constexpr int kMaxCores = 16;
    constexpr unsigned kPorts = 8;
    constexpr unsigned kPointers = 8;

    struct PortInput
    {
        std::uint16_t joypad = 0;
        std::array<std::int16_t, 16> buttons{}; // 0-32767
        std::int16_t sticks[2][2] = {};
        double mouse_dx = 0, mouse_dy = 0;  // waiting
        std::int16_t mouse_x = 0, mouse_y = 0; // what this frame sees
        std::uint32_t mouse_buttons = 0;
        std::uint32_t mouse_wheel = 0;      // notches waiting for a frame
        struct
        {
            std::int16_t x = 0, y = 0;
            bool pressed = false;
        } pointers[kPointers];
        std::int16_t gun_x = 0, gun_y = 0;
        bool gun_outside = true;
        std::uint32_t gun_buttons = 0;
        std::atomic<std::uint16_t> rumble[2] = {};
    };

    struct AvInfo
    {
        retro_game_geometry geometry{};
        double fps = 0;
        double sample_rate = 0;
    };

    class Core
    {
    public:
        Core(std::int32_t id, int slot);
        ~Core();
        Core(const Core&) = delete;
        Core& operator=(const Core&) = delete;

        std::int32_t load(const std::string& path, bool separate);
        // Reads only the name, version and file types of a library
        static std::int32_t probe(const std::string& path, SystemInfo& info, std::string& real_path);

        std::int32_t id() const { return id_; }
        int slot() const { return slot_; }
        // The name it was asked by (a bare name on phones), to notice the same core loaded again
        const std::string& asked_path() const { return asked_path_; }
        void set_asked_path(const std::string& path) { asked_path_ = path; }
        const std::string& source_path() const { return source_path_; }
        const std::string& library_path() const { return lib_.path(); }
        const SystemInfo& info() const { return info_; }
        bool runs_without_content() const { return no_game_; }
        unsigned performance_level() const { return performance_; }

        std::int32_t content_file(const std::string& path);
        std::int32_t content_memory(const void* data, std::size_t size, const std::string& name);
        std::int32_t content_none();
        void content_unload();
        bool content_loaded() const { return loaded_; }

        std::int32_t run(int frames);       // frames run, or an error
        std::int32_t update(double seconds);
        void set_speed(double speed);
        double speed() const { return speed_; }
        std::int32_t reset();

        // video
        const AvInfo& av() const { return av_; }
        unsigned rotation() const { return rotation_; }
        int pixel_format() const { return static_cast<int>(format_); }
        unsigned width() const { return width_; }
        unsigned height() const { return height_; }
        double frame() const { return static_cast<double>(frame_); }
        double frames_run() const { return static_cast<double>(frames_run_); }
        void convert(std::uint8_t* out, bool bgra) const; // width * height * 4 bytes
        std::uint32_t hash() const;

        // audio
        std::int32_t set_audio_mode(int mode);
        int audio_mode() const { return audio_mode_; }
        const std::shared_ptr<Voice>& voice() const { return voice_; }
        std::size_t read_audio(std::int16_t* out, std::size_t frames, int channels, int rate);
        double audio_produced() const { return static_cast<double>(audio_produced_); }
        double audio_dropped() const { return static_cast<double>(audio_dropped_); }
        double audio_peak() const { return audio_peak_ / 32768.0; }
        void set_latency(double seconds);

        // input
        PortInput& port(unsigned i) { return ports_[i]; }
        void key(unsigned code, bool down, std::uint32_t character, std::uint16_t modifiers);
        void clear_input();
        std::int32_t set_device(unsigned port, unsigned device);
        const std::vector<ControllerType>* controllers(unsigned port) const;
        const std::vector<InputDescription>& descriptions() const { return descriptions_; }

        // options
        const std::vector<Option>& options() const { return options_; }
        const Option* option(const std::string& key) const;
        std::int32_t set_option(const std::string& key, const std::string& value);
        void reset_options();
        std::string category_name(const std::string& key) const;

        // states, memory, cheats, discs
        std::size_t state_size();
        std::int32_t state_save(void* data, std::size_t size);
        std::int32_t state_load(const void* data, std::size_t size);
        std::uint8_t* memory(unsigned id, std::size_t& size);
        std::int32_t cheat_set(unsigned index, bool enabled, const std::string& code);
        std::int32_t cheat_reset();
        bool has_disc() const { return disc_.get_num_images != nullptr; }
        unsigned disc_count();
        unsigned disc_index();
        std::int32_t disc_set(unsigned index);
        std::string disc_label(unsigned index);
        std::int32_t disc_add(const std::string& path);

        // callbacks of the core (through the trampolines)
        bool on_environment(unsigned cmd, void* data);
        void on_video(const void* data, unsigned width, unsigned height, std::size_t pitch);
        void on_audio_sample(std::int16_t left, std::int16_t right);
        std::size_t on_audio_batch(const std::int16_t* data, std::size_t frames);
        std::int16_t on_input_state(unsigned port, unsigned device, unsigned index, unsigned id);
        void on_log(retro_log_level level, const char* text);
        bool on_rumble(unsigned port, retro_rumble_effect effect, std::uint16_t strength);

    private:
        struct Api
        {
            void (*init)() = nullptr;
            void (*deinit)() = nullptr;
            unsigned (*api_version)() = nullptr;
            void (*get_system_info)(retro_system_info*) = nullptr;
            void (*get_system_av_info)(retro_system_av_info*) = nullptr;
            void (*set_environment)(retro_environment_t) = nullptr;
            void (*set_video_refresh)(retro_video_refresh_t) = nullptr;
            void (*set_audio_sample)(retro_audio_sample_t) = nullptr;
            void (*set_audio_sample_batch)(retro_audio_sample_batch_t) = nullptr;
            void (*set_input_poll)(retro_input_poll_t) = nullptr;
            void (*set_input_state)(retro_input_state_t) = nullptr;
            void (*set_controller_port_device)(unsigned, unsigned) = nullptr;
            void (*reset)() = nullptr;
            void (*run)() = nullptr;
            std::size_t (*serialize_size)() = nullptr;
            bool (*serialize)(void*, std::size_t) = nullptr;
            bool (*unserialize)(const void*, std::size_t) = nullptr;
            void (*cheat_reset)() = nullptr;
            void (*cheat_set)(unsigned, bool, const char*) = nullptr;
            bool (*load_game)(const retro_game_info*) = nullptr;
            void (*unload_game)() = nullptr;
            void* (*get_memory_data)(unsigned) = nullptr;
            std::size_t (*get_memory_size)(unsigned) = nullptr;
        };
        struct Override
        {
            std::vector<std::string> extensions;
            bool need_fullpath;
        };

        static bool bind(Library& lib, Api& api, std::string& missing);
        static SystemInfo read_info(const Api& api);

        std::int32_t start_content(const std::string& path, bool real_file, std::vector<std::uint8_t>&& data);
        bool needs_file(const std::string& extension) const;
        void apply_av(const retro_system_av_info& av);
        void set_geometry(const retro_game_geometry& g);
        void push_audio(const std::int16_t* data, std::size_t frames);
        void flush_samples();
        void run_one();
        void update_option_visibility();
        std::int32_t broken(const char* where);
        template<class F>
        std::int32_t guard(const char* where, F&& f);

        void set_options_legacy(const retro_variable* vars);
        void set_options_v1(const retro_core_option_definition* us, const retro_core_option_definition* local);
        void set_options_v2(const retro_core_options_v2* us, const retro_core_options_v2* local);
        void install_options(std::vector<Option>&& list);

        const std::int32_t id_;
        const int slot_;
        Library lib_;
        Api api_;
        std::string asked_path_;
        std::string source_path_; // what it was loaded from (the library itself may be a copy)
        SystemInfo info_;
        bool inited_ = false;
        bool loaded_ = false;
        bool broken_ = false;
        bool no_game_ = false;
        unsigned performance_ = 0;
        std::string last_core_error_; // by error_mutex_
        std::mutex error_mutex_;
        void set_core_error(const std::string& text);
        std::string core_error(); // the core's last error line: explains a refused game
        bool hw_refused_ = false;

        // content
        std::vector<std::uint8_t> content_;
        std::string content_path_, content_dir_, content_name_, content_ext_, content_copy_;
        retro_game_info_ext info_ext_{};
        std::vector<Override> overrides_;

        // run
        AvInfo av_;
        double speed_ = 1;
        double clock_ = 0; // machine time waiting to be run, in frames
        std::uint64_t frames_run_ = 0;

        // video
        retro_pixel_format format_ = RETRO_PIXEL_FORMAT_0RGB1555; // the core's
        retro_pixel_format picture_format_ = RETRO_PIXEL_FORMAT_0RGB1555; // of picture_
        std::vector<std::uint8_t> picture_; // rows without padding, in the core's format
        unsigned width_ = 0, height_ = 0;
        unsigned rotation_ = 0;
        std::uint64_t frame_ = 0;

        // audio
        int audio_mode_ = 1;
        double latency_ = 0.064, min_latency_ = 0;
        std::shared_ptr<Voice> voice_;
        Resampler read_resampler_;
        std::vector<std::int16_t> samples_; // single samples waiting to be pushed together
        std::vector<std::int16_t> read_scratch_;
        std::uint64_t audio_produced_ = 0, audio_dropped_ = 0;
        int audio_peak_ = 0;

        // input
        std::array<PortInput, kPorts> ports_;
        std::bitset<RETROK_LAST> keys_;
        std::array<int, kPorts> devices_; // -1 = never set
        std::vector<std::vector<ControllerType>> controllers_;
        std::vector<InputDescription> descriptions_;

        // options
        std::vector<Option> options_;
        std::vector<std::pair<std::string, std::string>> categories_;
        bool options_updated_ = false;

        // callbacks the core gave us
        retro_keyboard_event_t keyboard_ = nullptr;
        retro_frame_time_callback frame_time_{};
        retro_audio_callback audio_callback_{};
        retro_audio_buffer_status_callback_t buffer_status_ = nullptr;
        retro_core_options_update_display_callback_t update_display_ = nullptr;
        retro_disk_control_ext_callback disc_{};
    };
}
