var _w = display_get_gui_width(), _h = display_get_gui_height();
if (surface_exists(picture)) { gpu_set_blendenable(false); draw_surface_stretched(picture, 0, 0, _w, _h); gpu_set_blendenable(true); }
if (array_length(show_list) > 0 || E == undefined) exit;
var _all = lr_rooms(), _r = _all[index], _n = array_length(_all), _i;
lr_draw_header(_r.title, (_r.key == "two" && E != undefined && E.machines[0].game.bot != "paint") ? "The game for two needs the TIC-80 core, which this platform does not have yet. Arrows move, Z flies, X dashes" : _r.help);
if (lr_is_touch() && lr_ui_button(_w - 130, 60, 114, 44, "Menu")) { room_goto(rm_lr_menu); exit; }
for (_i = 0; _i < _n; _i++) if (lr_ui_button(16, 78 + _i * 50, 190, 42, $"{_i + 1}: {_all[_i].title}", _i == index)) { enter(_i); exit; }
lr_ui_text(_w - 16, _h - 54, played().game.credit, LR_COL_DIM, fa_right);
lr_touch_draw();
