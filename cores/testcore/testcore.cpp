// GMLibretro's test core: a libretro core that is no emulator at all. Every pixel, sound sample and byte of memory
// follows a formula, so the demo's self-test can check exactly what comes out of the frontend.
//
// Picture   64 x 48 (or 96 x 64: option testcore_size), in the three pixel formats, with padding after each row.
//           Frame n (from 0), pixel (x, y), s = the game's seed byte:
//             xrgb8888: r = (x * 3 + n) & 255, g = (y * 5 + s) & 255, b = (x ^ y) & 255
//             rgb565:   r = (x + n) & 31,      g = (y + s) & 63,      b = (x ^ y) & 31
//             0rgb1555: r = (x + n) & 31,      g = (y + s) & 31,      b = (x ^ y) & 31
//           Every 4th frame (n % 4 == 3) says "same picture again".
// Sound     36000 per second, 600 per frame; sample k: left = ((k * 97) & 0x3FFF) - 0x2000, right = -left
// Memory    SYSTEM_RAM: what the core saw (see the RAM_ numbers). SAVE_RAM: 64 bytes; byte 1 counts presses of A
// Games     "GMT1" + one seed byte. *.gmt are read from memory, *.gmf only from a file
//
// MIT licence, as the rest of GMLibretro.
#include "libretro.h"

#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <stdexcept>

namespace
{
    enum
    {
        RAM_FRAME = 0,      // u32
        RAM_PAD0 = 4,       // u16, read as a bit mask
        RAM_PAD1 = 6,       // u16, read button by button
        RAM_STICKS = 8,     // 4 x s16: left x, y, right x, y
        RAM_TRIGGERS = 16,  // 2 x s16: L2, R2
        RAM_MOUSE = 20,     // 2 x s16, added up
        RAM_MOUSE_BTN = 24, // u16: bit = RETRO_DEVICE_ID_MOUSE_*
        RAM_POINTER = 26,   // 2 x s16, then u8 pressed, u8 count
        RAM_GUN = 32,       // 2 x s16, then u16: bit = RETRO_DEVICE_ID_LIGHTGUN_*
        RAM_KEY = 40,       // u16 last key, u8 down, u8 'a' polled, u32 character, u16 modifiers
        RAM_DEVICE = 52,    // u16 device plugged into port 0
        RAM_RESETS = 56,    // u8
        RAM_CHEATS = 57,    // u8 cheats set
        RAM_OPTIONS = 58,   // u8 times the options changed
        RAM_WHEEL = 59,     // u8 wheel notches up
        RAM_SEED = 60,      // u8
        RAM_FROM_FILE = 61, // u8: 1 = the game was read from a file by the core
        RAM_DISC = 62,      // u8
        RAM_TIME = 64       // u32: microseconds of the last frame time callback
    };

    enum Format { Xrgb8888, Rgb565, Xrgb1555 };

    retro_environment_t env;
    retro_video_refresh_t video;
    retro_audio_sample_t audio_one;
    retro_audio_sample_batch_t audio_many;
    retro_input_poll_t input_poll;
    retro_input_state_t input;
    retro_set_rumble_state_t rumble;
    retro_log_printf_t logger;

    unsigned char ram[256];
    unsigned char sram[64];
    unsigned frame;
    unsigned width = 64, height = 48;
    Format format = Xrgb8888;
    unsigned last_pad;
    bool throw_next;
    unsigned char pixels[128 * 4 * 96];

    void RETRO_CALLCONV no_log(retro_log_level, const char*, ...) {}

    template<class T>
    void put(int at, T v)
    {
        std::memcpy(ram + at, &v, sizeof(v));
    }
    template<class T>
    T get(int at)
    {
        T v;
        std::memcpy(&v, ram + at, sizeof(v));
        return v;
    }

    const char* option(const char* key)
    {
        retro_variable v = {key, nullptr};
        return env(RETRO_ENVIRONMENT_GET_VARIABLE, &v) && v.value ? v.value : "";
    }

    // --- options
    retro_core_option_v2_category categories[] = {{"video", "Picture", "How the picture is made"}, {nullptr, nullptr, nullptr}};
    retro_core_option_v2_definition definitions[] = {
        {"testcore_format", "Pixel format", "Format", "Format of the pixels (when a game starts)", nullptr, "video",
         {{"xrgb8888", "24 bits"}, {"rgb565", "16 bits"}, {"0rgb1555", "15 bits"}, {nullptr, nullptr}}, "xrgb8888"},
        {"testcore_size", "Picture size", "Size", "Changes at once", nullptr, "video",
         {{"small", "64 x 48"}, {"large", "96 x 64"}, {nullptr, nullptr}}, "small"},
        {"testcore_extra", "Only for large pictures", nullptr, "Hidden while the picture is small", nullptr, nullptr,
         {{"off", nullptr}, {"on", nullptr}, {nullptr, nullptr}}, "off"},
        {"testcore_rotation", "Rotation", nullptr, nullptr, nullptr, nullptr, {{"0", nullptr}, {"90", nullptr}, {nullptr, nullptr}}, "0"},
        {"testcore_gpu", "Ask for a GPU", nullptr, "Makes the core ask for hardware rendering, and refuse to start without it", nullptr, nullptr,
         {{"no", nullptr}, {"yes", nullptr}, {nullptr, nullptr}}, "no"},
        {nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, {{nullptr, nullptr}}, nullptr}};
    retro_core_options_v2 options = {categories, definitions};

    bool RETRO_CALLCONV update_display()
    {
        static bool shown = true;
        const bool show = std::strcmp(option("testcore_size"), "large") == 0;
        if (show == shown) return false;
        shown = show;
        retro_core_option_display d = {"testcore_extra", show};
        env(RETRO_ENVIRONMENT_SET_CORE_OPTIONS_DISPLAY, &d);
        return true;
    }

    retro_game_geometry geometry()
    {
        retro_game_geometry g;
        g.base_width = width;
        g.base_height = height;
        g.max_width = 128;
        g.max_height = 96;
        g.aspect_ratio = 4.0f / 3.0f;
        return g;
    }

    void read_options(bool starting)
    {
        const bool large = std::strcmp(option("testcore_size"), "large") == 0;
        const unsigned w = large ? 96 : 64, h = large ? 64 : 48;
        if (w != width || starting)
        {
            width = w;
            height = h;
            retro_game_geometry g = geometry();
            if (!starting) env(RETRO_ENVIRONMENT_SET_GEOMETRY, &g);
        }
        unsigned turn = std::strcmp(option("testcore_rotation"), "90") == 0 ? 1 : 0;
        env(RETRO_ENVIRONMENT_SET_ROTATION, &turn);
    }

    // --- discs
    bool tray_open;
    unsigned disc, discs = 2;
    bool RETRO_CALLCONV set_eject(bool open) { tray_open = open; return true; }
    bool RETRO_CALLCONV get_eject() { return tray_open; }
    unsigned RETRO_CALLCONV get_index() { return disc; }
    bool RETRO_CALLCONV set_index(unsigned i)
    {
        if (!tray_open || i > discs) return false;
        disc = i;
        ram[RAM_DISC] = static_cast<unsigned char>(i);
        return true;
    }
    unsigned RETRO_CALLCONV get_count() { return discs; }
    bool RETRO_CALLCONV replace(unsigned i, const retro_game_info* info) { return tray_open && i < discs && info && info->path; }
    bool RETRO_CALLCONV add() { ++discs; return true; }
    bool RETRO_CALLCONV initial(unsigned, const char*) { return true; }
    bool RETRO_CALLCONV image_path(unsigned, char*, size_t) { return false; }
    bool RETRO_CALLCONV image_label(unsigned i, char* s, size_t len) { return std::snprintf(s, len, "Disc %u", i + 1) > 0; }

    void RETRO_CALLCONV on_key(bool down, unsigned code, uint32_t character, uint16_t modifiers)
    {
        put<uint16_t>(RAM_KEY, static_cast<uint16_t>(code));
        ram[RAM_KEY + 2] = down ? 1 : 0;
        put<uint32_t>(RAM_KEY + 4, character);
        put<uint16_t>(RAM_KEY + 8, modifiers);
    }
    void RETRO_CALLCONV on_frame_time(retro_usec_t t) { put<uint32_t>(RAM_TIME, static_cast<uint32_t>(t)); }

    void draw()
    {
        // always room for 128 pixels per row: the frontend must use the pitch
        const unsigned bytes = format == Xrgb8888 ? 4 : 2;
        const size_t pitch = 128 * bytes;
        std::memset(pixels, 0xCD, sizeof(pixels));
        const unsigned s = ram[RAM_SEED];
        for (unsigned y = 0; y < height; ++y)
            for (unsigned x = 0; x < width; ++x)
            {
                unsigned char* p = pixels + y * pitch + x * bytes;
                if (format == Xrgb8888)
                {
                    const uint32_t v = ((x * 3 + frame) & 255) << 16 | ((y * 5 + s) & 255) << 8 | ((x ^ y) & 255);
                    std::memcpy(p, &v, 4);
                }
                else
                {
                    const unsigned r = (x + frame) & 31, b = (x ^ y) & 31;
                    const uint16_t v = static_cast<uint16_t>(format == Rgb565 ? r << 11 | ((y + s) & 63) << 5 | b : r << 10 | ((y + s) & 31) << 5 | b);
                    std::memcpy(p, &v, 2);
                }
            }
        video(pixels, width, height, pitch);
    }
}

#if defined(_WIN32)
#define CORE_API extern "C" __declspec(dllexport)
#else
#define CORE_API extern "C" __attribute__((visibility("default")))
#endif
#undef RETRO_API
#define RETRO_API CORE_API

CORE_API unsigned retro_api_version() { return RETRO_API_VERSION; }

CORE_API void retro_set_environment(retro_environment_t cb)
{
    env = cb;
    bool yes = true;
    env(RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME, &yes);
    unsigned version = 0;
    if (env(RETRO_ENVIRONMENT_GET_CORE_OPTIONS_VERSION, &version) && version >= 2) env(RETRO_ENVIRONMENT_SET_CORE_OPTIONS_V2, &options);
    static retro_core_options_update_display_callback display = {update_display};
    env(RETRO_ENVIRONMENT_SET_CORE_OPTIONS_UPDATE_DISPLAY_CALLBACK, &display);
    static const retro_system_content_info_override overrides[] = {{"gmf", true, false}, {"gmt", false, true}, {nullptr, false, false}};
    env(RETRO_ENVIRONMENT_SET_CONTENT_INFO_OVERRIDE, const_cast<retro_system_content_info_override*>(overrides));
    static const retro_controller_description types[] = {{"RetroPad", RETRO_DEVICE_JOYPAD}, {"Test Paddle", RETRO_DEVICE_SUBCLASS(RETRO_DEVICE_ANALOG, 0)}};
    static const retro_controller_info ports[] = {{types, 2}, {types, 1}, {nullptr, 0}};
    env(RETRO_ENVIRONMENT_SET_CONTROLLER_INFO, const_cast<retro_controller_info*>(ports));
}

CORE_API void retro_init()
{
    retro_log_callback l;
    logger = env(RETRO_ENVIRONMENT_GET_LOG_INTERFACE, &l) ? l.log : no_log;
    unsigned level = 1;
    env(RETRO_ENVIRONMENT_SET_PERFORMANCE_LEVEL, &level);
    logger(RETRO_LOG_INFO, "test core ready, number %d\n", 42);
}
CORE_API void retro_deinit() {}

CORE_API void retro_set_video_refresh(retro_video_refresh_t cb) { video = cb; }
CORE_API void retro_set_audio_sample(retro_audio_sample_t cb) { audio_one = cb; }
CORE_API void retro_set_audio_sample_batch(retro_audio_sample_batch_t cb) { audio_many = cb; }
CORE_API void retro_set_input_poll(retro_input_poll_t cb) { input_poll = cb; }
CORE_API void retro_set_input_state(retro_input_state_t cb) { input = cb; }

CORE_API void retro_get_system_info(retro_system_info* info)
{
    std::memset(info, 0, sizeof(*info));
    info->library_name = "GMLibretro Test Core";
    info->library_version = "1.0";
    info->valid_extensions = "gmt|GMF";
}

CORE_API void retro_get_system_av_info(retro_system_av_info* info)
{
    info->geometry = geometry();
    info->timing.fps = 60;
    info->timing.sample_rate = 36000;
}

CORE_API void retro_set_controller_port_device(unsigned port, unsigned device)
{
    if (port == 0) put<uint16_t>(RAM_DEVICE, static_cast<uint16_t>(device));
}

CORE_API void retro_reset()
{
    const unsigned char seed = ram[RAM_SEED], resets = ram[RAM_RESETS];
    std::memset(ram, 0, sizeof(ram));
    ram[RAM_SEED] = seed;
    ram[RAM_RESETS] = static_cast<unsigned char>(resets + 1);
    frame = 0;
    retro_message m = {"the test core was reset", 120};
    env(RETRO_ENVIRONMENT_SET_MESSAGE, &m);
}

CORE_API bool retro_load_game(const retro_game_info* game)
{
    std::memset(ram, 0, sizeof(ram));
    std::memset(sram, 0, sizeof(sram));
    sram[0] = 0xAB;
    frame = 0;
    last_pad = 0;
    throw_next = false;
    tray_open = false;
    disc = 0;
    discs = 2;
    if (std::strcmp(option("testcore_gpu"), "yes") == 0)
    {
        retro_hw_render_callback hw;
        std::memset(&hw, 0, sizeof(hw));
        hw.context_type = RETRO_HW_CONTEXT_OPENGL_CORE;
        if (!env(RETRO_ENVIRONMENT_SET_HW_RENDER, &hw)) return false;
    }
    if (game)
    {
        unsigned char head[5] = {};
        if (game->data && game->size >= 5) std::memcpy(head, game->data, 5);
        else if (game->path)
        {
            if (std::FILE* f = std::fopen(game->path, "rb"))
            {
                if (std::fread(head, 1, 5, f) != 5) head[0] = 0;
                std::fclose(f);
                ram[RAM_FROM_FILE] = 1;
            }
        }
        if (std::memcmp(head, "GMT1", 4) != 0)
        {
            logger(RETRO_LOG_ERROR, "not a GMT1 game\n");
            return false;
        }
        ram[RAM_SEED] = head[4];
    }
    const char* f = option("testcore_format");
    format = std::strcmp(f, "rgb565") == 0 ? Rgb565 : std::strcmp(f, "0rgb1555") == 0 ? Xrgb1555 : Xrgb8888;
    if (format != Xrgb1555) // 0RGB1555 is what a core gets when it asks for nothing
    {
        retro_pixel_format pf = format == Xrgb8888 ? RETRO_PIXEL_FORMAT_XRGB8888 : RETRO_PIXEL_FORMAT_RGB565;
        if (!env(RETRO_ENVIRONMENT_SET_PIXEL_FORMAT, &pf)) return false;
    }
    read_options(true);

    static retro_input_descriptor buttons[] = {{0, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_A, "Count"},
                                               {0, RETRO_DEVICE_ANALOG, RETRO_DEVICE_INDEX_ANALOG_LEFT, RETRO_DEVICE_ID_ANALOG_X, "Steer"},
                                               {0, 0, 0, 0, nullptr}};
    env(RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS, buttons);
    retro_rumble_interface r;
    rumble = env(RETRO_ENVIRONMENT_GET_RUMBLE_INTERFACE, &r) ? r.set_rumble_state : nullptr;
    retro_keyboard_callback k = {on_key};
    env(RETRO_ENVIRONMENT_SET_KEYBOARD_CALLBACK, &k);
    retro_frame_time_callback t = {on_frame_time, 16667};
    env(RETRO_ENVIRONMENT_SET_FRAME_TIME_CALLBACK, &t);
    retro_disk_control_ext_callback d = {set_eject, get_eject, get_index, set_index, get_count, replace, add, initial, image_path, image_label};
    env(RETRO_ENVIRONMENT_SET_DISK_CONTROL_EXT_INTERFACE, &d);
    return true;
}
CORE_API bool retro_load_game_special(unsigned, const retro_game_info*, size_t) { return false; }
CORE_API void retro_unload_game() {}
CORE_API unsigned retro_get_region() { return RETRO_REGION_NTSC; }

CORE_API void retro_run()
{
    bool changed = false;
    if (env(RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE, &changed) && changed)
    {
        ++ram[RAM_OPTIONS];
        read_options(false);
    }

    input_poll();
    const unsigned pad = static_cast<uint16_t>(input(0, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_MASK));
    put<uint16_t>(RAM_PAD0, static_cast<uint16_t>(pad));
    unsigned pad1 = 0;
    for (unsigned i = 0; i < 16; ++i) pad1 |= (input(1, RETRO_DEVICE_JOYPAD, 0, i) ? 1u : 0u) << i;
    put<uint16_t>(RAM_PAD1, static_cast<uint16_t>(pad1));
    for (unsigned i = 0; i < 4; ++i) put<int16_t>(RAM_STICKS + static_cast<int>(i) * 2, input(0, RETRO_DEVICE_ANALOG, i / 2, i % 2));
    put<int16_t>(RAM_TRIGGERS, input(0, RETRO_DEVICE_ANALOG, RETRO_DEVICE_INDEX_ANALOG_BUTTON, RETRO_DEVICE_ID_JOYPAD_L2));
    put<int16_t>(RAM_TRIGGERS + 2, input(0, RETRO_DEVICE_ANALOG, RETRO_DEVICE_INDEX_ANALOG_BUTTON, RETRO_DEVICE_ID_JOYPAD_R2));
    put<int16_t>(RAM_MOUSE, static_cast<int16_t>(get<int16_t>(RAM_MOUSE) + input(0, RETRO_DEVICE_MOUSE, 0, RETRO_DEVICE_ID_MOUSE_X)));
    put<int16_t>(RAM_MOUSE + 2, static_cast<int16_t>(get<int16_t>(RAM_MOUSE + 2) + input(0, RETRO_DEVICE_MOUSE, 0, RETRO_DEVICE_ID_MOUSE_Y)));
    unsigned mouse = 0, gun = 0;
    for (unsigned i = RETRO_DEVICE_ID_MOUSE_LEFT; i <= RETRO_DEVICE_ID_MOUSE_BUTTON_5; ++i) mouse |= (input(0, RETRO_DEVICE_MOUSE, 0, i) ? 1u : 0u) << i;
    put<uint16_t>(RAM_MOUSE_BTN, static_cast<uint16_t>(mouse));
    if (mouse >> RETRO_DEVICE_ID_MOUSE_WHEELUP & 1) ++ram[RAM_WHEEL];
    put<int16_t>(RAM_POINTER, input(0, RETRO_DEVICE_POINTER, 1, RETRO_DEVICE_ID_POINTER_X));
    put<int16_t>(RAM_POINTER + 2, input(0, RETRO_DEVICE_POINTER, 1, RETRO_DEVICE_ID_POINTER_Y));
    ram[RAM_POINTER + 4] = input(0, RETRO_DEVICE_POINTER, 1, RETRO_DEVICE_ID_POINTER_PRESSED) ? 1 : 0;
    ram[RAM_POINTER + 5] = static_cast<unsigned char>(input(0, RETRO_DEVICE_POINTER, 0, RETRO_DEVICE_ID_POINTER_COUNT));
    put<int16_t>(RAM_GUN, input(0, RETRO_DEVICE_LIGHTGUN, 0, RETRO_DEVICE_ID_LIGHTGUN_SCREEN_X));
    put<int16_t>(RAM_GUN + 2, input(0, RETRO_DEVICE_LIGHTGUN, 0, RETRO_DEVICE_ID_LIGHTGUN_SCREEN_Y));
    for (unsigned i = RETRO_DEVICE_ID_LIGHTGUN_TRIGGER; i < 16; ++i)
        if (i != RETRO_DEVICE_ID_LIGHTGUN_SCREEN_X && i != RETRO_DEVICE_ID_LIGHTGUN_SCREEN_Y) gun |= (input(0, RETRO_DEVICE_LIGHTGUN, 0, i) ? 1u : 0u) << i;
    put<uint16_t>(RAM_GUN + 4, static_cast<uint16_t>(gun));
    ram[RAM_KEY + 3] = input(0, RETRO_DEVICE_KEYBOARD, 0, RETROK_a) ? 1 : 0;

    const unsigned pressed = pad & ~last_pad;
    last_pad = pad;
    if (pressed >> RETRO_DEVICE_ID_JOYPAD_A & 1) ++sram[1];
    if (rumble)
    {
        rumble(0, RETRO_RUMBLE_STRONG, pad >> RETRO_DEVICE_ID_JOYPAD_B & 1 ? 0xFFFF : 0);
        rumble(0, RETRO_RUMBLE_WEAK, pad >> RETRO_DEVICE_ID_JOYPAD_A & 1 ? 0x8000 : 0);
    }
    if (pressed >> RETRO_DEVICE_ID_JOYPAD_X & 1)
    {
        retro_message_ext m = {"hello from the core", 2500, 1, RETRO_LOG_WARN, RETRO_MESSAGE_TARGET_OSD, RETRO_MESSAGE_TYPE_NOTIFICATION, -1};
        env(RETRO_ENVIRONMENT_SET_MESSAGE_EXT, &m);
        logger(RETRO_LOG_WARN, "warning number %d\n", 7);
    }
    if ((pad >> RETRO_DEVICE_ID_JOYPAD_START & 1) && (pressed >> RETRO_DEVICE_ID_JOYPAD_SELECT & 1)) env(RETRO_ENVIRONMENT_SHUTDOWN, nullptr);
    if (pressed >> RETRO_DEVICE_ID_JOYPAD_L3 & 1) throw std::runtime_error("the test core throws");

    if (frame % 4 == 3) video(nullptr, width, height, 0);
    else draw();

    int16_t sound[600 * 2];
    for (unsigned i = 0; i < 600; ++i)
    {
        const unsigned k = frame * 600 + i;
        sound[i * 2] = static_cast<int16_t>(static_cast<int>(k * 97 & 0x3FFF) - 0x2000);
        sound[i * 2 + 1] = static_cast<int16_t>(-sound[i * 2]);
    }
    for (unsigned i = 0; i < 100; ++i) audio_one(sound[i * 2], sound[i * 2 + 1]); // both ways of sending sound
    audio_many(sound + 200, 500);

    ++frame;
    put<uint32_t>(RAM_FRAME, frame);
}

CORE_API size_t retro_serialize_size() { return 4 + sizeof(ram) + sizeof(sram); }
CORE_API bool retro_serialize(void* data, size_t size)
{
    if (size < retro_serialize_size()) return false;
    unsigned char* p = static_cast<unsigned char*>(data);
    std::memcpy(p, "GMS1", 4);
    std::memcpy(p + 4, ram, sizeof(ram));
    std::memcpy(p + 4 + sizeof(ram), sram, sizeof(sram));
    return true;
}
CORE_API bool retro_unserialize(const void* data, size_t size)
{
    const unsigned char* p = static_cast<const unsigned char*>(data);
    if (size < retro_serialize_size() || std::memcmp(p, "GMS1", 4) != 0) return false;
    std::memcpy(ram, p + 4, sizeof(ram));
    std::memcpy(sram, p + 4 + sizeof(ram), sizeof(sram));
    frame = get<uint32_t>(RAM_FRAME);
    return true;
}

CORE_API void retro_cheat_reset() { ram[RAM_CHEATS] = 0; }
CORE_API void retro_cheat_set(unsigned, bool enabled, const char* code)
{
    if (enabled && code && std::strcmp(code, "AAAA-BBBB") == 0) ++ram[RAM_CHEATS];
}

CORE_API void* retro_get_memory_data(unsigned id)
{
    switch (id)
    {
        case RETRO_MEMORY_SAVE_RAM: return sram;
        case RETRO_MEMORY_SYSTEM_RAM: return ram;
        default: return nullptr;
    }
}
CORE_API size_t retro_get_memory_size(unsigned id)
{
    switch (id)
    {
        case RETRO_MEMORY_SAVE_RAM: return sizeof(sram);
        case RETRO_MEMORY_SYSTEM_RAM: return sizeof(ram);
        default: return 0;
    }
}
