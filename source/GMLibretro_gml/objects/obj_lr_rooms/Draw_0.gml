if (E == undefined) exit;
var _all = lr_rooms(), _r = _all[index], _S = E.stage, _i;
if (array_length(show_list) == 0)
{
    var _c = variable_clone(lr_way(_r.way, time)), _k = min(1, 1280 / max(1, window_get_width())), _sway = max(0, time - _r.long);
    // somebody plays: the camera goes near the picture
    close = lerp(close, human ? 1 : 0, 1 - exp(-min(delta_time / 1000000, 0.1) * 4));
    if (_r.key == "wall") { var _at = played().middle; look_near = [0, _at[0], _at[1] - 1.05, _at[2], _at[0], _at[1], _at[2], 50, 1, 0]; }
    else look_near = _r.close;
    for (_i = 1; _i < 10; _i++) _c[_i] = lerp(_c[_i], look_near[_i], close);
    lr_aim(_S, _c);
    _S.eye[0] += dsin(_sway * 14) * 0.05 * _c[8] * (1 - close); _S.blur = 0;
    picture = _S.draw(max(64, window_get_width() * _k), max(36, window_get_height() * _k), 1);
    exit;
}
// a film: every picture is 1/60 s after the last, however long it takes
var _dt = 1 / 60, _save = false, _name = "";
do
{
    time += _dt; _S.time += _dt;
    for (_i = 0; _i < array_length(E.machines); _i++) { E.machines[_i].play(_dt); E.machines[_i].look((show_frame == 0) ? 1 : _dt); }
    _r.step(E, time, _dt);
    lr_aim(_S, lr_way(_r.way, time));
    if (_r.key == "light") E.hear = E.now;
    lr_show_sound(E);
    show_frame++;
    if (array_length(stills) > 0) { _save = time >= stills[0][1]; _name = $"still_{show_list[0]}_{round(stills[0][1] * 10)}"; }
    else { _save = !sound_only || time >= _r.long; _name = $"{show_list[0]}/{string_replace_all(string_format(show_frame, 5, 0), " ", "0")}"; }
}
until (_save || time > 30);
picture = _S.draw(1920, 1080, (array_length(stills) > 0) ? 1.5 : 2);
if (!sound_only) surface_save(picture, $"gmlibretro_show/{_name}.png");
if (array_length(stills) > 0)
{
    var _last = stills[0][0];
    array_shift(stills);
    if (array_length(stills) == 0) { game_end(); exit; }
    if (stills[0][0] != _last) { show_list = [stills[0][0]]; enter(find(show_list[0])); }
}
else if (time >= _r.long)
{
    lr_show_sound(E, $"gmlibretro_show/{show_list[0]}.wav");
    array_shift(show_list);
    if (array_length(show_list) == 0) { game_end(); exit; }
    enter(find(show_list[0]));
}
