// GMLibretro demo: the self-test. lr_run_checks() returns an array of { name, pass, detail }; what arrives later (events)
// is checked by lr_run_late_checks(), a few steps after it.
// It runs the test core (cores/testcore): every pixel, sample and byte it makes follows a formula written at the top of
// testcore.cpp, and the numbers here come from those formulas, not from GMLibretro.

// Where the test core writes what it saw (its SystemRam)
#macro LR_RAM_FRAME    0
#macro LR_RAM_PAD0     4
#macro LR_RAM_PAD1     6
#macro LR_RAM_STICKS   8
#macro LR_RAM_TRIGGERS 16
#macro LR_RAM_MOUSE    20
#macro LR_RAM_MOUSEBTN 24
#macro LR_RAM_POINTER  26
#macro LR_RAM_GUN      32
#macro LR_RAM_KEY      40
#macro LR_RAM_DEVICE   52
#macro LR_RAM_RESETS   56
#macro LR_RAM_CHEATS   57
#macro LR_RAM_OPTIONS  58
#macro LR_RAM_WHEEL    59
#macro LR_RAM_SEED     60
#macro LR_RAM_FILE     61
#macro LR_RAM_DISC     62
#macro LR_RAM_TIME     64

/// A value of the test core's memory, of a buffer_* type
function lr_ram(_core, _address, _type)
{
    static _b = buffer_create(8, buffer_fixed, 1);
    if (libretro_memory_read(_core, LibretroMemory.SystemRam, _address, buffer_sizeof(_type), _b, 0) < 0) return undefined;
    return buffer_peek(_b, 0, _type);
}

/// A game for the test core in a new buffer
function lr_test_game(_seed)
{
    var _b = buffer_create(5, buffer_fixed, 1);
    buffer_write(_b, buffer_text, "GMT1");
    buffer_write(_b, buffer_u8, _seed);
    return _b;
}

/// The picture the test core must have made for frame _n, as RGBA bytes
function lr_expected_picture(_format, _n, _seed, _w, _h)
{
    var _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
    for (var _y = 0; _y < _h; _y++)
    for (var _x = 0; _x < _w; _x++)
    {
        var _r, _g, _bl;
        if (_format == LibretroPixelFormat.Xrgb8888)
        {
            _r = (_x * 3 + _n) & 255;
            _g = (_y * 5 + _seed) & 255;
            _bl = (_x ^ _y) & 255;
        }
        else
        {
            _r = (_x + _n) & 31;
            _r = _r << 3 | _r >> 2;
            _bl = (_x ^ _y) & 31;
            _bl = _bl << 3 | _bl >> 2;
            if (_format == LibretroPixelFormat.Rgb565)
            {
                _g = (_y + _seed) & 63;
                _g = _g << 2 | _g >> 4;
            }
            else
            {
                _g = (_y + _seed) & 31;
                _g = _g << 3 | _g >> 2;
            }
        }
        buffer_write(_b, buffer_u8, _r);
        buffer_write(_b, buffer_u8, _g);
        buffer_write(_b, buffer_u8, _bl);
        buffer_write(_b, buffer_u8, 255);
    }
    return _b;
}

/// The left sample number _k of the test core
function lr_expected_sample(_k) { return ((_k * 97) & 0x3FFF) - 0x2000; }

/// How many bytes differ
function lr_differences(_a, _b, _size)
{
    var _n = 0;
    for (var _i = 0; _i < _size; _i++) if (buffer_peek(_a, _i, buffer_u8) != buffer_peek(_b, _i, buffer_u8)) _n++;
    return _n;
}

function lr_run_checks()
{
    var _res = [];
    var _add = method({ res: _res }, function(_name, _pass, _detail = "")
    {
        array_push(res, { name: _name, pass: bool(_pass), detail: string(_detail) });
    });
    var _err = function(_code) { return libretro_error_name(_code) + " '" + libretro_last_error() + "'"; };
    var _t0 = get_timer();
    var _file = libretro_core_file_name("testcore");
    var _big = buffer_create(128 * 96 * 4, buffer_fixed, 1);
    var _e;

    // ---- general and errors -------------------------------------------------------------------------------------
    var _v = libretro_get_version();
    _add("version", is_string(_v) && string_pos("GMLibretro", _v) == 1, _v);
    _add("is_valid(0) is false", !libretro_is_valid(0));
    _e = libretro_core_unload(123456);
    _add("bad handle -> InvalidHandle", _e == LibretroError.InvalidHandle && libretro_last_error_code() == _e && libretro_last_error() != "", _err(_e));
    _e = libretro_video_get_info(123456).error;
    _add("bad handle in a struct -> .error", _e == LibretroError.InvalidHandle, _e);
    _e = libretro_core_load("cores/there_is_none_libretro.dll");
    _add("missing core -> FileNotFound", _e == LibretroError.FileNotFound, _err(_e));
    // a text file with a library's name
    var _txt = buffer_create(64, buffer_fixed, 1);
    buffer_write(_txt, buffer_text, "this is not a library");
    var _fake = "gmlibretro_autotest_fake_libretro" + filename_ext(_file);
    buffer_save(_txt, _fake);
    buffer_delete(_txt);
    _e = libretro_core_load(_fake);
    _add("not a library -> LoadFailed", _e == LibretroError.LoadFailed, _err(_e));
    file_delete(_fake);
    // GMLibretro itself is a library, but no core
    var _own = (os_type == os_windows) ? "GMLibretro.dll" : ((os_type == os_macosx) ? "libgmlibretro.dylib" : "libGMLibretro.so");
    if (file_exists(_own) || os_type == os_android || os_type == os_linux)
    {
        _e = libretro_core_load(_own);
        _add("a library that is no core -> NotACore", _e == LibretroError.NotACore, _err(_e));
    }
    _add("directories exist", directory_exists(libretro_get_directory(LibretroDirectory.System)) && directory_exists(libretro_get_directory(LibretroDirectory.Temp)),
        libretro_get_directory(LibretroDirectory.System));
    _add("folders are in the save area", string_pos(string_replace_all(game_save_id, "\\", "/"), string_replace_all(libretro_get_directory(LibretroDirectory.Save), "\\", "/")) == 1,
        $"{libretro_get_directory(LibretroDirectory.Save)} in {game_save_id}");
    _add("set_save_area refuses a relative path", libretro_set_save_area("saves") == LibretroError.InvalidArgument, libretro_last_error());
    _add("set_directory", libretro_set_directory(LibretroDirectory.Save, "gmlibretro_autotest_saves") == LibretroError.Ok
        && string_pos("gmlibretro_autotest_saves", libretro_get_directory(LibretroDirectory.Save)) > 0, libretro_get_directory(LibretroDirectory.Save));
    _add("set_user", libretro_set_user("es-MX", "player") == LibretroError.Ok, libretro_last_error());

    // ---- probe and load -------------------------------------------------------------------------------------------
    var _p = libretro_core_probe(_file);
    _add("probe", _p.error == LibretroError.Ok && _p.name == "GMLibretro Test Core" && _p.version == "1.0", $"{_p.name} {_p.version} {_p.path}");
    _add("probe: extensions in lower case", _p.error == 0 && array_length(_p.extensions) == 2 && _p.extensions[0] == "gmt" && _p.extensions[1] == "gmf", _p.extensions);
    var _c = libretro_core_load(_file);
    _add("core_load", _c > 0 && libretro_is_valid(_c), _c > 0 ? _c : _err(_c));
    if (_c <= 0) return _res;
    global.lr_test_core = _c;
    var _info = libretro_core_get_info(_c);
    _add("core info", _info.runs_without_content && !_info.needs_file && _info.performance_level == 1, $"no game={_info.runs_without_content} level={_info.performance_level}");
    _e = libretro_run(_c, 1);
    _add("run without a game -> NoContent", _e == LibretroError.NoContent, _err(_e));

    // ---- a game from a buffer, 32-bit picture ---------------------------------------------------------------------
    var _game = lr_test_game(7);
    _e = libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    _add("content from a buffer", _e == LibretroError.Ok && libretro_content_is_loaded(_c), _err(_e));
    libretro_audio_set_mode(_c, LibretroAudioMode.Buffer);
    var _vi = libretro_video_get_info(_c);
    _add("video info before the first frame", _vi.width == 0 && _vi.max_width == 128 && _vi.max_height == 96 && _vi.fps == 60 && abs(_vi.aspect - 4 / 3) < 0.001,
        $"{_vi.width} max {_vi.max_width}x{_vi.max_height} fps {_vi.fps} aspect {_vi.aspect}");
    _e = libretro_run(_c, 1);
    _add("run", _e == 1 && lr_ram(_c, LR_RAM_FRAME, buffer_u32) == 1 && lr_ram(_c, LR_RAM_SEED, buffer_u8) == 7 && lr_ram(_c, LR_RAM_FILE, buffer_u8) == 0,
        $"frame {lr_ram(_c, LR_RAM_FRAME, buffer_u32)} seed {lr_ram(_c, LR_RAM_SEED, buffer_u8)}");
    _vi = libretro_video_get_info(_c);
    _add("picture size and format", _vi.width == 64 && _vi.height == 48 && _vi.pixel_format == LibretroPixelFormat.Xrgb8888 && _vi.frame == 1 && _vi.frames_run == 1,
        $"{_vi.width}x{_vi.height} format {_vi.pixel_format} picture {_vi.frame}");
    var _n = libretro_video_read(_c, _big, 0, LibretroPixelOrder.Rgba);
    var _want = lr_expected_picture(LibretroPixelFormat.Xrgb8888, 0, 7, 64, 48);
    var _diff = lr_differences(_big, _want, 64 * 48 * 4);
    _add("XRGB8888: every pixel (frame 0)", _n == 64 * 48 * 4 && _diff == 0, $"{_n} bytes, {_diff} differ");
    _add("XRGB8888: CRC-32 (frame 0)", libretro_video_hash(_c) == 2738035011, libretro_video_hash(_c));
    _n = libretro_video_read(_c, _big, 8, LibretroPixelOrder.Bgra);
    _diff = 0;
    for (var _i = 0; _i < 64 * 48; _i++)
        if (buffer_peek(_big, 8 + _i * 4, buffer_u8) != buffer_peek(_want, _i * 4 + 2, buffer_u8) || buffer_peek(_big, 8 + _i * 4 + 2, buffer_u8) != buffer_peek(_want, _i * 4, buffer_u8)) _diff++;
    _add("BGRA order, at an offset", _diff == 0, _diff);
    buffer_delete(_want);
    var _tiny = buffer_create(100, buffer_fixed, 1);
    _e = libretro_video_read(_c, _tiny, 0, LibretroPixelOrder.Rgba);
    _add("buffer too small", _e == LibretroError.BufferTooSmall, _err(_e));
    buffer_delete(_tiny);
    libretro_run(_c, 1);
    _add("CRC-32 (frame 1)", libretro_video_hash(_c) == 3666178314, libretro_video_hash(_c));
    libretro_run(_c, 1);
    _add("CRC-32 (frame 2)", libretro_video_hash(_c) == 3055245655, libretro_video_hash(_c));
    libretro_run(_c, 1);
    _add("a repeated frame keeps the picture", libretro_video_hash(_c) == 3055245655 && libretro_video_get_frame(_c) == 3 && libretro_video_get_info(_c).frames_run == 4,
        $"picture {libretro_video_get_frame(_c)} of {libretro_video_get_info(_c).frames_run} frames");
    libretro_run(_c, 6);
    _add("CRC-32 (frame 9)", libretro_video_hash(_c) == 3274189768, libretro_video_hash(_c));
    _add("frame time callback", lr_ram(_c, LR_RAM_TIME, buffer_u32) == 16667, lr_ram(_c, LR_RAM_TIME, buffer_u32));

    // ---- surface ------------------------------------------------------------------------------------------------------
    var _s = libretro_video_update_surface(_c, -1);
    var _ok = surface_exists(_s) && surface_get_width(_s) == 64 && surface_get_height(_s) == 48;
    var _got = _ok ? surface_getpixel(_s, 21, 10) : -1;
    var _exp = make_colour_rgb((21 * 3 + 9) & 255, 10 * 5 + 7, 21 ^ 10);
    _add("surface: size and colours", _ok && _got == _exp, $"{_got} expected {_exp}");
    if (_ok)
    {
        // what is on the surface, read back as pixels: GameMaker's own byte order must match ours
        var _back = buffer_create(64 * 48 * 4, buffer_fixed, 1);
        buffer_get_surface(_back, _s, 0);
        libretro_video_read(_c, _big, 0, LibretroPixelOrder.Rgba);
        _diff = lr_differences(_big, _back, 64 * 48 * 4);
        _add("surface: every pixel", _diff == 0, $"{_diff} bytes differ");
        buffer_delete(_back);
        surface_set_target(_s);
        draw_clear(c_black);
        surface_reset_target();
        _s = libretro_video_update_surface(_c, _s);
        _add("surface: no copy while the picture is the same", surface_getpixel(_s, 21, 10) == 0, surface_getpixel(_s, 21, 10));
        libretro_run(_c, 1);
        _s = libretro_video_update_surface(_c, _s);
        _got = surface_getpixel(_s, 21, 10);
        _exp = make_colour_rgb((21 * 3 + 10) & 255, 10 * 5 + 7, 21 ^ 10);
        _add("surface: copied with the next picture", _got == _exp, $"{_got} expected {_exp}");
        surface_free(_s);
        _s = libretro_video_update_surface(_c, _s);
        _add("surface: made again when lost", surface_exists(_s) && surface_getpixel(_s, 21, 10) == _exp);
        surface_free(_s);
    }

    // ---- audio to a buffer ----------------------------------------------------------------------------------------
    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt"); // the game from the start
    libretro_run(_c, 5);
    var _ai = libretro_audio_get_info(_c);
    _add("audio: 600 samples per frame", _ai.mode == LibretroAudioMode.Buffer && _ai.sample_rate == 36000 && _ai.produced == 3000 && _ai.buffered == 3000 && _ai.dropped == 0,
        $"made {_ai.produced}, waiting {_ai.buffered} ({_ai.buffered_ms} ms)");
    _add("audio: peak", abs(_ai.peak - 0.25) < 0.001, _ai.peak);
    var _snd = buffer_create(4000 * 4, buffer_fixed, 2);
    _n = libretro_audio_read(_c, _snd, 0, 1000, 2, 0);
    _diff = 0;
    for (var _i = 0; _i < 1000; _i++)
        if (buffer_peek(_snd, _i * 4, buffer_s16) != lr_expected_sample(_i) || buffer_peek(_snd, _i * 4 + 2, buffer_s16) != -lr_expected_sample(_i)) _diff++;
    _add("audio: every stereo sample", _n == 1000 && _diff == 0, $"{_n} samples, {_diff} differ");
    _n = libretro_audio_read(_c, _snd, 0, 500, 1, 0);
    _diff = 0;
    for (var _i = 0; _i < 500; _i++) if (buffer_peek(_snd, _i * 2, buffer_s16) != 0) _diff++; // left + right cancel out
    _add("audio: mono is the middle of both", _n == 500 && _diff == 0, $"{_n} samples, {_diff} differ");
    _n = libretro_audio_read(_c, _snd, 0, 4000, 2, 48000);
    _add("audio: converted to 48000", abs(_n - 2000) <= 12, $"1500 samples became {_n}");
    _ai = libretro_audio_get_info(_c);
    _add("audio: all read", _ai.buffered == 0 && _ai.consumed == 3000, $"waiting {_ai.buffered}, read {_ai.consumed}");
    _e = libretro_audio_read(_c, _snd, 0, 100, 3, 0);
    _add("audio: 3 channels -> InvalidArgument", _e == LibretroError.InvalidArgument, _err(_e));
    libretro_run(_c, 100);
    _ai = libretro_audio_get_info(_c);
    _add("audio: a full buffer drops the rest", _ai.dropped > 0 && _ai.dropped + _ai.buffered == 60000, $"waiting {_ai.buffered} dropped {_ai.dropped}");
    buffer_delete(_snd);
    libretro_audio_set_mode(_c, LibretroAudioMode.Off);

    // ---- 16-bit formats, sizes, rotation --------------------------------------------------------------------------
    var _formats = [["rgb565", LibretroPixelFormat.Rgb565, 331354373], ["0rgb1555", LibretroPixelFormat.Xrgb1555, 990856023]];
    for (var _f = 0; _f < 2; _f++)
    {
        var _fm = _formats[_f];
        _e = libretro_option_set_value(_c, "testcore_format", _fm[0]);
        libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
        libretro_run(_c, 2);
        libretro_video_read(_c, _big, 0, LibretroPixelOrder.Rgba);
        _want = lr_expected_picture(_fm[1], 1, 7, 64, 48);
        _diff = lr_differences(_big, _want, 64 * 48 * 4);
        buffer_delete(_want);
        _add(string_upper(_fm[0]) + ": every pixel and CRC-32", _e == 0 && _diff == 0 && libretro_video_get_info(_c).pixel_format == _fm[1] && libretro_video_hash(_c) == _fm[2],
            $"{_diff} differ, crc {libretro_video_hash(_c)}");
    }
    libretro_option_set_value(_c, "testcore_format", "xrgb8888");
    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    libretro_run(_c, 10);
    libretro_option_set_value(_c, "testcore_size", "large");
    libretro_option_set_value(_c, "testcore_rotation", "90");
    libretro_run(_c, 1);
    _vi = libretro_video_get_info(_c);
    _add("the picture changes size while it runs", _vi.width == 96 && _vi.height == 64 && libretro_video_hash(_c) == 1144637424, $"{_vi.width}x{_vi.height} crc {libretro_video_hash(_c)}");
    _add("rotation", _vi.rotation == 90, _vi.rotation);

    // ---- options ---------------------------------------------------------------------------------------------------
    var _o = libretro_option_get(_c, 0);
    _add("options: list", libretro_option_count(_c) == 5 && _o.error == 0 && _o.key == "testcore_format" && _o.name == "Format" && _o.category == "Picture",
        $"{libretro_option_count(_c)}: {_o.key} / {_o.name} / {_o.category}");
    _add("options: values and labels", array_length(_o.values) == 3 && _o.values[1] == "rgb565" && _o.labels[1] == "16 bits" && _o.default_value == "xrgb8888", $"{_o.values} {_o.labels}");
    _add("options: shown when they matter", libretro_option_get(_c, 2).visible, "");
    _add("options: the core was told", lr_ram(_c, LR_RAM_OPTIONS, buffer_u8) >= 1, lr_ram(_c, LR_RAM_OPTIONS, buffer_u8));
    _e = libretro_option_set_value(_c, "testcore_size", "huge");
    _add("options: unknown value -> InvalidArgument", _e == LibretroError.InvalidArgument, _err(_e));
    _e = libretro_option_set_value(_c, "nothing", "1");
    _add("options: unknown key -> NotFound", _e == LibretroError.NotFound && libretro_option_get(_c, 99).error == LibretroError.NotFound, _err(_e));
    libretro_option_reset(_c);
    _add("options: back to the defaults", libretro_option_get_value(_c, "testcore_size") == "small" && !libretro_option_get(_c, 2).visible, libretro_option_get_value(_c, "testcore_size"));

    // ---- input -----------------------------------------------------------------------------------------------------
    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    var _bits = (1 << LibretroJoypad.A) | (1 << LibretroJoypad.Left) | (1 << LibretroJoypad.R3);
    libretro_input_set_joypad(_c, 0, _bits);
    libretro_input_set_joypad(_c, 1, 0xA5C1);
    libretro_input_set_analog(_c, 0, LibretroStick.Left, -1, 0.5);
    libretro_input_set_analog(_c, 0, LibretroStick.Right, 2, 0);
    libretro_input_set_button(_c, 0, LibretroJoypad.L2, 0.25);
    libretro_input_set_button(_c, 0, LibretroJoypad.R2, 1);
    libretro_run(_c, 1);
    _got = lr_ram(_c, LR_RAM_PAD0, buffer_u16);
    _add("input: buttons as a mask", _got == (_bits | (1 << LibretroJoypad.R2)), _got);
    _got = lr_ram(_c, LR_RAM_PAD1, buffer_u16);
    _add("input: buttons one by one, second player", _got == 0xA5C1, _got);
    _add("input: sticks", lr_ram(_c, LR_RAM_STICKS, buffer_s16) == -32767 && abs(lr_ram(_c, LR_RAM_STICKS + 2, buffer_s16) - 16384) <= 1
        && lr_ram(_c, LR_RAM_STICKS + 4, buffer_s16) == 32767 && lr_ram(_c, LR_RAM_STICKS + 6, buffer_s16) == 0,
        $"{lr_ram(_c, LR_RAM_STICKS, buffer_s16)} {lr_ram(_c, LR_RAM_STICKS + 2, buffer_s16)} {lr_ram(_c, LR_RAM_STICKS + 4, buffer_s16)}");
    _add("input: triggers", abs(lr_ram(_c, LR_RAM_TRIGGERS, buffer_s16) - 8192) <= 1 && lr_ram(_c, LR_RAM_TRIGGERS + 2, buffer_s16) == 32767,
        $"{lr_ram(_c, LR_RAM_TRIGGERS, buffer_s16)} {lr_ram(_c, LR_RAM_TRIGGERS + 2, buffer_s16)}");
    _add("rumble", abs(libretro_input_get_rumble(_c, 0, LibretroRumble.Weak) - 0.5) < 0.001 && libretro_input_get_rumble(_c, 0, LibretroRumble.Strong) == 0,
        libretro_input_get_rumble(_c, 0, LibretroRumble.Weak));
    libretro_input_set_mouse(_c, 0, 3.75, -2, LibretroMouseButton.Left | LibretroMouseButton.WheelUp);
    libretro_input_set_mouse(_c, 0, 3.75, -2, LibretroMouseButton.Left);
    libretro_run(_c, 2);
    _add("input: mouse movement adds up until a frame runs", lr_ram(_c, LR_RAM_MOUSE, buffer_s16) == 7 && lr_ram(_c, LR_RAM_MOUSE + 2, buffer_s16) == -4,
        $"{lr_ram(_c, LR_RAM_MOUSE, buffer_s16)} {lr_ram(_c, LR_RAM_MOUSE + 2, buffer_s16)}");
    _add("input: mouse button and one wheel notch", lr_ram(_c, LR_RAM_MOUSEBTN, buffer_u16) == 4 && lr_ram(_c, LR_RAM_WHEEL, buffer_u8) == 1,
        $"{lr_ram(_c, LR_RAM_MOUSEBTN, buffer_u16)} wheel {lr_ram(_c, LR_RAM_WHEEL, buffer_u8)}");
    libretro_input_set_pointer(_c, 0, 1, 0.5, -0.5, true);
    libretro_input_set_lightgun(_c, 0, -0.25, 0.25, LibretroLightgunButton.Trigger | LibretroLightgunButton.Start);
    libretro_run(_c, 1);
    _add("input: touch", abs(lr_ram(_c, LR_RAM_POINTER, buffer_s16) - 16384) <= 1 && abs(lr_ram(_c, LR_RAM_POINTER + 2, buffer_s16) + 16384) <= 1
        && lr_ram(_c, LR_RAM_POINTER + 4, buffer_u8) == 1 && lr_ram(_c, LR_RAM_POINTER + 5, buffer_u8) == 1, lr_ram(_c, LR_RAM_POINTER, buffer_s16));
    _add("input: light gun", abs(lr_ram(_c, LR_RAM_GUN, buffer_s16) + 8192) <= 1 && lr_ram(_c, LR_RAM_GUN + 4, buffer_u16) == ((1 << 2) | (1 << 6)),
        $"{lr_ram(_c, LR_RAM_GUN, buffer_s16)} buttons {lr_ram(_c, LR_RAM_GUN + 4, buffer_u16)}");
    libretro_input_set_key(_c, libretro_key_from_vk(ord("A")), true, ord("A"), LibretroKeyMod.Shift);
    libretro_run(_c, 1);
    _add("input: keyboard", lr_ram(_c, LR_RAM_KEY, buffer_u16) == 97 && lr_ram(_c, LR_RAM_KEY + 2, buffer_u8) == 1 && lr_ram(_c, LR_RAM_KEY + 3, buffer_u8) == 1
        && lr_ram(_c, LR_RAM_KEY + 4, buffer_u32) == 65 && lr_ram(_c, LR_RAM_KEY + 8, buffer_u16) == LibretroKeyMod.Shift, lr_ram(_c, LR_RAM_KEY, buffer_u16));
    libretro_input_clear(_c);
    libretro_run(_c, 1);
    _add("input: clear", lr_ram(_c, LR_RAM_PAD0, buffer_u16) == 0 && lr_ram(_c, LR_RAM_KEY + 3, buffer_u8) == 0 && lr_ram(_c, LR_RAM_GUN + 4, buffer_u16) == (1 << 15) // only "aims outside"
        && lr_ram(_c, LR_RAM_STICKS, buffer_s16) == 0, "");
    _e = libretro_input_set_joypad(_c, 8, 0);
    _add("input: port 8 -> InvalidArgument", _e == LibretroError.InvalidArgument, _err(_e));
    var _types = libretro_input_get_devices(_c, 0);
    _add("input: controllers of the core", array_length(_types) == 2 && _types[1].name == "Test Paddle" && libretro_input_set_device(_c, 0, _types[1].device) == 0
        && lr_ram(_c, LR_RAM_DEVICE, buffer_u16) == _types[1].device, array_length(_types) == 2 ? $"{_types[1].name} = {_types[1].device}" : _types);
    var _desc = libretro_input_get_descriptions(_c);
    _add("input: descriptions", array_length(_desc) == 2 && _desc[0].button == LibretroJoypad.A && _desc[0].text == "Count" && _desc[1].device == LibretroDevice.Analog, array_length(_desc));

    // ---- memory and save RAM ---------------------------------------------------------------------------------------
    _add("memory sizes", libretro_memory_size(_c, LibretroMemory.SaveRam) == 64 && libretro_memory_size(_c, LibretroMemory.SystemRam) == 256 && libretro_memory_size(_c, LibretroMemory.Rtc) == 0,
        $"{libretro_memory_size(_c, LibretroMemory.SaveRam)} {libretro_memory_size(_c, LibretroMemory.SystemRam)}");
    _add("memory peek: A was pressed once", libretro_memory_peek(_c, LibretroMemory.SaveRam, 0) == 0xAB && libretro_memory_peek(_c, LibretroMemory.SaveRam, 1) == 1,
        libretro_memory_peek(_c, LibretroMemory.SaveRam, 1));
    _e = libretro_memory_peek(_c, LibretroMemory.SaveRam, 64);
    _add("memory: past the end -> InvalidArgument", _e == LibretroError.InvalidArgument, _err(_e));
    libretro_memory_poke(_c, LibretroMemory.SaveRam, 5, 99);
    var _sav = "gmlibretro_autotest_game.sav";
    _n = libretro_save_ram_save(_c, _sav);
    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    var _before = libretro_memory_peek(_c, LibretroMemory.SaveRam, 5);
    var _m = libretro_save_ram_load(_c, _sav);
    _add("save RAM to a file and back", _n == 64 && _m == 64 && _before == 0 && libretro_memory_peek(_c, LibretroMemory.SaveRam, 5) == 99 && libretro_memory_peek(_c, LibretroMemory.SaveRam, 1) == 1,
        $"wrote {_n}, read {_m}, byte {_before} -> {libretro_memory_peek(_c, LibretroMemory.SaveRam, 5)}");

    // ---- save states -------------------------------------------------------------------------------------------------
    libretro_run(_c, 10);
    var _hash = libretro_video_hash(_c);
    _add("state size", libretro_state_size(_c) == 324, libretro_state_size(_c));
    var _state = libretro_state_save_new(_c);
    _add("state saved", _state >= 0 && buffer_get_size(_state) == 324 && buffer_peek(_state, 0, buffer_u8) == ord("G"), _state);
    libretro_run(_c, 50);
    var _later = libretro_video_hash(_c);
    _e = libretro_state_load(_c, _state, 0, 324);
    _got = lr_ram(_c, LR_RAM_FRAME, buffer_u32);
    libretro_run(_c, 50);
    _add("state loaded: the same future again", _e == 0 && _got == 10 && _later != _hash && libretro_video_hash(_c) == _later, $"back at frame {_got}, crc {libretro_video_hash(_c)} = {_later}");
    buffer_poke(_state, 0, buffer_u8, 0);
    _e = libretro_state_load(_c, _state, 0, 324);
    _add("broken state -> StateFailed", _e == LibretroError.StateFailed, _err(_e));
    buffer_delete(_state);
    _n = libretro_state_save_file(_c, "gmlibretro_autotest_game.state");
    libretro_run(_c, 4);
    _e = libretro_state_load_file(_c, "gmlibretro_autotest_game.state");
    _add("state to a file and back", _n == 324 && _e == 0 && lr_ram(_c, LR_RAM_FRAME, buffer_u32) == 60, $"{_n} bytes, frame {lr_ram(_c, LR_RAM_FRAME, buffer_u32)}");

    // ---- reset, cheats, discs, time ------------------------------------------------------------------------------------
    _e = libretro_core_reset(_c);
    _add("reset", _e == 0 && lr_ram(_c, LR_RAM_RESETS, buffer_u8) == 1 && lr_ram(_c, LR_RAM_FRAME, buffer_u32) == 0, lr_ram(_c, LR_RAM_RESETS, buffer_u8));
    libretro_cheat_set(_c, 0, true, "AAAA-BBBB");
    _got = lr_ram(_c, LR_RAM_CHEATS, buffer_u8);
    libretro_cheat_reset(_c);
    _add("cheats", _got == 1 && lr_ram(_c, LR_RAM_CHEATS, buffer_u8) == 0, _got);
    _add("discs", libretro_disc_count(_c) == 2 && libretro_disc_set_index(_c, 1) == 0 && libretro_disc_get_index(_c) == 1 && lr_ram(_c, LR_RAM_DISC, buffer_u8) == 1
        && libretro_disc_get_label(_c, 0) == "Disc 1", libretro_disc_get_label(_c, 0));
    buffer_save(_game, "gmlibretro_autotest_two.gmt");
    _add("a disc from a file", libretro_disc_add(_c, "gmlibretro_autotest_two.gmt") == 2 && libretro_disc_count(_c) == 3, libretro_disc_count(_c));
    _e = libretro_disc_set_index(_c, 9);
    _add("no such disc -> NotFound", _e == LibretroError.NotFound, _err(_e));

    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    var _total = 0;
    for (var _i = 0; _i < 144; _i++) _total += libretro_update(_c, 1 / 144);
    _add("update: 60 frames in a second at 144 steps", abs(_total - 60) <= 1, _total);
    _add("update: a hitch is not caught up", libretro_update(_c, 0.9) == 6);
    libretro_set_speed(_c, 2);
    _total = 0;
    for (var _i = 0; _i < 60; _i++) _total += libretro_update(_c, 1 / 60);
    _add("speed 2", abs(_total - 120) <= 1 && libretro_get_speed(_c) == 2, _total);
    libretro_set_speed(_c, 0);
    _add("speed 0 is a pause", libretro_update(_c, 0.1) == 0);
    libretro_set_speed(_c, 1);

    // ---- games from files ----------------------------------------------------------------------------------------------
    _e = libretro_content_load_any(_c, "games/test.gmt");
    libretro_run(_c, 1);
    _add("an included file", _e == 0 && lr_ram(_c, LR_RAM_SEED, buffer_u8) == 42, $"{_err(_e)} seed {lr_ram(_c, LR_RAM_SEED, buffer_u8)}");
    _e = libretro_content_load(_c, "gmlibretro_autotest_two.gmt");
    libretro_run(_c, 1);
    _add("a file in the save area", _e == 0 && lr_ram(_c, LR_RAM_SEED, buffer_u8) == 7, _err(_e));
    _e = libretro_content_load_buffer(_c, _game, 0, 5, "file only.gmf");
    libretro_run(_c, 1);
    _add("a core that only reads files gets one from the buffer", _e == 0 && lr_ram(_c, LR_RAM_FILE, buffer_u8) == 1 && lr_ram(_c, LR_RAM_SEED, buffer_u8) == 7,
        $"{_err(_e)} from file {lr_ram(_c, LR_RAM_FILE, buffer_u8)}");
    _e = libretro_content_load_none(_c);
    libretro_run(_c, 1);
    _add("started without a game", _e == 0 && libretro_video_hash(_c) == 1587825452, $"{_err(_e)} crc {libretro_video_hash(_c)}");
    _e = libretro_content_load(_c, "there is no such game.gmt");
    _add("missing game -> FileNotFound", _e == LibretroError.FileNotFound, _err(_e));
    var _bad = buffer_create(8, buffer_fixed, 1);
    buffer_write(_bad, buffer_text, "NOTAGAME");
    _e = libretro_content_load_buffer(_c, _bad, 0, 8, "bad.gmt");
    _add("refused game -> ContentRefused, with the core's reason", _e == LibretroError.ContentRefused && string_pos("not a GMT1 game", libretro_last_error()) > 0 && !libretro_content_is_loaded(_c), _err(_e));
    buffer_delete(_bad);
    libretro_option_set_value(_c, "testcore_gpu", "yes");
    _e = libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    _add("a core that needs a GPU -> ContentRefused", _e == LibretroError.ContentRefused && string_pos("hardware rendering", libretro_last_error()) > 0, _err(_e));
    libretro_option_reset(_c);

    // ---- the same core twice, and many -----------------------------------------------------------------------------------
    var _two = libretro_core_load(_file);
    var _g3 = lr_test_game(3);
    libretro_content_load_buffer(_c, _game, 0, 5, "seven.gmt");
    _e = (_two > 0) ? libretro_content_load_buffer(_two, _g3, 0, 5, "three.gmt") : _two;
    libretro_run(_c, 10);
    if (_two > 0) libretro_run(_two, 3);
    if (os_type == os_ios) _add("the same core twice is refused: iOS loads a library once", _two == LibretroError.LoadFailed, string(_two));
    else _add("the same core twice, each with its own memory", _two > 0 && _e == 0 && lr_ram(_c, LR_RAM_FRAME, buffer_u32) == 10 && lr_ram(_two, LR_RAM_FRAME, buffer_u32) == 3
        && lr_ram(_c, LR_RAM_SEED, buffer_u8) == 7 && lr_ram(_two, LR_RAM_SEED, buffer_u8) == 3, $"{_two} {_err(_e)} frames {lr_ram(_c, LR_RAM_FRAME, buffer_u32)} and {_two > 0 ? lr_ram(_two, LR_RAM_FRAME, buffer_u32) : -1}");
    var _many = [], _full = 0;
    for (var _i = 0; _i < 15; _i++)
    {
        var _h = libretro_core_load(_file);
        if (_h > 0) array_push(_many, _h);
        else { _full = _h; break; }
    }
    if (os_type != os_ios) _add("16 cores at once, then TooManyCores", array_length(_many) == 14 && _full == LibretroError.TooManyCores, $"{array_length(_many) + 2} loaded, then {libretro_error_name(_full)}");
    for (var _i = 0; _i < array_length(_many); _i++) libretro_core_unload(_many[_i]);
    buffer_delete(_g3);

    // ---- a core that throws ------------------------------------------------------------------------------------------------
    if (_two > 0)
    {
        libretro_input_set_button(_two, 0, LibretroJoypad.L3, 1);
        _e = libretro_run(_two, 1);
        _add("a core that throws -> CoreException", _e == LibretroError.CoreException && string_pos("the test core throws", libretro_last_error()) > 0, _err(_e));
        _e = libretro_run(_two, 1);
        _add("and stays so until it is unloaded", _e == LibretroError.CoreException && libretro_core_unload(_two) == 0 && !libretro_is_valid(_two), libretro_error_name(_e));
    }

    // ---- events: what the core says arrives on the next steps (lr_run_late_checks) ------------------------------------------
    libretro_run(_c, 1);
    libretro_input_set_joypad(_c, 0, 1 << LibretroJoypad.X);
    libretro_run(_c, 1);
    libretro_input_set_joypad(_c, 0, (1 << LibretroJoypad.Start) | (1 << LibretroJoypad.Select));
    libretro_run(_c, 1);
    libretro_input_clear(_c);

    // ---- the Game Boy core: the same picture on every platform --------------------------------------------------------------
    var _gb = libretro_core_load(libretro_core_file_name("sameboy"));
    _e = (_gb > 0) ? libretro_content_load_any(_gb, "games/libbet.gb") : _gb;
    _add("SameBoy loads a Game Boy game", _gb > 0 && _e == 0, _err(_e));
    if (_gb > 0 && _e == 0)
    {
        libretro_audio_set_mode(_gb, LibretroAudioMode.Buffer);
        var _t = get_timer();
        libretro_run(_gb, 300);
        _t = (get_timer() - _t) / 1000 / 300;
        var _gi = libretro_video_get_info(_gb);
        _add("SameBoy runs", _gi.width == 160 && _gi.height == 144 && _gi.frames_run == 300, $"{_gi.width}x{_gi.height} {_gi.fps} fps, {_t} ms per frame, crc {libretro_video_hash(_gb)}");
        var _gs = libretro_state_save_new(_gb);
        _hash = libretro_video_hash(_gb);
        repeat (2)
        {
            // the same presses after the same state: Start, then a walk to the right
            _e = libretro_state_load(_gb, _gs, 0, buffer_get_size(_gs));
            for (var _i = 0; _i < 40; _i++)
            {
                libretro_input_set_joypad(_gb, 0, (_i & 1) ? 0 : ((_i < 20) ? (1 << LibretroJoypad.Start) : (1 << LibretroJoypad.Right)));
                libretro_run(_gb, 10);
            }
            _later = _got;
            _got = libretro_video_hash(_gb);
        }
        _add("SameBoy: a state gives the same future again", _e == 0 && _got == _later && _got != _hash, $"{buffer_get_size(_gs)} bytes, crc {_hash} -> {_later} and {_got}");
        buffer_delete(_gs);
    }
    if (_gb > 0) libretro_core_unload(_gb);

    // ---- helpers ---------------------------------------------------------------------------------------------------------------
    _add("key numbers", libretro_key_from_vk(vk_up) == 273 && libretro_key_from_vk(vk_f5) == 286 && libretro_key_from_vk(vk_enter) == 13 && libretro_key_from_vk(ord("Z")) == 122);
    buffer_delete(_game);
    buffer_delete(_big);
    _add("time", true, $"{(get_timer() - _t0) / 1000} ms");
    return _res;
}

/// A few steps later: the events. Unloads the test core
function lr_run_late_checks()
{
    var _res = [];
    var _c = global.lr_test_core;
    var _find = function(_type, _text, _core)
    {
        for (var _i = 0; _i < array_length(global.lr_events); _i++)
        {
            var _ev = global.lr_events[_i];
            if (_ev.type == _type && _ev.core == _core && (_text == "" || _ev.text == _text)) return _ev;
        }
        return undefined;
    };
    var _add = function(_res, _name, _ev, _pass = true)
    {
        array_push(_res, { name: "event: " + _name, pass: is_struct(_ev) && _pass, detail: is_struct(_ev) ? $"level {_ev.level} value {_ev.value} '{_ev.text}'" : "did not arrive" });
    };
    var _ev = _find(LibretroEventType.Log, "warning number 7", _c);
    _add(_res, "log line", _ev, is_struct(_ev) && _ev.level == LibretroLogLevel.Warning);
    _ev = _find(LibretroEventType.Message, "hello from the core", _c);
    _add(_res, "message", _ev, is_struct(_ev) && _ev.value == 2500);
    _ev = _find(LibretroEventType.Message, "the test core was reset", _c);
    _add(_res, "message counted in frames", _ev, is_struct(_ev) && _ev.value == 2000);
    _add(_res, "shutdown", _find(LibretroEventType.Shutdown, "", _c));
    _add(_res, "video changed", _find(LibretroEventType.VideoChanged, "", _c));
    _add(_res, "options changed", _find(LibretroEventType.OptionsChanged, "", _c));
    _ev = _find(LibretroEventType.HardwareRefused, "", _c);
    _add(_res, "GPU refused", _ev, is_struct(_ev) && _ev.text == "OpenGL");
    _ev = _find(LibretroEventType.Log, "test core ready, number 42", _c);
    array_push(_res, { name: "event: lines below the log level stay away", pass: _ev == undefined, detail: "" });
    if (libretro_is_valid(_c)) libretro_core_unload(_c);
    return _res;
}
