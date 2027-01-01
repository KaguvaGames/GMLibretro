var _w = display_get_gui_width(), _h = display_get_gui_height();
if (surface_exists(picture)) { gpu_set_blendenable(false); draw_surface_stretched(picture, 0, 0, _w, _h); gpu_set_blendenable(true); }
if (array_length(show_list) > 0) exit;
if (playing < 0)
{
    lr_draw_header("Arcade", "W A S D or the arrows walk; or click where to go. Three coins open the present. K: see how loud each machine is. L: a lighter picture.");
    if (lr_is_touch() && lr_ui_button(_w - 130, 60, 114, 44, "Menu")) { room_goto(rm_lr_menu); exit; }
    if (lr_ui_button(_w - 156, 112, 140, 40, light ? "Full picture" : "Light picture")) light = !light;
    if (near >= 0)
    {
        var _m = A.machines[near];
        draw_set_colour(c_black);
        draw_set_alpha(0.6);
        draw_roundrect_ext(_w / 2 - 230, _h - 130, _w / 2 + 230, _h - 60, 14, 14, false);
        draw_set_alpha(1);
        lr_ui_text(_w / 2, _h - 120, _m.game.title, _m.game.trim, fa_center, 1.4);
        lr_ui_text(_w / 2, _h - 90, lr_is_touch() ? "A: play" : "E or a click: play", LR_COL_TEXT, fa_center);
    }
}
else
{
    var _g = A.machines[playing].game;
    draw_set_colour(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(0, 0, _w, 62, false);
    draw_set_alpha(1);
    lr_ui_text(16, 8, _g.title, _g.trim, fa_left, 1.4);
    lr_ui_text(16, 36, _g[$ "help"] ?? ((_g.bot == "tobu") ? lr_games()[0].help : lr_games()[1].help + ". Find every way over the tiles, and look at the door"), LR_COL_DIM);
    lr_ui_text(_w - 16, 12, "Esc: leave the machine", LR_COL_DIM, fa_right);
    for (var _i = 0; _i < array_length(tools); _i++)
    {
        var _t = tools[_i], _at = tool_at(_i);
        if ((_t[0] == "load" && kept < 0) || !tool_works(_i)) continue;
        lr_ui_button(_at[0], _at[1], _at[2], _at[3], lr_is_touch() ? _t[2] : $"{_t[1]}: {_t[2]}", tool == _t[0]);
    }
    if (lr_is_touch() && lr_ui_button(_w - 130, 70, 114, 44, "Leave")) leave();
}
lr_touch_draw();
