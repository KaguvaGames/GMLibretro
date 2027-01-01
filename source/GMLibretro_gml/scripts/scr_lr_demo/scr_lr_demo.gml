// GMLibretro demo: the machines it can run, and a small immediate-mode UI (Draw GUI).
// The 3D arcade is in scr_lr_arcade and the scripts beside it.

#macro LR_COL_BG       make_colour_rgb(18, 16, 28)
#macro LR_COL_PANEL    make_colour_rgb(34, 31, 50)
#macro LR_COL_BTN      make_colour_rgb(54, 49, 78)
#macro LR_COL_BTN_HOT  make_colour_rgb(80, 72, 116)
#macro LR_COL_ACCENT   make_colour_rgb(255, 120, 190)
#macro LR_COL_CYAN     make_colour_rgb(80, 220, 240)
#macro LR_COL_TEXT     make_colour_rgb(236, 234, 244)
#macro LR_COL_DIM      make_colour_rgb(152, 146, 176)
#macro LR_COL_OK       make_colour_rgb(110, 220, 120)
#macro LR_COL_BAD      make_colour_rgb(255, 100, 90)

/// The machines of the demo: a core and a game for it
function lr_games()
{
    static _games = [
        { title: "TOBU TOBU GIRL", core: "sameboy", file: "games/tobu.gb", credit: "Tobu Tobu Girl by Tangram Games (CC BY 4.0 / MIT)",
          body: make_colour_rgb(206, 52, 96), trim: make_colour_rgb(255, 196, 70), help: "Arrows move, Z (B) fly, X (A) dash, Enter = Start" },
        { title: "LIBBET", core: "sameboy", file: "games/libbet.gb", credit: "Libbet and the Magic Floor by Damian Yerrick and Martin Korth (zlib)",
          body: make_colour_rgb(44, 110, 196), trim: make_colour_rgb(120, 240, 220), help: "Arrows roll, X (A) jump or choose, Enter = Start" },
        { title: "TEST CORE", core: "testcore", file: "games/test.gmt", credit: "GMLibretro's own test core: a pattern and a tone made by formulas",
          body: make_colour_rgb(70, 66, 84), trim: make_colour_rgb(190, 255, 120), help: "No game: it shows what the self-test checks" },
    ];
    return _games;
}

/// Loads a core and starts a game. Returns the core's handle or a LibretroError (with the reason in the footer)
function lr_start(_core_file, _game_file, _options = [])
{
    var _core = libretro_core_load(_core_file);
    if (_core < 0) return lr_check(_core, "core " + _core_file);
    for (var _i = 0; _i < array_length(_options); _i++) libretro_option_set_value(_core, _options[_i][0], _options[_i][1]);
    var _r = libretro_content_load_any(_core, _game_file);
    if (_r < 0)
    {
        lr_check(_r, "game " + _game_file);
        libretro_core_unload(_core);
        return _r;
    }
    return _core;
}

/// Shows an error in the footer when a call failed (code < 0). Returns the code
function lr_check(_code, _what)
{
    if (_code < 0) global.lr_last_message = _what + ": " + libretro_error_name(_code) + ": " + libretro_last_error();
    return _code;
}

/// The player's controls: keyboard and the first gamepad that is connected
function lr_pad()
{
    for (var _i = 0; _i < min(12, gamepad_get_device_count()); _i++) if (gamepad_is_connected(_i)) return _i;
    return -1;
}

function lr_send_controls(_core)
{
    var _pad = lr_pad();
    libretro_input_send(_core, 0, libretro_joypad_from_keyboard() | libretro_joypad_from_gamepad(_pad) | lr_touch_bits(), _pad);
}

// ---------------------------------------------------------------------------------------------------------------------
// Touch: a joypad drawn on the screen of phones
// ---------------------------------------------------------------------------------------------------------------------

function lr_is_touch() { return os_type == os_android || os_type == os_ios; }

/// [bit, x, y, radius, label] in GUI pixels
function lr_touch_layout()
{
    static _layout = [
        [LibretroJoypad.Up, 130, 440, 46, "^"], [LibretroJoypad.Down, 130, 600, 46, "v"],
        [LibretroJoypad.Left, 50, 520, 46, "<"], [LibretroJoypad.Right, 210, 520, 46, ">"],
        [LibretroJoypad.B, 1090, 580, 54, "B"], [LibretroJoypad.A, 1210, 520, 54, "A"],
        [LibretroJoypad.Start, 1210, 640, 36, "start"], [LibretroJoypad.Select, 1090, 670, 30, "sel"],
    ];
    return _layout;
}

function lr_touch_bits()
{
    if (!lr_is_touch()) return 0;
    var _l = lr_touch_layout(), _bits = 0;
    for (var _d = 0; _d < 5; _d++)
    {
        if (!device_mouse_check_button(_d, mb_left)) continue;
        var _x = device_mouse_x_to_gui(_d), _y = device_mouse_y_to_gui(_d);
        for (var _i = 0; _i < array_length(_l); _i++)
            if (point_distance(_x, _y, _l[_i][1], _l[_i][2]) < _l[_i][3] * 1.2) _bits |= 1 << _l[_i][0];
    }
    return _bits;
}

function lr_touch_draw()
{
    if (!lr_is_touch()) return;
    var _l = lr_touch_layout(), _bits = lr_touch_bits();
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    for (var _i = 0; _i < array_length(_l); _i++)
    {
        draw_set_colour(c_white);
        draw_set_alpha((_bits >> _l[_i][0] & 1) ? 0.5 : 0.2);
        draw_circle(_l[_i][1], _l[_i][2], _l[_i][3], false);
        draw_set_alpha(0.9);
        draw_text(_l[_i][1], _l[_i][2], _l[_i][4]);
    }
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------------------------------------------------------------------------------------------
// UI
// ---------------------------------------------------------------------------------------------------------------------

function lr_ui_text(_x, _y, _text, _col = LR_COL_TEXT, _halign = fa_left, _scale = 1)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    draw_set_halign(fa_left);
}

/// A button: returns true on the frame it is clicked
function lr_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_hot ? LR_COL_BTN_HOT : LR_COL_BTN);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    if (_on)
    {
        draw_set_colour(LR_COL_ACCENT);
        draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, true);
    }
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(LR_COL_TEXT);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// The page title and its one-line help
function lr_draw_header(_title, _help)
{
    var _w = display_get_gui_width();
    draw_set_colour(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(0, 0, _w, 52, false);
    draw_set_alpha(1);
    lr_ui_text(16, 6, _title, LR_COL_ACCENT);
    lr_ui_text(16, 28, _help, LR_COL_DIM);
    lr_ui_text(_w - 16, 6, "Esc: menu", LR_COL_DIM, fa_right);
}
