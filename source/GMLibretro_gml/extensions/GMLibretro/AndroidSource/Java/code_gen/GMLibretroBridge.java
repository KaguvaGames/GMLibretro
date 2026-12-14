package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMLibretroBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMLibretro");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMLibretro_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMLibretro_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__libretro_get_version();
    public static native double __EXT_JNI__libretro_last_error_code();
    public static native String __EXT_JNI__libretro_last_error();
    public static native double __EXT_JNI__libretro_is_valid(double core);
    public static native double __EXT_JNI__libretro_destroy_all();
    public static native double __EXT_JNI__libretro_set_event_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_clear_event_callback();
    public static native double __EXT_JNI__libretro_set_log_level(double level);
    public static native double __EXT_JNI__libretro_set_save_area(String path);
    public static native double __EXT_JNI__libretro_set_directory(double directory, String path);
    public static native String __EXT_JNI__libretro_get_directory(double directory);
    public static native double __EXT_JNI__libretro_set_user(String language, String username);
    public static native double __EXT_JNI__libretro_core_probe(String path, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_core_load(String path);
    public static native double __EXT_JNI__libretro_core_unload(double core);
    public static native double __EXT_JNI__libretro_core_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_core_reset(double core);
    public static native double __EXT_JNI__libretro_content_load(double core, String path);
    public static native double __EXT_JNI__libretro_content_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_content_load_none(double core);
    public static native double __EXT_JNI__libretro_content_unload(double core);
    public static native double __EXT_JNI__libretro_content_is_loaded(double core);
    public static native double __EXT_JNI__libretro_update(double core, double seconds);
    public static native double __EXT_JNI__libretro_run(double core, double frames);
    public static native double __EXT_JNI__libretro_set_speed(double core, double speed);
    public static native double __EXT_JNI__libretro_get_speed(double core);
    public static native double __EXT_JNI__libretro_video_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_video_get_frame(double core);
    public static native double __EXT_JNI__libretro_video_get_width(double core);
    public static native double __EXT_JNI__libretro_video_get_height(double core);
    public static native double __EXT_JNI__libretro_video_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_video_hash(double core);
    public static native double __EXT_JNI__libretro_audio_set_mode(double core, double mode);
    public static native double __EXT_JNI__libretro_audio_set_volume(double core, double volume, double pan);
    public static native double __EXT_JNI__libretro_audio_set_latency(double core, double milliseconds);
    public static native double __EXT_JNI__libretro_audio_get_info(double core, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_audio_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_audio_suspend(double suspended);
    public static native double __EXT_JNI__libretro_audio_set_master_volume(double volume);
    public static native double __EXT_JNI__libretro_input_set_device(double core, double port, double device);
    public static native double __EXT_JNI__libretro_input_get_devices(double core, double port, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_input_get_descriptions(double core, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__libretro_input_set_joypad(double core, double port, double buttons);
    public static native double __EXT_JNI__libretro_input_set_button(double core, double port, double button, double value);
    public static native double __EXT_JNI__libretro_input_set_analog(double core, double port, double stick, double x, double y);
    public static native double __EXT_JNI__libretro_input_set_mouse(double core, double port, double dx, double dy, double buttons);
    public static native double __EXT_JNI__libretro_input_set_pointer(double core, double port, double index, double x, double y, double pressed);
    public static native double __EXT_JNI__libretro_input_set_lightgun(double core, double port, double x, double y, double buttons);
    public static native double __EXT_JNI__libretro_input_set_key(double core, double key, double pressed, double character, double modifiers);
    public static native double __EXT_JNI__libretro_input_clear(double core);
    public static native double __EXT_JNI__libretro_input_get_rumble(double core, double port, double motor);
    public static native double __EXT_JNI__libretro_option_count(double core);
    public static native double __EXT_JNI__libretro_option_get(double core, double index, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__libretro_option_get_value(double core, String key);
    public static native double __EXT_JNI__libretro_option_set_value(double core, String key, String value);
    public static native double __EXT_JNI__libretro_option_reset(double core);
    public static native double __EXT_JNI__libretro_state_size(double core);
    public static native double __EXT_JNI__libretro_state_save(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_state_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_memory_size(double core, double memory);
    public static native double __EXT_JNI__libretro_memory_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_memory_write(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__libretro_memory_peek(double core, double memory, double address);
    public static native double __EXT_JNI__libretro_memory_poke(double core, double memory, double address, double value);
    public static native double __EXT_JNI__libretro_cheat_set(double core, double index, double enabled, String code);
    public static native double __EXT_JNI__libretro_cheat_reset(double core);
    public static native double __EXT_JNI__libretro_disc_count(double core);
    public static native double __EXT_JNI__libretro_disc_get_index(double core);
    public static native double __EXT_JNI__libretro_disc_set_index(double core, double index);
    public static native String __EXT_JNI__libretro_disc_get_label(double core, double index);
    public static native double __EXT_JNI__libretro_disc_add(double core, String path);
}