package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMLibretroBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMLibretroInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMLibretro_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMLibretro_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMLibretro_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMLibretro_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__libretro_get_version()
    {
        return __EXT_JNI__libretro_get_version();
    }
    public double __EXT_NATIVE__libretro_last_error_code()
    {
        return __EXT_JNI__libretro_last_error_code();
    }
    public String __EXT_NATIVE__libretro_last_error()
    {
        return __EXT_JNI__libretro_last_error();
    }
    public double __EXT_NATIVE__libretro_is_valid(double core)
    {
        return __EXT_JNI__libretro_is_valid(core);
    }
    public double __EXT_NATIVE__libretro_destroy_all()
    {
        return __EXT_JNI__libretro_destroy_all();
    }
    public double __EXT_NATIVE__libretro_set_event_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_set_event_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_clear_event_callback()
    {
        return __EXT_JNI__libretro_clear_event_callback();
    }
    public double __EXT_NATIVE__libretro_set_log_level(double level)
    {
        return __EXT_JNI__libretro_set_log_level(level);
    }
    public double __EXT_NATIVE__libretro_set_save_area(String path)
    {
        return __EXT_JNI__libretro_set_save_area(path);
    }
    public double __EXT_NATIVE__libretro_set_directory(double directory, String path)
    {
        return __EXT_JNI__libretro_set_directory(directory, path);
    }
    public String __EXT_NATIVE__libretro_get_directory(double directory)
    {
        return __EXT_JNI__libretro_get_directory(directory);
    }
    public double __EXT_NATIVE__libretro_set_user(String language, String username)
    {
        return __EXT_JNI__libretro_set_user(language, username);
    }
    public double __EXT_NATIVE__libretro_core_probe(String path, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_core_probe(path, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_core_load(String path)
    {
        return __EXT_JNI__libretro_core_load(path);
    }
    public double __EXT_NATIVE__libretro_core_unload(double core)
    {
        return __EXT_JNI__libretro_core_unload(core);
    }
    public double __EXT_NATIVE__libretro_core_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_core_get_info(core, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_core_reset(double core)
    {
        return __EXT_JNI__libretro_core_reset(core);
    }
    public double __EXT_NATIVE__libretro_content_load(double core, String path)
    {
        return __EXT_JNI__libretro_content_load(core, path);
    }
    public double __EXT_NATIVE__libretro_content_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_content_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_content_load_none(double core)
    {
        return __EXT_JNI__libretro_content_load_none(core);
    }
    public double __EXT_NATIVE__libretro_content_unload(double core)
    {
        return __EXT_JNI__libretro_content_unload(core);
    }
    public double __EXT_NATIVE__libretro_content_is_loaded(double core)
    {
        return __EXT_JNI__libretro_content_is_loaded(core);
    }
    public double __EXT_NATIVE__libretro_update(double core, double seconds)
    {
        return __EXT_JNI__libretro_update(core, seconds);
    }
    public double __EXT_NATIVE__libretro_run(double core, double frames)
    {
        return __EXT_JNI__libretro_run(core, frames);
    }
    public double __EXT_NATIVE__libretro_set_speed(double core, double speed)
    {
        return __EXT_JNI__libretro_set_speed(core, speed);
    }
    public double __EXT_NATIVE__libretro_get_speed(double core)
    {
        return __EXT_JNI__libretro_get_speed(core);
    }
    public double __EXT_NATIVE__libretro_video_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_video_get_info(core, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_video_get_frame(double core)
    {
        return __EXT_JNI__libretro_video_get_frame(core);
    }
    public double __EXT_NATIVE__libretro_video_get_width(double core)
    {
        return __EXT_JNI__libretro_video_get_width(core);
    }
    public double __EXT_NATIVE__libretro_video_get_height(double core)
    {
        return __EXT_JNI__libretro_video_get_height(core);
    }
    public double __EXT_NATIVE__libretro_video_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_video_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_video_hash(double core)
    {
        return __EXT_JNI__libretro_video_hash(core);
    }
    public double __EXT_NATIVE__libretro_audio_set_mode(double core, double mode)
    {
        return __EXT_JNI__libretro_audio_set_mode(core, mode);
    }
    public double __EXT_NATIVE__libretro_audio_set_volume(double core, double volume, double pan)
    {
        return __EXT_JNI__libretro_audio_set_volume(core, volume, pan);
    }
    public double __EXT_NATIVE__libretro_audio_set_latency(double core, double milliseconds)
    {
        return __EXT_JNI__libretro_audio_set_latency(core, milliseconds);
    }
    public double __EXT_NATIVE__libretro_audio_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_audio_get_info(core, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_audio_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_audio_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_audio_suspend(double suspended)
    {
        return __EXT_JNI__libretro_audio_suspend(suspended);
    }
    public double __EXT_NATIVE__libretro_audio_set_master_volume(double volume)
    {
        return __EXT_JNI__libretro_audio_set_master_volume(volume);
    }
    public double __EXT_NATIVE__libretro_input_set_device(double core, double port, double device)
    {
        return __EXT_JNI__libretro_input_set_device(core, port, device);
    }
    public double __EXT_NATIVE__libretro_input_get_devices(double core, double port, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_input_get_devices(core, port, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_input_get_descriptions(double core, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_input_get_descriptions(core, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__libretro_input_set_joypad(double core, double port, double buttons)
    {
        return __EXT_JNI__libretro_input_set_joypad(core, port, buttons);
    }
    public double __EXT_NATIVE__libretro_input_set_button(double core, double port, double button, double value)
    {
        return __EXT_JNI__libretro_input_set_button(core, port, button, value);
    }
    public double __EXT_NATIVE__libretro_input_set_analog(double core, double port, double stick, double x, double y)
    {
        return __EXT_JNI__libretro_input_set_analog(core, port, stick, x, y);
    }
    public double __EXT_NATIVE__libretro_input_set_mouse(double core, double port, double dx, double dy, double buttons)
    {
        return __EXT_JNI__libretro_input_set_mouse(core, port, dx, dy, buttons);
    }
    public double __EXT_NATIVE__libretro_input_set_pointer(double core, double port, double index, double x, double y, double pressed)
    {
        return __EXT_JNI__libretro_input_set_pointer(core, port, index, x, y, pressed);
    }
    public double __EXT_NATIVE__libretro_input_set_lightgun(double core, double port, double x, double y, double buttons)
    {
        return __EXT_JNI__libretro_input_set_lightgun(core, port, x, y, buttons);
    }
    public double __EXT_NATIVE__libretro_input_set_key(double core, double key, double pressed, double character, double modifiers)
    {
        return __EXT_JNI__libretro_input_set_key(core, key, pressed, character, modifiers);
    }
    public double __EXT_NATIVE__libretro_input_clear(double core)
    {
        return __EXT_JNI__libretro_input_clear(core);
    }
    public double __EXT_NATIVE__libretro_input_get_rumble(double core, double port, double motor)
    {
        return __EXT_JNI__libretro_input_get_rumble(core, port, motor);
    }
    public double __EXT_NATIVE__libretro_option_count(double core)
    {
        return __EXT_JNI__libretro_option_count(core);
    }
    public double __EXT_NATIVE__libretro_option_get(double core, double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__libretro_option_get(core, index, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__libretro_option_get_value(double core, String key)
    {
        return __EXT_JNI__libretro_option_get_value(core, key);
    }
    public double __EXT_NATIVE__libretro_option_set_value(double core, String key, String value)
    {
        return __EXT_JNI__libretro_option_set_value(core, key, value);
    }
    public double __EXT_NATIVE__libretro_option_reset(double core)
    {
        return __EXT_JNI__libretro_option_reset(core);
    }
    public double __EXT_NATIVE__libretro_state_size(double core)
    {
        return __EXT_JNI__libretro_state_size(core);
    }
    public double __EXT_NATIVE__libretro_state_save(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_state_save(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_state_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_state_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_memory_size(double core, double memory)
    {
        return __EXT_JNI__libretro_memory_size(core, memory);
    }
    public double __EXT_NATIVE__libretro_memory_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_memory_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_memory_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__libretro_memory_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__libretro_memory_peek(double core, double memory, double address)
    {
        return __EXT_JNI__libretro_memory_peek(core, memory, address);
    }
    public double __EXT_NATIVE__libretro_memory_poke(double core, double memory, double address, double value)
    {
        return __EXT_JNI__libretro_memory_poke(core, memory, address, value);
    }
    public double __EXT_NATIVE__libretro_cheat_set(double core, double index, double enabled, String code)
    {
        return __EXT_JNI__libretro_cheat_set(core, index, enabled, code);
    }
    public double __EXT_NATIVE__libretro_cheat_reset(double core)
    {
        return __EXT_JNI__libretro_cheat_reset(core);
    }
    public double __EXT_NATIVE__libretro_disc_count(double core)
    {
        return __EXT_JNI__libretro_disc_count(core);
    }
    public double __EXT_NATIVE__libretro_disc_get_index(double core)
    {
        return __EXT_JNI__libretro_disc_get_index(core);
    }
    public double __EXT_NATIVE__libretro_disc_set_index(double core, double index)
    {
        return __EXT_JNI__libretro_disc_set_index(core, index);
    }
    public String __EXT_NATIVE__libretro_disc_get_label(double core, double index)
    {
        return __EXT_JNI__libretro_disc_get_label(core, index);
    }
    public double __EXT_NATIVE__libretro_disc_add(double core, String path)
    {
        return __EXT_JNI__libretro_disc_add(core, path);
    }
}