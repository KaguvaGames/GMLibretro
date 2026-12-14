// GMLibretro_Tools: GML helpers on top of the libretro_* functions. Plain GML, yours to change.

// Runs once when the game starts: Android's runner doesn't tell extensions where the save area is
libretro_set_save_area(game_save_id);

// ---------------------------------------------------------------------------------------------------------------------
// Names and files
// ---------------------------------------------------------------------------------------------------------------------

/// @desc The name of a LibretroError, for logs
/// @param {Real} code
/// @returns {String}
function libretro_error_name(_code)
{
    static _names = ["Ok", "InvalidHandle", "InvalidArgument", "FileNotFound", "LoadFailed", "NotACore", "TooManyCores",
        "NoContent", "ContentRefused", "NeedsContent", "BufferTooSmall", "NotSupported", "NotFound", "StateFailed",
        "FileFailed", "CoreException"];
    var _i = -_code;
    return (_i >= 0 && _i < array_length(_names)) ? _names[_i] : string(_code);
}

/// @desc What to give to libretro_core_load for a core on this platform: "sameboy" -> "cores/sameboy_libretro.dll"
/// (Windows), .dylib (macOS), .so (Linux), "libsameboy_libretro_android.so" (Android: packed with the app's
/// libraries), "sameboy_libretro" (iOS: an embedded framework)
/// @param {String} name    lower-case, without "_libretro"
/// @param {String} folder  where the desktop files are in the included files
/// @returns {String}
function libretro_core_file_name(_name, _folder = "cores/")
{
    switch (os_type)
    {
        case os_windows: return _folder + _name + "_libretro.dll";
        case os_macosx: return _folder + _name + "_libretro.dylib";
        case os_android: return "lib" + _name + "_libretro_android.so";
        case os_ios: return _name + "_libretro";
        default: return _folder + _name + "_libretro.so";
    }
}

/// @desc Starts a game from an included file, the save area or a full path, on every platform (Android's included files
/// are inside the APK, where a core can't open them: they go through a buffer)
/// @param {Real} core
/// @param {String} path
/// @returns {Real} LibretroError
function libretro_content_load_any(_core, _path)
{
    if (os_type != os_android) return libretro_content_load(_core, _path);
    var _b = file_exists(_path) ? buffer_load(_path) : -1;
    if (_b < 0) return libretro_content_load(_core, _path); // says what is wrong
    var _r = libretro_content_load_buffer(_core, _b, 0, buffer_get_size(_b), filename_name(_path));
    buffer_delete(_b);
    return _r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Video
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Keeps a surface equal to the core's picture: call it every step (or in a Draw event) and keep what it returns:
///     screen = libretro_video_update_surface(core, screen);      // screen starts as -1
/// It makes the surface (also after it was lost, or when the size changes) and only copies when the picture is new.
/// You free the surface yourself, with surface_free.
/// @param {Real} core
/// @param {Id.Surface} surface
/// @returns {Id.Surface} -1 while there is no picture
function libretro_video_update_surface(_core, _surface)
{
    static _seen = {};      // core -> the last picture copied and where to
    static _pixels = -1;    // one buffer for every core

    var _w = libretro_video_get_width(_core), _h = libretro_video_get_height(_core);
    if (_w <= 0 || _h <= 0) return _surface;

    var _exists = surface_exists(_surface);
    if (_exists && (surface_get_width(_surface) != _w || surface_get_height(_surface) != _h))
    {
        surface_free(_surface);
        _exists = false;
    }
    if (!_exists) _surface = surface_create(_w, _h);

    var _key = string(_core);
    var _last = _seen[$ _key];
    if (_last == undefined)
    {
        // forget the cores that are gone
        var _names = variable_struct_get_names(_seen);
        for (var _i = 0; _i < array_length(_names); _i++)
            if (!libretro_is_valid(real(_names[_i]))) variable_struct_remove(_seen, _names[_i]);
        _last = { picture: -1, target: -1 };
        _seen[$ _key] = _last;
    }
    var _picture = libretro_video_get_frame(_core);
    if (_exists && _last.picture == _picture && _last.target == _surface) return _surface;

    var _size = _w * _h * 4;
    if (_pixels < 0) _pixels = buffer_create(_size, buffer_fixed, 1);
    else if (buffer_get_size(_pixels) < _size) buffer_resize(_pixels, _size);
    var _n = libretro_video_read(_core, _pixels, 0, LibretroPixelOrder.Rgba);
    if (_n == _size)
    {
        buffer_set_used_size(_pixels, _size); // GameMaker does not see what an extension writes
        buffer_set_surface(_pixels, _surface, 0);
        _last.picture = _picture;
        _last.target = _surface;
    }
    return _surface;
}

/// @desc Draws the core's surface as large as fits into a rectangle, centred, in its right shape and turned as the game
/// asks (vertical arcade games)
/// @param {Real} core
/// @param {Id.Surface} surface
/// @param {Real} x
/// @param {Real} y
/// @param {Real} width
/// @param {Real} height
/// @param {Bool} whole_pixels  true: only whole multiples of the picture's height (sharper, smaller)
/// @returns {Struct} { x, y, width, height } of the picture on screen, or undefined when there was nothing to draw
function libretro_video_draw(_core, _surface, _x, _y, _width, _height, _whole_pixels = false)
{
    if (!surface_exists(_surface)) return undefined;
    var _info = libretro_video_get_info(_core);
    if (_info.aspect <= 0) return undefined;
    var _sideways = (_info.rotation == 90 || _info.rotation == 270);
    // size on screen before turning it
    var _room_w = _sideways ? _height : _width, _room_h = _sideways ? _width : _height;
    var _sh = min(_room_h, _room_w / _info.aspect);
    var _lines = surface_get_height(_surface);
    if (_whole_pixels && _sh >= _lines) _sh = floor(_sh / _lines) * _lines;
    var _sw = _sh * _info.aspect;
    var _c = dcos(_info.rotation), _s = dsin(_info.rotation);
    var _cx = _x + _width / 2, _cy = _y + _height / 2;
    draw_surface_ext(_surface, _cx - _sw / 2 * _c - _sh / 2 * _s, _cy + _sw / 2 * _s - _sh / 2 * _c,
        _sw / surface_get_width(_surface), _sh / _lines, _info.rotation, c_white, 1);
    var _w = _sideways ? _sh : _sw, _h = _sideways ? _sw : _sh;
    return { x: _cx - _w / 2, y: _cy - _h / 2, width: _w, height: _h };
}

// ---------------------------------------------------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------------------------------------------------

/// @desc The buttons held on a gamepad, as bits for libretro_input_set_joypad (by position: the lower face button is B)
/// @param {Real} pad          gamepad slot
/// @param {Bool} stick_moves  the left stick also presses the directions
/// @returns {Real}
function libretro_joypad_from_gamepad(_pad, _stick_moves = true)
{
    static _buttons = [gp_face1, gp_face3, gp_select, gp_start, gp_padu, gp_padd, gp_padl, gp_padr, gp_face2, gp_face4,
        gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb, gp_stickl, gp_stickr]; // in LibretroJoypad's order
    if (_pad < 0 || !gamepad_is_connected(_pad)) return 0;
    var _bits = 0;
    for (var _i = 0; _i < 16; _i++) if (gamepad_button_check(_pad, _buttons[_i])) _bits |= 1 << _i;
    if (_stick_moves)
    {
        var _x = gamepad_axis_value(_pad, gp_axislh), _y = gamepad_axis_value(_pad, gp_axislv);
        if (_x < -0.5) _bits |= 1 << LibretroJoypad.Left;
        if (_x > 0.5) _bits |= 1 << LibretroJoypad.Right;
        if (_y < -0.5) _bits |= 1 << LibretroJoypad.Up;
        if (_y > 0.5) _bits |= 1 << LibretroJoypad.Down;
    }
    return _bits;
}

/// @desc The buttons held on the keyboard, as bits for libretro_input_set_joypad
/// @param {Array} keys  16 keys in LibretroJoypad's order (-1 = none). Default: arrows, Z = B, X = A, A = Y, S = X,
/// Q = L, W = R, Enter = Start, Shift = Select
/// @returns {Real}
function libretro_joypad_from_keyboard(_keys = undefined)
{
    static _default = [ord("Z"), ord("A"), vk_shift, vk_enter, vk_up, vk_down, vk_left, vk_right, ord("X"), ord("S"),
        ord("Q"), ord("W"), -1, -1, -1, -1];
    _keys ??= _default;
    var _bits = 0;
    for (var _i = 0; _i < min(16, array_length(_keys)); _i++) if (_keys[_i] >= 0 && keyboard_check(_keys[_i])) _bits |= 1 << _i;
    return _bits;
}

/// @desc Sends a player's controls: call it every step before libretro_update. Combine sources with |:
///     libretro_input_send(core, 0, libretro_joypad_from_keyboard() | libretro_joypad_from_gamepad(0), 0);
/// @param {Real} core
/// @param {Real} port
/// @param {Real} buttons  bits
/// @param {Real} pad      gamepad slot for the sticks, how far the triggers are pressed and the rumble (-1 = none)
function libretro_input_send(_core, _port, _buttons, _pad = -1)
{
    libretro_input_set_joypad(_core, _port, _buttons);
    if (_pad < 0 || !gamepad_is_connected(_pad)) return;
    libretro_input_set_analog(_core, _port, LibretroStick.Left, gamepad_axis_value(_pad, gp_axislh), gamepad_axis_value(_pad, gp_axislv));
    libretro_input_set_analog(_core, _port, LibretroStick.Right, gamepad_axis_value(_pad, gp_axisrh), gamepad_axis_value(_pad, gp_axisrv));
    var _l = gamepad_button_value(_pad, gp_shoulderlb), _r = gamepad_button_value(_pad, gp_shoulderrb);
    if (_l > 0) libretro_input_set_button(_core, _port, LibretroJoypad.L2, _l);
    if (_r > 0) libretro_input_set_button(_core, _port, LibretroJoypad.R2, _r);
    gamepad_set_vibration(_pad, libretro_input_get_rumble(_core, _port, LibretroRumble.Strong), libretro_input_get_rumble(_core, _port, LibretroRumble.Weak));
}

/// @desc libretro's number (RETROK) of a GameMaker key (vk_* or ord("A")), 0 when there is none
/// @param {Real} vk
/// @returns {Real}
function libretro_key_from_vk(_vk)
{
    if (_vk >= ord("A") && _vk <= ord("Z")) return _vk + 32;        // libretro counts in lower case
    if (_vk >= ord("0") && _vk <= ord("9")) return _vk;
    if (_vk >= 96 && _vk <= 105) return 256 + _vk - 96;             // number pad
    if (_vk >= 112 && _vk <= 123) return 282 + _vk - 112;           // F1-F12
    switch (_vk)
    {
        case 8: case 9: case 12: case 13: case 19: case 27: case 32: return _vk;
        case 16: case 160: return 304;
        case 161: return 303;
        case 17: case 162: return 306;
        case 163: return 305;
        case 18: case 164: return 308;
        case 165: return 307;
        case 33: return 280;    // page up
        case 34: return 281;
        case 35: return 279;    // end
        case 36: return 278;
        case 37: return 276;    // left
        case 38: return 273;
        case 39: return 275;
        case 40: return 274;
        case 45: return 277;    // insert
        case 46: return 127;
        case 106: return 268;   // number pad * + - . /
        case 107: return 270;
        case 109: return 269;
        case 110: return 266;
        case 111: return 267;
        case 186: return 59;    // ; = , - . / ` [ \ ] '
        case 187: return 61;
        case 188: return 44;
        case 189: return 45;
        case 190: return 46;
        case 191: return 47;
        case 192: return 96;
        case 219: return 91;
        case 220: return 92;
        case 221: return 93;
        case 222: return 39;
    }
    return 0;
}

/// @desc Sends the whole keyboard to a core of a computer (call it every step before libretro_update)
/// @param {Real} core
function libretro_input_send_keyboard(_core)
{
    var _mods = LibretroKeyMod.None;
    if (keyboard_check(vk_shift)) _mods |= LibretroKeyMod.Shift;
    if (keyboard_check(vk_control)) _mods |= LibretroKeyMod.Ctrl;
    if (keyboard_check(vk_alt)) _mods |= LibretroKeyMod.Alt;
    for (var _vk = 8; _vk <= 222; _vk++)
    {
        var _down = keyboard_check_pressed(_vk);
        if (!_down && !keyboard_check_released(_vk)) continue;
        var _key = libretro_key_from_vk(_vk);
        if (_key == 0) continue;
        var _char = 0;
        if (_down && _key < 127 && keyboard_lastchar != "") _char = ord(keyboard_lastchar);
        libretro_input_set_key(_core, _key, _down, _char, _mods);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Saves
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Writes the cartridge's battery save to a file in the save area: before unloading, and now and then while the
/// player plays. Returns its bytes (0 = this game has none) or a LibretroError
/// @param {Real} core
/// @param {String} file
/// @returns {Real}
function libretro_save_ram_save(_core, _file)
{
    var _size = libretro_memory_size(_core, LibretroMemory.SaveRam);
    if (_size <= 0) return _size;
    var _b = buffer_create(_size, buffer_fixed, 1);
    var _n = libretro_memory_read(_core, LibretroMemory.SaveRam, 0, _size, _b, 0);
    if (_n > 0)
    {
        buffer_set_used_size(_b, _size);
        buffer_save_ext(_b, _file, 0, _size);
    }
    buffer_delete(_b);
    return _n;
}

/// @desc Gives a game its battery save back: after libretro_content_load, before the first frame. Returns the bytes
/// (0 = there is no file, or the game has no battery) or a LibretroError
/// @param {Real} core
/// @param {String} file
/// @returns {Real}
function libretro_save_ram_load(_core, _file)
{
    var _size = libretro_memory_size(_core, LibretroMemory.SaveRam);
    if (_size <= 0) return _size;
    if (!file_exists(_file)) return 0;
    var _b = buffer_load(_file);
    if (_b < 0) return 0;
    var _n = libretro_memory_write(_core, LibretroMemory.SaveRam, 0, min(_size, buffer_get_size(_b)), _b, 0);
    buffer_delete(_b);
    return _n;
}

/// @desc The whole state of the machine as a new buffer (delete it yourself), or a LibretroError
/// @param {Real} core
/// @returns {Id.Buffer}
function libretro_state_save_new(_core)
{
    var _size = libretro_state_size(_core);
    if (_size <= 0) return (_size < 0) ? _size : LibretroError.NotSupported;
    var _b = buffer_create(_size, buffer_fixed, 1);
    var _n = libretro_state_save(_core, _b, 0);
    if (_n < 0)
    {
        buffer_delete(_b);
        return _n;
    }
    buffer_set_used_size(_b, _n);
    return _b;
}

/// @desc Saves the state of the machine to a file. Returns its bytes or a LibretroError
/// @param {Real} core
/// @param {String} file
/// @returns {Real}
function libretro_state_save_file(_core, _file)
{
    var _b = libretro_state_save_new(_core);
    if (_b < 0) return _b;
    var _size = buffer_get_size(_b);
    buffer_save_ext(_b, _file, 0, _size);
    buffer_delete(_b);
    return _size;
}

/// @param {Real} core
/// @param {String} file
/// @returns {Real} LibretroError
function libretro_state_load_file(_core, _file)
{
    if (!file_exists(_file)) return LibretroError.FileNotFound;
    var _b = buffer_load(_file);
    if (_b < 0) return LibretroError.FileNotFound;
    var _r = libretro_state_load(_core, _b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Audio
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Volume and pan of a machine that stands in a 2D world (Speaker mode): full volume up to near, silent from far
/// @param {Real} core
/// @param {Real} x           the machine
/// @param {Real} y
/// @param {Real} listener_x
/// @param {Real} listener_y
/// @param {Real} near
/// @param {Real} far
/// @param {Real} volume
/// @param {Real} facing      direction the listener looks in (90 = up the room: right on screen is the right ear)
function libretro_audio_set_position(_core, _x, _y, _listener_x, _listener_y, _near, _far, _volume = 1, _facing = 90)
{
    var _d = point_distance(_listener_x, _listener_y, _x, _y);
    var _gain = 1 - clamp((_d - _near) / max(0.0001, _far - _near), 0, 1);
    var _side = (_d <= 0) ? 0 : -dsin(point_direction(_listener_x, _listener_y, _x, _y) - _facing);
    _side *= min(1, _d / max(0.0001, _near)); // beside the machine both ears hear it
    libretro_audio_set_volume(_core, _volume * _gain * _gain, _side * 0.8);
}

/// @desc Plays a core through GameMaker's own audio (emitters, buses, effects) instead of GMLibretro's:
///     machine_audio = new LibretroAudioQueue(core, emitter);   // the core goes to Buffer mode
///     machine_audio.update();                                  // every step, after libretro_update
///     machine_audio.async_event();                             // in the Async - Audio Playback event
///     machine_audio.free();
/// It answers later than Speaker mode (GameMaker mixes in larger steps)
/// @param {Real} core
/// @param {Id.AudioEmitter} emitter  undefined = not in the world
/// @param {Bool} stereo              GameMaker only places mono sounds in the world
/// @param {Real} latency_ms          sound kept ready
function LibretroAudioQueue(_core, _emitter = undefined, _stereo = false, _latency_ms = 80) constructor
{
    core = _core;
    channels = _stereo ? 2 : 1;
    rate = 48000;
    queue = audio_create_play_queue(buffer_s16, rate, _stereo ? audio_stereo : audio_mono);
    chunk = rate div 60;                                         // samples in each buffer
    waiting = 0;                                                 // buffers GameMaker has not given back
    played = 0;                                                  // and those it has
    most = max(3, ceil(_latency_ms / 1000 * rate / chunk));
    voice = -1;
    emitter = _emitter;
    mine = {};                                                   // buffers in the queue
    libretro_audio_set_mode(core, LibretroAudioMode.Buffer);

    /// Takes what the core has made. Keeps at most three times the latency
    static update = function()
    {
        if (queue < 0) return;
        for (var _i = 0; _i < 32; _i++)
        {
            var _info = libretro_audio_get_info(core);
            if (_info.error != LibretroError.Ok || _info.sample_rate <= 0) return;
            if (_info.buffered * rate / _info.sample_rate < chunk + 32) break;
            var _b = buffer_create(chunk * channels * 2, buffer_fixed, 2);
            var _n = libretro_audio_read(core, _b, 0, chunk, channels, rate);
            if (_n <= 0 || waiting >= most * 3)
            {
                buffer_delete(_b);  // nothing to play, or far too much waiting: skip it
                continue;
            }
            buffer_set_used_size(_b, _n * channels * 2);
            audio_queue_sound(queue, _b, 0, _n * channels * 2);
            mine[$ string(real(_b))] = _b;
            waiting++;
        }
        // Starts when enough is ready; GameMaker stops a queue that ran empty, so this also starts it again
        if (waiting >= most && (voice < 0 || !audio_is_playing(voice)))
            voice = (emitter == undefined) ? audio_play_sound(queue, 0, false) : audio_play_sound_on(emitter, queue, false, 0);
    };

    /// Frees the buffers GameMaker has played. Call it in the Async - Audio Playback event
    static async_event = function()
    {
        if (queue < 0 || async_load[? "queue_id"] != queue) return;
        var _key = string(real(async_load[? "buffer_id"]));
        if (variable_struct_exists(mine, _key))
        {
            buffer_delete(mine[$ _key]);
            variable_struct_remove(mine, _key);
            waiting--;
            played++;
        }
    };

    static free = function()
    {
        if (queue < 0) return;
        if (voice >= 0) audio_stop_sound(voice);
        audio_free_play_queue(queue);
        queue = -1;
        var _names = variable_struct_get_names(mine);
        for (var _i = 0; _i < array_length(_names); _i++) buffer_delete(mine[$ _names[_i]]);
        mine = {};
        waiting = 0;
        if (libretro_is_valid(core)) libretro_audio_set_mode(core, LibretroAudioMode.Speaker);
    };
}
