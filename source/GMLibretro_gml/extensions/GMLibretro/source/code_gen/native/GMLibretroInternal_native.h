// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class LibretroError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        FileNotFound = -3,
        LoadFailed = -4,
        NotACore = -5,
        TooManyCores = -6,
        NoContent = -7,
        ContentRefused = -8,
        NeedsContent = -9,
        BufferTooSmall = -10,
        NotSupported = -11,
        NotFound = -12,
        StateFailed = -13,
        FileFailed = -14,
        CoreException = -15
    };

    enum class LibretroEventType : std::int32_t
    {
        Log = 0,
        Message = 1,
        Shutdown = 2,
        VideoChanged = 3,
        OptionsChanged = 4,
        HardwareRefused = 5
    };

    enum class LibretroLogLevel : std::int32_t
    {
        Debug = 0,
        Info = 1,
        Warning = 2,
        Error = 3
    };

    enum class LibretroDirectory : std::int32_t
    {
        System = 0,
        Save = 1,
        Assets = 2,
        Temp = 3
    };

    enum class LibretroPixelOrder : std::int32_t
    {
        Rgba = 0,
        Bgra = 1
    };

    enum class LibretroPixelFormat : std::int32_t
    {
        Xrgb1555 = 0,
        Xrgb8888 = 1,
        Rgb565 = 2
    };

    enum class LibretroAudioMode : std::int32_t
    {
        Off = 0,
        Speaker = 1,
        Buffer = 2
    };

    enum class LibretroJoypad : std::int32_t
    {
        B = 0,
        Y = 1,
        Select = 2,
        Start = 3,
        Up = 4,
        Down = 5,
        Left = 6,
        Right = 7,
        A = 8,
        X = 9,
        L = 10,
        R = 11,
        L2 = 12,
        R2 = 13,
        L3 = 14,
        R3 = 15
    };

    enum class LibretroStick : std::int32_t
    {
        Left = 0,
        Right = 1
    };

    enum class LibretroDevice : std::int32_t
    {
        None = 0,
        Joypad = 1,
        Mouse = 2,
        Keyboard = 3,
        Lightgun = 4,
        Analog = 5,
        Pointer = 6
    };

    enum class LibretroMouseButton : std::int32_t
    {
        Left = 1,
        Right = 2,
        Middle = 4,
        Button4 = 8,
        Button5 = 16,
        WheelUp = 32,
        WheelDown = 64,
        WheelLeft = 128,
        WheelRight = 256
    };

    enum class LibretroLightgunButton : std::int32_t
    {
        Trigger = 1,
        Reload = 2,
        AuxA = 4,
        AuxB = 8,
        AuxC = 16,
        Start = 32,
        Select = 64,
        Up = 128,
        Down = 256,
        Left = 512,
        Right = 1024
    };

    enum class LibretroKeyMod : std::int32_t
    {
        None = 0,
        Shift = 1,
        Ctrl = 2,
        Alt = 4,
        Meta = 8,
        NumLock = 16,
        CapsLock = 32,
        ScrollLock = 64
    };

    enum class LibretroRumble : std::int32_t
    {
        Strong = 0,
        Weak = 1
    };

    enum class LibretroMemory : std::int32_t
    {
        SaveRam = 0,
        Rtc = 1,
        SystemRam = 2,
        VideoRam = 3
    };

}


namespace gm_structs
{
    struct LibretroCoreInfo;
    struct LibretroVideoInfo;
    struct LibretroAudioInfo;
    struct LibretroOption;
    struct LibretroInputDevice;
    struct LibretroInputDescription;
    struct LibretroEvent;

    struct LibretroCoreInfo
    {
        std::int32_t error;
        std::string name;
        std::string version;
        std::vector<std::string> extensions;
        bool needs_file;
        bool reads_archives;
        bool runs_without_content;
        std::int32_t performance_level;
        std::string path;
    };

    struct LibretroVideoInfo
    {
        std::int32_t error;
        std::int32_t width;
        std::int32_t height;
        std::int32_t max_width;
        std::int32_t max_height;
        double aspect;
        std::int32_t rotation;
        double fps;
        std::int32_t pixel_format;
        double frame;
        double frames_run;
    };

    struct LibretroAudioInfo
    {
        std::int32_t error;
        std::int32_t mode;
        double sample_rate;
        std::int32_t device_rate;
        std::int32_t buffered;
        double buffered_ms;
        double produced;
        double consumed;
        double dropped;
        std::int32_t underruns;
        double peak;
    };

    struct LibretroOption
    {
        std::int32_t error;
        std::string key;
        std::string name;
        std::string description;
        std::string category;
        std::string value;
        std::string default_value;
        std::vector<std::string> values;
        std::vector<std::string> labels;
        bool visible;
    };

    struct LibretroInputDevice
    {
        std::int32_t device;
        std::string name;
    };

    struct LibretroInputDescription
    {
        std::int32_t port;
        std::int32_t device;
        std::int32_t index;
        std::int32_t button;
        std::string text;
    };

    struct LibretroEvent
    {
        std::int32_t type;
        std::int32_t core;
        std::int32_t level;
        double value;
        std::string text;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::LibretroCoreInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroCoreInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.extensions);
        gm::wire::codec::writeValue(_buf, obj.needs_file);
        gm::wire::codec::writeValue(_buf, obj.reads_archives);
        gm::wire::codec::writeValue(_buf, obj.runs_without_content);
        gm::wire::codec::writeValue(_buf, obj.performance_level);
        gm::wire::codec::writeValue(_buf, obj.path);
    }

    template<>
    inline gm_structs::LibretroCoreInfo readValue<gm_structs::LibretroCoreInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroCoreInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.version = gm::wire::codec::readValue<std::string>(_buf);
        obj.extensions = gm::wire::codec::readVector<std::string>(_buf);
        obj.needs_file = gm::wire::codec::readValue<bool>(_buf);
        obj.reads_archives = gm::wire::codec::readValue<bool>(_buf);
        obj.runs_without_content = gm::wire::codec::readValue<bool>(_buf);
        obj.performance_level = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroVideoInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroVideoInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.max_width);
        gm::wire::codec::writeValue(_buf, obj.max_height);
        gm::wire::codec::writeValue(_buf, obj.aspect);
        gm::wire::codec::writeValue(_buf, obj.rotation);
        gm::wire::codec::writeValue(_buf, obj.fps);
        gm::wire::codec::writeValue(_buf, obj.pixel_format);
        gm::wire::codec::writeValue(_buf, obj.frame);
        gm::wire::codec::writeValue(_buf, obj.frames_run);
    }

    template<>
    inline gm_structs::LibretroVideoInfo readValue<gm_structs::LibretroVideoInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroVideoInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.max_width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.max_height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.aspect = gm::wire::codec::readValue<double>(_buf);
        obj.rotation = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.fps = gm::wire::codec::readValue<double>(_buf);
        obj.pixel_format = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frame = gm::wire::codec::readValue<double>(_buf);
        obj.frames_run = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroAudioInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroAudioInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.mode);
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.device_rate);
        gm::wire::codec::writeValue(_buf, obj.buffered);
        gm::wire::codec::writeValue(_buf, obj.buffered_ms);
        gm::wire::codec::writeValue(_buf, obj.produced);
        gm::wire::codec::writeValue(_buf, obj.consumed);
        gm::wire::codec::writeValue(_buf, obj.dropped);
        gm::wire::codec::writeValue(_buf, obj.underruns);
        gm::wire::codec::writeValue(_buf, obj.peak);
    }

    template<>
    inline gm_structs::LibretroAudioInfo readValue<gm_structs::LibretroAudioInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroAudioInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.mode = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sample_rate = gm::wire::codec::readValue<double>(_buf);
        obj.device_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.buffered = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.buffered_ms = gm::wire::codec::readValue<double>(_buf);
        obj.produced = gm::wire::codec::readValue<double>(_buf);
        obj.consumed = gm::wire::codec::readValue<double>(_buf);
        obj.dropped = gm::wire::codec::readValue<double>(_buf);
        obj.underruns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.peak = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroOption>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroOption& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.key);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.description);
        gm::wire::codec::writeValue(_buf, obj.category);
        gm::wire::codec::writeValue(_buf, obj.value);
        gm::wire::codec::writeValue(_buf, obj.default_value);
        gm::wire::codec::writeValue(_buf, obj.values);
        gm::wire::codec::writeValue(_buf, obj.labels);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::LibretroOption readValue<gm_structs::LibretroOption>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroOption obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.key = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.description = gm::wire::codec::readValue<std::string>(_buf);
        obj.category = gm::wire::codec::readValue<std::string>(_buf);
        obj.value = gm::wire::codec::readValue<std::string>(_buf);
        obj.default_value = gm::wire::codec::readValue<std::string>(_buf);
        obj.values = gm::wire::codec::readVector<std::string>(_buf);
        obj.labels = gm::wire::codec::readVector<std::string>(_buf);
        obj.visible = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroInputDevice>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroInputDevice& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.name);
    }

    template<>
    inline gm_structs::LibretroInputDevice readValue<gm_structs::LibretroInputDevice>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroInputDevice obj;
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroInputDescription>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroInputDescription& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.port);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.index);
        gm::wire::codec::writeValue(_buf, obj.button);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::LibretroInputDescription readValue<gm_structs::LibretroInputDescription>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroInputDescription obj;
        obj.port = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.button = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LibretroEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::LibretroEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.core);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.value);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::LibretroEvent readValue<gm_structs::LibretroEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LibretroEvent obj;
        obj.type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.core = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.level = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.value = gm::wire::codec::readValue<double>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::LibretroCoreInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroVideoInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroAudioInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroOption>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroInputDevice>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroInputDescription>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::LibretroEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

}

std::string libretro_get_version();
std::int32_t libretro_last_error_code();
std::string libretro_last_error();
bool libretro_is_valid(std::int32_t core);
void libretro_destroy_all();
std::int32_t libretro_set_event_callback(const gm::wire::GMFunction& callback);
std::int32_t libretro_clear_event_callback();
std::int32_t libretro_set_log_level(std::int32_t level);
std::int32_t libretro_set_save_area(std::string_view path);
std::int32_t libretro_set_directory(std::int32_t directory, std::string_view path);
std::string libretro_get_directory(std::int32_t directory);
std::int32_t libretro_set_user(std::string_view language, std::string_view username);
gm_structs::LibretroCoreInfo libretro_core_probe(std::string_view path);
std::int32_t libretro_core_load(std::string_view path);
std::int32_t libretro_core_unload(std::int32_t core);
gm_structs::LibretroCoreInfo libretro_core_get_info(std::int32_t core);
std::int32_t libretro_core_reset(std::int32_t core);
std::int32_t libretro_content_load(std::int32_t core, std::string_view path);
std::int32_t libretro_content_load_buffer(std::int32_t core, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size, std::string_view name);
std::int32_t libretro_content_load_none(std::int32_t core);
std::int32_t libretro_content_unload(std::int32_t core);
bool libretro_content_is_loaded(std::int32_t core);
std::int32_t libretro_update(std::int32_t core, double seconds);
std::int32_t libretro_run(std::int32_t core, std::int32_t frames);
std::int32_t libretro_set_speed(std::int32_t core, double speed);
double libretro_get_speed(std::int32_t core);
gm_structs::LibretroVideoInfo libretro_video_get_info(std::int32_t core);
double libretro_video_get_frame(std::int32_t core);
std::int32_t libretro_video_get_width(std::int32_t core);
std::int32_t libretro_video_get_height(std::int32_t core);
std::int32_t libretro_video_read(std::int32_t core, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t order);
double libretro_video_hash(std::int32_t core);
std::int32_t libretro_audio_set_mode(std::int32_t core, std::int32_t mode);
std::int32_t libretro_audio_set_volume(std::int32_t core, double volume, double pan);
std::int32_t libretro_audio_set_latency(std::int32_t core, double milliseconds);
gm_structs::LibretroAudioInfo libretro_audio_get_info(std::int32_t core);
std::int32_t libretro_audio_read(std::int32_t core, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t max_samples, std::int32_t channels, std::int32_t sample_rate);
std::int32_t libretro_audio_suspend(bool suspended);
std::int32_t libretro_audio_set_master_volume(double volume);
std::int32_t libretro_input_set_device(std::int32_t core, std::int32_t port, std::int32_t device);
std::vector<gm_structs::LibretroInputDevice> libretro_input_get_devices(std::int32_t core, std::int32_t port);
std::vector<gm_structs::LibretroInputDescription> libretro_input_get_descriptions(std::int32_t core);
std::int32_t libretro_input_set_joypad(std::int32_t core, std::int32_t port, std::int32_t buttons);
std::int32_t libretro_input_set_button(std::int32_t core, std::int32_t port, std::int32_t button, double value);
std::int32_t libretro_input_set_analog(std::int32_t core, std::int32_t port, std::int32_t stick, double x, double y);
std::int32_t libretro_input_set_mouse(std::int32_t core, std::int32_t port, double dx, double dy, std::int32_t buttons);
std::int32_t libretro_input_set_pointer(std::int32_t core, std::int32_t port, std::int32_t index, double x, double y, bool pressed);
std::int32_t libretro_input_set_lightgun(std::int32_t core, std::int32_t port, double x, double y, std::int32_t buttons);
std::int32_t libretro_input_set_key(std::int32_t core, std::int32_t key, bool pressed, std::int32_t character, std::int32_t modifiers);
std::int32_t libretro_input_clear(std::int32_t core);
double libretro_input_get_rumble(std::int32_t core, std::int32_t port, std::int32_t motor);
std::int32_t libretro_option_count(std::int32_t core);
gm_structs::LibretroOption libretro_option_get(std::int32_t core, std::int32_t index);
std::string libretro_option_get_value(std::int32_t core, std::string_view key);
std::int32_t libretro_option_set_value(std::int32_t core, std::string_view key, std::string_view value);
std::int32_t libretro_option_reset(std::int32_t core);
std::int32_t libretro_state_size(std::int32_t core);
std::int32_t libretro_state_save(std::int32_t core, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t libretro_state_load(std::int32_t core, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t libretro_memory_size(std::int32_t core, std::int32_t memory);
std::int32_t libretro_memory_read(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t size, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t libretro_memory_write(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t size, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t libretro_memory_peek(std::int32_t core, std::int32_t memory, std::int32_t address);
std::int32_t libretro_memory_poke(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t value);
std::int32_t libretro_cheat_set(std::int32_t core, std::int32_t index, bool enabled, std::string_view code);
std::int32_t libretro_cheat_reset(std::int32_t core);
std::int32_t libretro_disc_count(std::int32_t core);
std::int32_t libretro_disc_get_index(std::int32_t core);
std::int32_t libretro_disc_set_index(std::int32_t core, std::int32_t index);
std::string libretro_disc_get_label(std::int32_t core, std::int32_t index);
std::int32_t libretro_disc_add(std::int32_t core, std::string_view path);
