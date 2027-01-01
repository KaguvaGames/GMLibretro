if (global.lr_show != "") exit;
// Footer: version, the last error; and what a core wants to tell the player
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.lr_ok) lr_ui_text(12, _h - 25, libretro_get_version() + "  |  " + string(fps) + " fps", LR_COL_DIM);
if (global.lr_last_message != "") lr_ui_text(_w - 12, _h - 25, string_copy(global.lr_last_message, 1, 110), LR_COL_BAD, fa_right);
if (global.lr_toast_time > 0)
{
    var _tw = string_width(global.lr_toast) + 40;
    draw_set_colour(LR_COL_PANEL);
    draw_roundrect_ext(_w / 2 - _tw / 2, _h - 84, _w / 2 + _tw / 2, _h - 48, 12, 12, false);
    lr_ui_text(_w / 2, _h - 76, global.lr_toast, LR_COL_TEXT, fa_center);
}
