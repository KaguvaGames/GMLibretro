// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMLibretroInternal_native.h"
#include "GMLibretroInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLibretro_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLibretro_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__libretro_get_version()
{
    static std::string __result;
    __result = libretro_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__libretro_last_error_code()
{
    auto&& __result = libretro_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__libretro_last_error()
{
    static std::string __result;
    __result = libretro_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__libretro_is_valid(double core)
{
    auto&& __result = libretro_is_valid(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_destroy_all()
{
    libretro_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_set_event_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = libretro_set_event_callback(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_clear_event_callback()
{
    auto&& __result = libretro_clear_event_callback();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_set_log_level(double level)
{
    auto&& __result = libretro_set_log_level(static_cast<std::int32_t>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_set_save_area(char* path)
{
    auto&& __result = libretro_set_save_area(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_set_directory(double directory, char* path)
{
    auto&& __result = libretro_set_directory(static_cast<std::int32_t>(directory), path);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__libretro_get_directory(double directory)
{
    static std::string __result;
    __result = libretro_get_directory(static_cast<std::int32_t>(directory));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__libretro_set_user(char* language, char* username)
{
    auto&& __result = libretro_set_user(language, username);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_core_probe(char* path, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_core_probe(path);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroCoreInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_core_load(char* path)
{
    auto&& __result = libretro_core_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_core_unload(double core)
{
    auto&& __result = libretro_core_unload(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_core_get_info(double core, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_core_get_info(static_cast<std::int32_t>(core));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroCoreInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_core_reset(double core)
{
    auto&& __result = libretro_core_reset(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_content_load(double core, char* path)
{
    auto&& __result = libretro_content_load(static_cast<std::int32_t>(core), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_content_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = libretro_content_load_buffer(core, buffer, offset, size, name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_content_load_none(double core)
{
    auto&& __result = libretro_content_load_none(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_content_unload(double core)
{
    auto&& __result = libretro_content_unload(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_content_is_loaded(double core)
{
    auto&& __result = libretro_content_is_loaded(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_update(double core, double seconds)
{
    auto&& __result = libretro_update(static_cast<std::int32_t>(core), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_run(double core, double frames)
{
    auto&& __result = libretro_run(static_cast<std::int32_t>(core), static_cast<std::int32_t>(frames));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_set_speed(double core, double speed)
{
    auto&& __result = libretro_set_speed(static_cast<std::int32_t>(core), static_cast<double>(speed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_get_speed(double core)
{
    auto&& __result = libretro_get_speed(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_video_get_info(double core, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_video_get_info(static_cast<std::int32_t>(core));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroVideoInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_video_get_frame(double core)
{
    auto&& __result = libretro_video_get_frame(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_video_get_width(double core)
{
    auto&& __result = libretro_video_get_width(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_video_get_height(double core)
{
    auto&& __result = libretro_video_get_height(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_video_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: order, type: Int32
    std::int32_t order = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_video_read(core, buffer, offset, order);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_video_hash(double core)
{
    auto&& __result = libretro_video_hash(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_set_mode(double core, double mode)
{
    auto&& __result = libretro_audio_set_mode(static_cast<std::int32_t>(core), static_cast<std::int32_t>(mode));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_set_volume(double core, double volume, double pan)
{
    auto&& __result = libretro_audio_set_volume(static_cast<std::int32_t>(core), static_cast<double>(volume), static_cast<double>(pan));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_set_latency(double core, double milliseconds)
{
    auto&& __result = libretro_audio_set_latency(static_cast<std::int32_t>(core), static_cast<double>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_get_info(double core, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_audio_get_info(static_cast<std::int32_t>(core));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroAudioInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_audio_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: max_samples, type: Int32
    std::int32_t max_samples = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_audio_read(core, buffer, offset, max_samples, channels, sample_rate);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_suspend(double suspended)
{
    auto&& __result = libretro_audio_suspend(static_cast<bool>(suspended));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_audio_set_master_volume(double volume)
{
    auto&& __result = libretro_audio_set_master_volume(static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_device(double core, double port, double device)
{
    auto&& __result = libretro_input_set_device(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(device));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_get_devices(double core, double port, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_input_get_devices(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroInputDevice[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_input_get_descriptions(double core, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_input_get_descriptions(static_cast<std::int32_t>(core));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroInputDescription[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_joypad(double core, double port, double buttons)
{
    auto&& __result = libretro_input_set_joypad(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(buttons));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_button(double core, double port, double button, double value)
{
    auto&& __result = libretro_input_set_button(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(button), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_analog(double core, double port, double stick, double x, double y)
{
    auto&& __result = libretro_input_set_analog(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(stick), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_mouse(double core, double port, double dx, double dy, double buttons)
{
    auto&& __result = libretro_input_set_mouse(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<double>(dx), static_cast<double>(dy), static_cast<std::int32_t>(buttons));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_pointer(double core, double port, double index, double x, double y, double pressed)
{
    auto&& __result = libretro_input_set_pointer(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(index), static_cast<double>(x), static_cast<double>(y), static_cast<bool>(pressed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_lightgun(double core, double port, double x, double y, double buttons)
{
    auto&& __result = libretro_input_set_lightgun(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<double>(x), static_cast<double>(y), static_cast<std::int32_t>(buttons));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_set_key(double core, double key, double pressed, double character, double modifiers)
{
    auto&& __result = libretro_input_set_key(static_cast<std::int32_t>(core), static_cast<std::int32_t>(key), static_cast<bool>(pressed), static_cast<std::int32_t>(character), static_cast<std::int32_t>(modifiers));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_clear(double core)
{
    auto&& __result = libretro_input_clear(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_input_get_rumble(double core, double port, double motor)
{
    auto&& __result = libretro_input_get_rumble(static_cast<std::int32_t>(core), static_cast<std::int32_t>(port), static_cast<std::int32_t>(motor));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_option_count(double core)
{
    auto&& __result = libretro_option_count(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_option_get(double core, double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = libretro_option_get(static_cast<std::int32_t>(core), static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LibretroOption
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__libretro_option_get_value(double core, char* key)
{
    static std::string __result;
    __result = libretro_option_get_value(static_cast<std::int32_t>(core), key);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__libretro_option_set_value(double core, char* key, char* value)
{
    auto&& __result = libretro_option_set_value(static_cast<std::int32_t>(core), key, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_option_reset(double core)
{
    auto&& __result = libretro_option_reset(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_state_size(double core)
{
    auto&& __result = libretro_state_size(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_state_save(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_state_save(core, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_state_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_state_load(core, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_memory_size(double core, double memory)
{
    auto&& __result = libretro_memory_size(static_cast<std::int32_t>(core), static_cast<std::int32_t>(memory));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_memory_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: memory, type: Int32
    std::int32_t memory = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: address, type: Int32
    std::int32_t address = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_memory_read(core, memory, address, size, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_memory_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: core, type: Int32
    std::int32_t core = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: memory, type: Int32
    std::int32_t memory = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: address, type: Int32
    std::int32_t address = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = libretro_memory_write(core, memory, address, size, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_memory_peek(double core, double memory, double address)
{
    auto&& __result = libretro_memory_peek(static_cast<std::int32_t>(core), static_cast<std::int32_t>(memory), static_cast<std::int32_t>(address));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_memory_poke(double core, double memory, double address, double value)
{
    auto&& __result = libretro_memory_poke(static_cast<std::int32_t>(core), static_cast<std::int32_t>(memory), static_cast<std::int32_t>(address), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_cheat_set(double core, double index, double enabled, char* code)
{
    auto&& __result = libretro_cheat_set(static_cast<std::int32_t>(core), static_cast<std::int32_t>(index), static_cast<bool>(enabled), code);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_cheat_reset(double core)
{
    auto&& __result = libretro_cheat_reset(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_disc_count(double core)
{
    auto&& __result = libretro_disc_count(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_disc_get_index(double core)
{
    auto&& __result = libretro_disc_get_index(static_cast<std::int32_t>(core));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__libretro_disc_set_index(double core, double index)
{
    auto&& __result = libretro_disc_set_index(static_cast<std::int32_t>(core), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__libretro_disc_get_label(double core, double index)
{
    static std::string __result;
    __result = libretro_disc_get_label(static_cast<std::int32_t>(core), static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__libretro_disc_add(double core, char* path)
{
    auto&& __result = libretro_disc_add(static_cast<std::int32_t>(core), path);
    return static_cast<double>(__result);
}

