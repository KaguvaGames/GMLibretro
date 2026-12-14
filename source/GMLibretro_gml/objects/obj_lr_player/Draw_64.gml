lr_draw_header("Player", core > 0 ? help + "     F5 / F8: save / load the state" : "No machine is running");
var _w = display_get_gui_width(), _h = display_get_gui_height();

// the picture
draw_set_colour(c_black);
draw_roundrect_ext(16, 64, 836, _h - 42, 10, 10, false);
if (core > 0)
{
    picture = libretro_video_update_surface(core, picture);
    libretro_video_draw(core, picture, 26, 72, 800, _h - 124, true);
}

// the machine
var _x = 852, _bw = 100, _y = 64;
var _games = lr_games();
for (var _i = 0; _i < 3; _i++) if (lr_ui_button(_x + _i * 106, _y, _bw, 34, ["Tobu", "Libbet", "Test"][_i], title == _games[_i].title)) open_game(_i);
if (os_type == os_windows || os_type == os_macosx || os_type == os_linux)
{
    if (lr_ui_button(_x + 318, _y, 94, 34, "Open..."))
    {
        var _core_file = get_open_filename("libretro core|*" + filename_ext(libretro_core_file_name("x")), "");
        var _game_file = (_core_file == "") ? "" : get_open_filename("game|*.*", "");
        if (_game_file != "") open_core(_core_file, _game_file, filename_change_ext(filename_name(_game_file), ""), "");
    }
}
if (core <= 0) exit;
_y += 44;
for (var _i = 0; _i < 5; _i++)
    if (lr_ui_button(_x + _i * 84, _y, 76, 34, _i == 0 ? "Pause" : string(speeds[_i]) + "x", speed_index == _i))
    {
        speed_index = _i;
        lr_check(libretro_set_speed(core, speeds[_i]), "speed");
    }
_y += 44;
if (lr_ui_button(_x, _y, _bw, 34, "Reset")) lr_check(libretro_core_reset(core), "reset");
if (lr_ui_button(_x + 106, _y, _bw, 34, "Save state")) lr_check(libretro_state_save_file(core, $"libretro/saves/{title}.state"), "save state");
if (lr_ui_button(_x + 212, _y, _bw, 34, "Load state")) lr_check(libretro_state_load_file(core, $"libretro/saves/{title}.state"), "load state");
_y += 44;
for (var _i = 0; _i < 3; _i++) if (lr_ui_button(_x + _i * 140, _y, 132, 34, ["No sound", "Own output", "GM audio"][_i], sound == _i)) set_sound(_i);

// what it says about itself
_y += 48;
var _c = libretro_core_get_info(core), _v = libretro_video_get_info(core), _a = libretro_audio_get_info(core);
lr_ui_text(_x, _y, $"{_c.name} {_c.version}", LR_COL_ACCENT);
lr_ui_text(_x, _y + 20, $"{_v.width} x {_v.height}, {string_format(_v.fps, 0, 2)} fps, format {["0RGB1555", "XRGB8888", "RGB565"][_v.pixel_format]}", LR_COL_DIM);
lr_ui_text(_x, _y + 40, $"frame {_v.frames_run}, picture {_v.frame}", LR_COL_DIM);
lr_ui_text(_x, _y + 60, $"sound {_a.sample_rate} Hz, {string_format(_a.buffered_ms, 0, 0)} ms waiting, ran empty {_a.underruns}x", LR_COL_DIM);
draw_set_colour(LR_COL_PANEL);
draw_rectangle(_x, _y + 86, _x + 412, _y + 92, false);
draw_set_colour(LR_COL_CYAN);
draw_rectangle(_x, _y + 86, _x + 412 * clamp(_a.peak, 0, 1), _y + 92, false);

// options: a click takes the next value
_y += 108;
lr_ui_text(_x, _y, $"Options of the core ({array_length(option_list)}): click to change", LR_COL_TEXT);
_y += 24;
var _rows = floor((_h - 44 - _y) / 26);
if (mouse_wheel_down()) option_scroll = min(option_scroll + 1, max(0, array_length(option_list) - _rows));
if (mouse_wheel_up()) option_scroll = max(option_scroll - 1, 0);
for (var _i = option_scroll; _i < min(array_length(option_list), option_scroll + _rows); _i++)
{
    var _o = option_list[_i], _oy = _y + (_i - option_scroll) * 26;
    var _at = array_get_index(_o.values, _o.value);
    if (lr_ui_button(_x, _oy, 412, 23, ""))
    {
        lr_check(libretro_option_set_value(core, _o.key, _o.values[(_at + 1) mod array_length(_o.values)]), "option");
        read_options();
        break;
    }
    lr_ui_text(_x + 8, _oy + 3, string_copy(_o.name, 1, 25), LR_COL_DIM);
    lr_ui_text(_x + 404, _oy + 3, string_copy(_at >= 0 ? _o.labels[_at] : _o.value, 1, 18), LR_COL_TEXT, fa_right);
}
lr_touch_draw();
