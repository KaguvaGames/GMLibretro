var _w = display_get_gui_width(), _h = display_get_gui_height();
if (playing < 0)
{
    lr_draw_header("Arcade", "W A S D or the arrows walk and turn, drag to look. Every machine runs its own libretro core.");
    if (near >= 0)
    {
        var _m = machines[near];
        draw_set_colour(c_black);
        draw_set_alpha(0.6);
        draw_roundrect_ext(_w / 2 - 230, _h - 130, _w / 2 + 230, _h - 60, 14, 14, false);
        draw_set_alpha(1);
        lr_ui_text(_w / 2, _h - 120, _m.game.title, _m.trim, fa_center, 1.4);
        lr_ui_text(_w / 2, _h - 90, lr_is_touch() ? "A: play" : "E: play", LR_COL_TEXT, fa_center);
    }
}
else
{
    draw_set_colour(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(0, 0, _w, 62, false);
    draw_set_alpha(1);
    lr_ui_text(16, 8, machines[playing].game.title, machines[playing].trim, fa_left, 1.4);
    lr_ui_text(16, 36, machines[playing].game.help, LR_COL_DIM);
    lr_ui_text(_w - 16, 12, "Esc: leave the machine", LR_COL_DIM, fa_right);
    if (lr_is_touch() && lr_ui_button(_w - 130, 70, 114, 44, "Leave")) leave();
}
lr_touch_draw();
