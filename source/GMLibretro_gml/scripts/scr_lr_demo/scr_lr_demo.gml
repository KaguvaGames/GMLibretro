// GMLibretro demo: the machines it can run, a small immediate-mode UI (Draw GUI), and the 3D arcade's models.
// Axes of the arcade: metres, x right, y down the room (as in a 2D room), z down, so "up" is -z.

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
function lr_start(_core_file, _game_file)
{
    var _core = libretro_core_load(_core_file);
    if (_core < 0) return lr_check(_core, "core " + _core_file);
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

// ---------------------------------------------------------------------------------------------------------------------
// 3D models of the arcade. Vertex: position, texture coordinate, colour
// ---------------------------------------------------------------------------------------------------------------------

function lr_vertex_format()
{
    static _f = undefined;
    if (_f == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_texcoord();
        vertex_format_add_colour();
        _f = vertex_format_end();
    }
    return _f;
}

/// Two triangles: corners a b c d in order around, with the texture's corners (0,0) (1,0) (1,1) (0,1)
function lr_quad(_vb, _a, _b, _c, _d, _col, _col2 = undefined)
{
    _col2 ??= _col; // colour of c and d
    var _p = [_a, _b, _c, _a, _c, _d];
    static _u = [0, 1, 1, 0, 1, 0], _v = [0, 0, 1, 0, 1, 1];
    for (var _i = 0; _i < 6; _i++)
    {
        vertex_position_3d(_vb, _p[_i][0], _p[_i][1], _p[_i][2]);
        vertex_texcoord(_vb, _u[_i], _v[_i]);
        vertex_colour(_vb, _v[_i] == 0 ? _col : _col2, 1);
    }
}

function lr_box(_vb, _x1, _y1, _z1, _x2, _y2, _z2, _col)
{
    var _side = merge_colour(_col, c_black, 0.3), _dark = merge_colour(_col, c_black, 0.55);
    lr_quad(_vb, [_x1, _y1, _z1], [_x2, _y1, _z1], [_x2, _y2, _z1], [_x1, _y2, _z1], _col);      // top
    lr_quad(_vb, [_x1, _y2, _z1], [_x2, _y2, _z1], [_x2, _y2, _z2], [_x1, _y2, _z2], _side);     // front
    lr_quad(_vb, [_x1, _y1, _z1], [_x2, _y1, _z1], [_x2, _y1, _z2], [_x1, _y1, _z2], _dark);
    lr_quad(_vb, [_x1, _y1, _z1], [_x1, _y2, _z1], [_x1, _y2, _z2], [_x1, _y1, _z2], _dark);
    lr_quad(_vb, [_x2, _y1, _z1], [_x2, _y2, _z1], [_x2, _y2, _z2], [_x2, _y1, _z2], _dark);
}

/// The cabinet, around (0, 0), its front towards +y. The screen and the sign are drawn apart
function lr_make_cabinet(_body, _trim)
{
    static _outline = [[0.30, 0], [0.30, -0.85], [0.42, -0.95], [0.42, -1.00], [0.12, -1.08], [0.00, -1.62], [0.25, -1.68], [0.25, -1.92], [-0.40, -1.92], [-0.40, 0]];
    static _fans = [[[-0.40, 0], [0.30, 0], [0.30, -0.85], [-0.40, -0.85]],
        [[-0.40, -0.85], [0.30, -0.85], [0.42, -0.95], [0.42, -1.00], [0.12, -1.08], [-0.40, -1.08]],
        [[-0.40, -1.08], [0.12, -1.08], [0.00, -1.62], [-0.40, -1.62]],
        [[-0.40, -1.92], [-0.40, -1.62], [0.00, -1.62], [0.25, -1.68], [0.25, -1.92]]];
    var _black = make_colour_rgb(14, 13, 18), _dark = merge_colour(_body, c_black, 0.45);
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, lr_vertex_format());
    // sides, 3 cm wider than the middle, with a bright edge
    for (var _s = -1; _s <= 1; _s += 2)
    {
        var _x = 0.36 * _s;
        for (var _f = 0; _f < array_length(_fans); _f++)
        {
            var _p = _fans[_f];
            for (var _i = 1; _i < array_length(_p) - 1; _i++)
            {
                var _t = [_p[0], _p[_i], _p[_i + 1]];
                for (var _k = 0; _k < 3; _k++)
                {
                    vertex_position_3d(_vb, _x, _t[_k][0], _t[_k][1]);
                    vertex_texcoord(_vb, 0, 0);
                    vertex_colour(_vb, merge_colour(_dark, _body, clamp(-_t[_k][1] / 1.9, 0, 1)), 1);
                }
            }
        }
        for (var _i = 0; _i < array_length(_outline) - 1; _i++)
        {
            var _a = _outline[_i], _b = _outline[_i + 1], _x2 = 0.33 * _s;
            lr_quad(_vb, [_x, _a[0], _a[1]], [_x, _b[0], _b[1]], [_x2, _b[0], _b[1]], [_x2, _a[0], _a[1]], _trim);
        }
    }
    // the middle: front, controls, screen frame, sign, top, back
    var _cols = [_dark, _dark, _black, merge_colour(_body, c_black, 0.2), _black, _black, _black, _dark, _dark];
    for (var _i = 0; _i < array_length(_outline) - 1; _i++)
    {
        var _a = _outline[_i], _b = _outline[_i + 1];
        var _in = (_i == 4) ? 0 : 0.012; // a little inside the sides
        lr_quad(_vb, [-0.33, _b[0] - _in, _b[1]], [0.33, _b[0] - _in, _b[1]], [0.33, _a[0] - _in, _a[1]], [-0.33, _a[0] - _in, _a[1]], _cols[_i]);
    }
    // coin door, stick and buttons
    lr_box(_vb, -0.12, 0.288, -0.55, 0.12, 0.305, -0.25, make_colour_rgb(52, 50, 60));
    lr_box(_vb, -0.07, 0.30, -0.47, -0.03, 0.312, -0.40, make_colour_rgb(230, 60, 60));
    lr_box(_vb, 0.03, 0.30, -0.47, 0.07, 0.312, -0.40, make_colour_rgb(230, 60, 60));
    lr_box(_vb, -0.19, 0.275, -1.12, -0.175, 0.29, -1.03, make_colour_rgb(150, 150, 160));
    lr_box(_vb, -0.205, 0.26, -1.16, -0.16, 0.305, -1.115, make_colour_rgb(235, 50, 60));
    lr_box(_vb, 0.06, 0.28, -1.055, 0.10, 0.32, -1.03, make_colour_rgb(255, 210, 60));
    lr_box(_vb, 0.14, 0.26, -1.06, 0.18, 0.30, -1.035, make_colour_rgb(80, 220, 120));
    vertex_end(_vb);
    vertex_freeze(_vb);
    return _vb;
}

/// The screen: a 4-corner plate on the cabinet's tilted front, for a surface (u right, v down)
function lr_make_screen()
{
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, lr_vertex_format());
    // along the slope from (y 0.12, z -1.08) to (0.00, -1.62), 1 cm in front of it
    var _h = 0.50, _w = _h * 10 / 9, _len = 0.5532;
    var _t1 = (_len - _h) / 2 / _len, _t2 = 1 - _t1;
    var _y1 = 0.12 - 0.12 * _t1 + 0.010, _z1 = -1.08 - 0.54 * _t1 - 0.002;
    var _y2 = 0.12 - 0.12 * _t2 + 0.010, _z2 = -1.08 - 0.54 * _t2 - 0.002;
    lr_quad(_vb, [-_w / 2, _y2, _z2], [_w / 2, _y2, _z2], [_w / 2, _y1, _z1], [-_w / 2, _y1, _z1], c_white);
    vertex_end(_vb);
    vertex_freeze(_vb);
    return _vb;
}

function lr_make_sign()
{
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, lr_vertex_format());
    lr_quad(_vb, [-0.325, 0.252, -1.905], [0.325, 0.252, -1.905], [0.325, 0.252, -1.695], [-0.325, 0.252, -1.695], c_white);
    vertex_end(_vb);
    vertex_freeze(_vb);
    return _vb;
}

/// Floor with a carpet, walls with neon lines. machines: array of { x, y, trim }, whose screens light the floor
function lr_make_room(_x1, _y1, _x2, _y2, _machines)
{
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, lr_vertex_format());
    var _step = 0.25;
    var _light = function(_x, _y, _col, _machines)
    {
        for (var _i = 0; _i < array_length(_machines); _i++)
        {
            var _m = _machines[_i];
            var _d = point_distance(_x, _y, _m.x, _m.y + 0.9);
            _col = merge_colour(_col, _m.trim, 0.42 * max(0, 1 - _d / 1.5));
        }
        return _col;
    };
    for (var _ix = 0; _ix < (_x2 - _x1) / _step; _ix++)
    for (var _iy = 0; _iy < (_y2 - _y1) / _step; _iy++)
    {
        var _x = _x1 + _ix * _step, _y = _y1 + _iy * _step;
        var _n = (_ix * 7 + _iy * 13 + (_ix * _iy) mod 5) mod 11;
        var _col = ((_ix + _iy) & 1) ? make_colour_rgb(36, 26, 58) : make_colour_rgb(30, 22, 50);
        if (_n == 0) _col = make_colour_rgb(98, 38, 92);
        if (_n == 5) _col = make_colour_rgb(30, 78, 104);
        var _p = [[_x, _y], [_x + _step, _y], [_x + _step, _y + _step], [_x, _y], [_x + _step, _y + _step], [_x, _y + _step]];
        for (var _k = 0; _k < 6; _k++)
        {
            vertex_position_3d(_vb, _p[_k][0], _p[_k][1], 0);
            vertex_texcoord(_vb, 0, 0);
            vertex_colour(_vb, _light(_p[_k][0], _p[_k][1], _col, _machines), 1);
        }
    }
    var _low = make_colour_rgb(26, 20, 44), _high = make_colour_rgb(52, 34, 84), _roof = make_colour_rgb(16, 13, 26);
    var _walls = [[_x1, _y1, _x2, _y1], [_x2, _y1, _x2, _y2], [_x2, _y2, _x1, _y2], [_x1, _y2, _x1, _y1]];
    var _neon = [LR_COL_ACCENT, LR_COL_CYAN, LR_COL_ACCENT, LR_COL_CYAN];
    for (var _i = 0; _i < 4; _i++)
    {
        var _w = _walls[_i];
        lr_quad(_vb, [_w[0], _w[1], -2.8], [_w[2], _w[3], -2.8], [_w[2], _w[3], 0], [_w[0], _w[1], 0], _high, _low);
        // neon: a bright line, and its glow on the wall above and below
        var _nx = sign(_w[1] - _w[3]) * 0.02, _ny = sign(_w[2] - _w[0]) * 0.02; // towards the room
        var _ax = _w[0] + _nx, _ay = _w[1] + _ny, _bx = _w[2] + _nx, _by = _w[3] + _ny;
        var _glow = merge_colour(_high, _neon[_i], 0.5);
        lr_quad(_vb, [_ax, _ay, -2.62], [_bx, _by, -2.62], [_bx, _by, -2.40], [_ax, _ay, -2.40], _high, _glow);
        lr_quad(_vb, [_ax, _ay, -2.18], [_bx, _by, -2.18], [_bx, _by, -2.36], [_ax, _ay, -2.36], merge_colour(_high, _low, 0.2), _glow);
        lr_quad(_vb, [_ax, _ay, -2.40], [_bx, _by, -2.40], [_bx, _by, -2.36], [_ax, _ay, -2.36], merge_colour(_neon[_i], c_white, 0.45));
    }
    lr_quad(_vb, [_x1, _y1, -2.8], [_x2, _y1, -2.8], [_x2, _y2, -2.8], [_x1, _y2, -2.8], _roof);
    vertex_end(_vb);
    vertex_freeze(_vb);
    return _vb;
}

/// Draws a machine's name on a surface for its lit sign
function lr_draw_sign(_surface, _game)
{
    if (surface_exists(_surface)) return _surface;
    _surface = surface_create(260, 84);
    surface_set_target(_surface);
    draw_clear(merge_colour(_game.trim, c_white, 0.25));
    draw_set_colour(_game.body);
    draw_rectangle(0, 0, 259, 9, false);
    draw_rectangle(0, 74, 259, 83, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _s = min(2.6, 236 / string_width(_game.title));
    draw_set_colour(_game.trim);
    draw_text_transformed(132, 45, _game.title, _s, _s, 0);
    draw_set_colour(merge_colour(_game.body, c_black, 0.45));
    draw_text_transformed(130, 43, _game.title, _s, _s, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    surface_reset_target();
    return _surface;
}
