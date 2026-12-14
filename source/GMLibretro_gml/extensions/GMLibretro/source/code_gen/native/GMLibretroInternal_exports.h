// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLibretro_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLibretro_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__libretro_get_version();
GMEXPORT double __EXT_NATIVE__libretro_last_error_code();
GMEXPORT char* __EXT_NATIVE__libretro_last_error();
GMEXPORT double __EXT_NATIVE__libretro_is_valid(double core);
GMEXPORT double __EXT_NATIVE__libretro_destroy_all();
GMEXPORT double __EXT_NATIVE__libretro_set_event_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_clear_event_callback();
GMEXPORT double __EXT_NATIVE__libretro_set_log_level(double level);
GMEXPORT double __EXT_NATIVE__libretro_set_save_area(char* path);
GMEXPORT double __EXT_NATIVE__libretro_set_directory(double directory, char* path);
GMEXPORT char* __EXT_NATIVE__libretro_get_directory(double directory);
GMEXPORT double __EXT_NATIVE__libretro_set_user(char* language, char* username);
GMEXPORT double __EXT_NATIVE__libretro_core_probe(char* path, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_core_load(char* path);
GMEXPORT double __EXT_NATIVE__libretro_core_unload(double core);
GMEXPORT double __EXT_NATIVE__libretro_core_get_info(double core, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_core_reset(double core);
GMEXPORT double __EXT_NATIVE__libretro_content_load(double core, char* path);
GMEXPORT double __EXT_NATIVE__libretro_content_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_content_load_none(double core);
GMEXPORT double __EXT_NATIVE__libretro_content_unload(double core);
GMEXPORT double __EXT_NATIVE__libretro_content_is_loaded(double core);
GMEXPORT double __EXT_NATIVE__libretro_update(double core, double seconds);
GMEXPORT double __EXT_NATIVE__libretro_run(double core, double frames);
GMEXPORT double __EXT_NATIVE__libretro_set_speed(double core, double speed);
GMEXPORT double __EXT_NATIVE__libretro_get_speed(double core);
GMEXPORT double __EXT_NATIVE__libretro_video_get_info(double core, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_video_get_frame(double core);
GMEXPORT double __EXT_NATIVE__libretro_video_get_width(double core);
GMEXPORT double __EXT_NATIVE__libretro_video_get_height(double core);
GMEXPORT double __EXT_NATIVE__libretro_video_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_video_hash(double core);
GMEXPORT double __EXT_NATIVE__libretro_audio_set_mode(double core, double mode);
GMEXPORT double __EXT_NATIVE__libretro_audio_set_volume(double core, double volume, double pan);
GMEXPORT double __EXT_NATIVE__libretro_audio_set_latency(double core, double milliseconds);
GMEXPORT double __EXT_NATIVE__libretro_audio_get_info(double core, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_audio_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_audio_suspend(double suspended);
GMEXPORT double __EXT_NATIVE__libretro_audio_set_master_volume(double volume);
GMEXPORT double __EXT_NATIVE__libretro_input_set_device(double core, double port, double device);
GMEXPORT double __EXT_NATIVE__libretro_input_get_devices(double core, double port, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_input_get_descriptions(double core, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_input_set_joypad(double core, double port, double buttons);
GMEXPORT double __EXT_NATIVE__libretro_input_set_button(double core, double port, double button, double value);
GMEXPORT double __EXT_NATIVE__libretro_input_set_analog(double core, double port, double stick, double x, double y);
GMEXPORT double __EXT_NATIVE__libretro_input_set_mouse(double core, double port, double dx, double dy, double buttons);
GMEXPORT double __EXT_NATIVE__libretro_input_set_pointer(double core, double port, double index, double x, double y, double pressed);
GMEXPORT double __EXT_NATIVE__libretro_input_set_lightgun(double core, double port, double x, double y, double buttons);
GMEXPORT double __EXT_NATIVE__libretro_input_set_key(double core, double key, double pressed, double character, double modifiers);
GMEXPORT double __EXT_NATIVE__libretro_input_clear(double core);
GMEXPORT double __EXT_NATIVE__libretro_input_get_rumble(double core, double port, double motor);
GMEXPORT double __EXT_NATIVE__libretro_option_count(double core);
GMEXPORT double __EXT_NATIVE__libretro_option_get(double core, double index, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__libretro_option_get_value(double core, char* key);
GMEXPORT double __EXT_NATIVE__libretro_option_set_value(double core, char* key, char* value);
GMEXPORT double __EXT_NATIVE__libretro_option_reset(double core);
GMEXPORT double __EXT_NATIVE__libretro_state_size(double core);
GMEXPORT double __EXT_NATIVE__libretro_state_save(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_state_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_memory_size(double core, double memory);
GMEXPORT double __EXT_NATIVE__libretro_memory_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_memory_write(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__libretro_memory_peek(double core, double memory, double address);
GMEXPORT double __EXT_NATIVE__libretro_memory_poke(double core, double memory, double address, double value);
GMEXPORT double __EXT_NATIVE__libretro_cheat_set(double core, double index, double enabled, char* code);
GMEXPORT double __EXT_NATIVE__libretro_cheat_reset(double core);
GMEXPORT double __EXT_NATIVE__libretro_disc_count(double core);
GMEXPORT double __EXT_NATIVE__libretro_disc_get_index(double core);
GMEXPORT double __EXT_NATIVE__libretro_disc_set_index(double core, double index);
GMEXPORT char* __EXT_NATIVE__libretro_disc_get_label(double core, double index);
GMEXPORT double __EXT_NATIVE__libretro_disc_add(double core, char* path);

