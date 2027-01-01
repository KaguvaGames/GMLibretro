var _s = A.stage, _i;
_s.paper = lr_arcade_paper(_s.paper, A.machines);
if (array_length(show_list) == 0)
{
    for (_i = 0; _i < ready; _i++) A.machines[_i].look(1 / 60);
    var _k = min(1, (light ? 720 : 1280) / max(1, window_get_width()));
    _s.blur = 0; _s.smoke = !light; _s.mirror = !light;
    picture = _s.draw(max(64, window_get_width() * _k), max(36, window_get_height() * _k), 1);
    exit;
}

// ---- a film: every picture is 1/60 s after the last, however long it takes -------------------------------------------------
var _dt = 1 / 60, _save = false, _name = "";
if (!surface_exists(A.machines[0].picture)) for (_i = 0; _i < 8; _i++) A.machines[_i].look(1);
do
{
    A.shot_time += _dt;
    _s.time += _dt;
    for (_i = 0; _i < 8; _i++) { A.machines[_i].play(_dt); A.machines[_i].controls(_dt); A.machines[_i].look(_dt); }
    lr_arcade_door(A, _dt);
    A.prize.step(_dt);
    A.shot.step(A, A.shot_time, _dt);
    lr_show_sound(A);
    show_frame++;
    if (array_length(stills) > 0) { _save = A.shot_time >= stills[0][1]; _name = $"still_{show_list[0]}_{round(stills[0][1] * 10)}"; }
    else { _save = (show_frame mod show_every == 0); _name = $"{show_list[0]}/{string_replace_all(string_format(show_frame div show_every, 5, 0), " ", "0")}"; }
}
until (_save || A.shot_time > 30);
picture = _s.draw(show_wide, show_high, show_big);
if (A.living != undefined)
{
    var _l = A.living;
    _l.time = _s.time;
    _l.paper = _s.paper;
    _l.screen.light = [0.42, 0.34, 0.62];
    _l.tube.show.picture = picture;
    picture = _l.draw(show_wide, show_high, show_big);
}
surface_save(picture, $"gmlibretro_show/{_name}.png");
if (array_length(stills) > 0)
{
    var _last = stills[0][0];
    array_shift(stills);
    if (array_length(stills) == 0) { game_end(); exit; }
    if (stills[0][0] != _last) { show_list = [stills[0][0]]; lr_show_begin(A, show_list[0]); }
}
else if (A.shot_time >= A.shot.long)
{
    A.shot_name = show_list[0];
    array_shift(show_list); show_frame = 0;
    lr_note($"done {_name}");
    lr_show_sound(A, $"gmlibretro_show/{A.shot_name}.wav");
    if (array_length(show_list) == 0) { game_end(); exit; }
    lr_show_begin(A, show_list[0]);
}
