// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMLibretroInternal_ios.h"
#import "native/GMLibretroInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMLibretroInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMLibretroInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__libretro_get_version
{
    return __EXT_NATIVE__libretro_get_version();
}
- (double)__EXT_NATIVE__libretro_last_error_code
{
    return __EXT_NATIVE__libretro_last_error_code();
}
- (char*)__EXT_NATIVE__libretro_last_error
{
    return __EXT_NATIVE__libretro_last_error();
}
- (double)__EXT_NATIVE__libretro_is_valid:(double)core
{
    return __EXT_NATIVE__libretro_is_valid(core);
}
- (double)__EXT_NATIVE__libretro_destroy_all
{
    return __EXT_NATIVE__libretro_destroy_all();
}
- (double)__EXT_NATIVE__libretro_set_event_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_set_event_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_clear_event_callback
{
    return __EXT_NATIVE__libretro_clear_event_callback();
}
- (double)__EXT_NATIVE__libretro_set_log_level:(double)level
{
    return __EXT_NATIVE__libretro_set_log_level(level);
}
- (double)__EXT_NATIVE__libretro_set_save_area:(char*)path
{
    return __EXT_NATIVE__libretro_set_save_area(path);
}
- (double)__EXT_NATIVE__libretro_set_directory:(double)directory arg1:(char*)path
{
    return __EXT_NATIVE__libretro_set_directory(directory, path);
}
- (char*)__EXT_NATIVE__libretro_get_directory:(double)directory
{
    return __EXT_NATIVE__libretro_get_directory(directory);
}
- (double)__EXT_NATIVE__libretro_set_user:(char*)language arg1:(char*)username
{
    return __EXT_NATIVE__libretro_set_user(language, username);
}
- (double)__EXT_NATIVE__libretro_core_probe:(char*)path arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_core_probe(path, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_core_load:(char*)path
{
    return __EXT_NATIVE__libretro_core_load(path);
}
- (double)__EXT_NATIVE__libretro_core_unload:(double)core
{
    return __EXT_NATIVE__libretro_core_unload(core);
}
- (double)__EXT_NATIVE__libretro_core_get_info:(double)core arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_core_get_info(core, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_core_reset:(double)core
{
    return __EXT_NATIVE__libretro_core_reset(core);
}
- (double)__EXT_NATIVE__libretro_content_load:(double)core arg1:(char*)path
{
    return __EXT_NATIVE__libretro_content_load(core, path);
}
- (double)__EXT_NATIVE__libretro_content_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_content_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_content_load_none:(double)core
{
    return __EXT_NATIVE__libretro_content_load_none(core);
}
- (double)__EXT_NATIVE__libretro_content_unload:(double)core
{
    return __EXT_NATIVE__libretro_content_unload(core);
}
- (double)__EXT_NATIVE__libretro_content_is_loaded:(double)core
{
    return __EXT_NATIVE__libretro_content_is_loaded(core);
}
- (double)__EXT_NATIVE__libretro_update:(double)core arg1:(double)seconds
{
    return __EXT_NATIVE__libretro_update(core, seconds);
}
- (double)__EXT_NATIVE__libretro_run:(double)core arg1:(double)frames
{
    return __EXT_NATIVE__libretro_run(core, frames);
}
- (double)__EXT_NATIVE__libretro_set_speed:(double)core arg1:(double)speed
{
    return __EXT_NATIVE__libretro_set_speed(core, speed);
}
- (double)__EXT_NATIVE__libretro_get_speed:(double)core
{
    return __EXT_NATIVE__libretro_get_speed(core);
}
- (double)__EXT_NATIVE__libretro_video_get_info:(double)core arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_video_get_info(core, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_video_get_frame:(double)core
{
    return __EXT_NATIVE__libretro_video_get_frame(core);
}
- (double)__EXT_NATIVE__libretro_video_get_width:(double)core
{
    return __EXT_NATIVE__libretro_video_get_width(core);
}
- (double)__EXT_NATIVE__libretro_video_get_height:(double)core
{
    return __EXT_NATIVE__libretro_video_get_height(core);
}
- (double)__EXT_NATIVE__libretro_video_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_video_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_video_hash:(double)core
{
    return __EXT_NATIVE__libretro_video_hash(core);
}
- (double)__EXT_NATIVE__libretro_audio_set_mode:(double)core arg1:(double)mode
{
    return __EXT_NATIVE__libretro_audio_set_mode(core, mode);
}
- (double)__EXT_NATIVE__libretro_audio_set_volume:(double)core arg1:(double)volume arg2:(double)pan
{
    return __EXT_NATIVE__libretro_audio_set_volume(core, volume, pan);
}
- (double)__EXT_NATIVE__libretro_audio_set_latency:(double)core arg1:(double)milliseconds
{
    return __EXT_NATIVE__libretro_audio_set_latency(core, milliseconds);
}
- (double)__EXT_NATIVE__libretro_audio_get_info:(double)core arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_audio_get_info(core, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_audio_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_audio_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_audio_suspend:(double)suspended
{
    return __EXT_NATIVE__libretro_audio_suspend(suspended);
}
- (double)__EXT_NATIVE__libretro_audio_set_master_volume:(double)volume
{
    return __EXT_NATIVE__libretro_audio_set_master_volume(volume);
}
- (double)__EXT_NATIVE__libretro_input_set_device:(double)core arg1:(double)port arg2:(double)device
{
    return __EXT_NATIVE__libretro_input_set_device(core, port, device);
}
- (double)__EXT_NATIVE__libretro_input_get_devices:(double)core arg1:(double)port arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_input_get_devices(core, port, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_input_get_descriptions:(double)core arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_input_get_descriptions(core, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__libretro_input_set_joypad:(double)core arg1:(double)port arg2:(double)buttons
{
    return __EXT_NATIVE__libretro_input_set_joypad(core, port, buttons);
}
- (double)__EXT_NATIVE__libretro_input_set_button:(double)core arg1:(double)port arg2:(double)button arg3:(double)value
{
    return __EXT_NATIVE__libretro_input_set_button(core, port, button, value);
}
- (double)__EXT_NATIVE__libretro_input_set_analog:(double)core arg1:(double)port arg2:(double)stick arg3:(double)x arg4:(double)y
{
    return __EXT_NATIVE__libretro_input_set_analog(core, port, stick, x, y);
}
- (double)__EXT_NATIVE__libretro_input_set_mouse:(double)core arg1:(double)port arg2:(double)dx arg3:(double)dy arg4:(double)buttons
{
    return __EXT_NATIVE__libretro_input_set_mouse(core, port, dx, dy, buttons);
}
- (double)__EXT_NATIVE__libretro_input_set_pointer:(double)core arg1:(double)port arg2:(double)index arg3:(double)x arg4:(double)y arg5:(double)pressed
{
    return __EXT_NATIVE__libretro_input_set_pointer(core, port, index, x, y, pressed);
}
- (double)__EXT_NATIVE__libretro_input_set_lightgun:(double)core arg1:(double)port arg2:(double)x arg3:(double)y arg4:(double)buttons
{
    return __EXT_NATIVE__libretro_input_set_lightgun(core, port, x, y, buttons);
}
- (double)__EXT_NATIVE__libretro_input_set_key:(double)core arg1:(double)key arg2:(double)pressed arg3:(double)character arg4:(double)modifiers
{
    return __EXT_NATIVE__libretro_input_set_key(core, key, pressed, character, modifiers);
}
- (double)__EXT_NATIVE__libretro_input_clear:(double)core
{
    return __EXT_NATIVE__libretro_input_clear(core);
}
- (double)__EXT_NATIVE__libretro_input_get_rumble:(double)core arg1:(double)port arg2:(double)motor
{
    return __EXT_NATIVE__libretro_input_get_rumble(core, port, motor);
}
- (double)__EXT_NATIVE__libretro_option_count:(double)core
{
    return __EXT_NATIVE__libretro_option_count(core);
}
- (double)__EXT_NATIVE__libretro_option_get:(double)core arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__libretro_option_get(core, index, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__libretro_option_get_value:(double)core arg1:(char*)key
{
    return __EXT_NATIVE__libretro_option_get_value(core, key);
}
- (double)__EXT_NATIVE__libretro_option_set_value:(double)core arg1:(char*)key arg2:(char*)value
{
    return __EXT_NATIVE__libretro_option_set_value(core, key, value);
}
- (double)__EXT_NATIVE__libretro_option_reset:(double)core
{
    return __EXT_NATIVE__libretro_option_reset(core);
}
- (double)__EXT_NATIVE__libretro_state_size:(double)core
{
    return __EXT_NATIVE__libretro_state_size(core);
}
- (double)__EXT_NATIVE__libretro_state_save:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_state_save(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_state_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_state_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_memory_size:(double)core arg1:(double)memory
{
    return __EXT_NATIVE__libretro_memory_size(core, memory);
}
- (double)__EXT_NATIVE__libretro_memory_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_memory_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_memory_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__libretro_memory_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__libretro_memory_peek:(double)core arg1:(double)memory arg2:(double)address
{
    return __EXT_NATIVE__libretro_memory_peek(core, memory, address);
}
- (double)__EXT_NATIVE__libretro_memory_poke:(double)core arg1:(double)memory arg2:(double)address arg3:(double)value
{
    return __EXT_NATIVE__libretro_memory_poke(core, memory, address, value);
}
- (double)__EXT_NATIVE__libretro_cheat_set:(double)core arg1:(double)index arg2:(double)enabled arg3:(char*)code
{
    return __EXT_NATIVE__libretro_cheat_set(core, index, enabled, code);
}
- (double)__EXT_NATIVE__libretro_cheat_reset:(double)core
{
    return __EXT_NATIVE__libretro_cheat_reset(core);
}
- (double)__EXT_NATIVE__libretro_disc_count:(double)core
{
    return __EXT_NATIVE__libretro_disc_count(core);
}
- (double)__EXT_NATIVE__libretro_disc_get_index:(double)core
{
    return __EXT_NATIVE__libretro_disc_get_index(core);
}
- (double)__EXT_NATIVE__libretro_disc_set_index:(double)core arg1:(double)index
{
    return __EXT_NATIVE__libretro_disc_set_index(core, index);
}
- (char*)__EXT_NATIVE__libretro_disc_get_label:(double)core arg1:(double)index
{
    return __EXT_NATIVE__libretro_disc_get_label(core, index);
}
- (double)__EXT_NATIVE__libretro_disc_add:(double)core arg1:(char*)path
{
    return __EXT_NATIVE__libretro_disc_add(core, path);
}
- (double)__EXT_NATIVE__GMLibretro_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLibretro_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMLibretro_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLibretro_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

