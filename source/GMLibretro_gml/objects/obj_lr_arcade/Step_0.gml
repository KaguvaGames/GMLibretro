if (array_length(show_list) > 0) exit;     // films: see Draw
var _dt = min(delta_time / 1000000, 0.1), _i, _m, _S = A.stage;
_S.time += _dt;
if (ready < array_length(A.machines)) A.machines[ready++].boot();

// ---- autotest: a scripted visit --------------------------------------------------------------------------------------
if (global.lr_autotest)
{
    test_time++;
    var _new = A.machines[0].game.core == "tic80", _a = A.machines[_new ? 5 : 0], _b = A.machines[1];      // two copies of SameBoy
    if (test_core > 0) libretro_update(test_core, _dt);
    if (test_time == 100) screen_save("gmlibretro_autotest_arcade_room.png");
    if (test_time == 130) enter(_new ? 5 : 0);
    if (test_time == 60) { A.prize.take(0.62, 4.18); A.prize.take(1.20, 4.22); A.prize.take(1.78, 4.16); }
    if (test_time == 180 || test_time == 300 || test_time == 400) screen_save($"gmlibretro_autotest_arcade_{test_time}.png");
    // saving a screenshot stops the game longer than the sound that is ready: from here there are none
    if (test_time == 520 && _a.core > 0) test_underruns = libretro_audio_get_info(_a.core).underruns;
    if (test_time > 520 && delta_time > 50000) test_hitches++;
    if (test_time mod 60 == 0 && test_time < 880 && _a.core > 0)
    {
        var _w = libretro_audio_get_info(_a.core);
        test_waiting += $" {string_format(_w.buffered_ms, 0, 0)}" + (_w.underruns > 0 ? $"({_w.underruns})" : "");
    }
    if (test_time == 880)
    {
        var _all = _a.core > 0 && _b.core > 0 && test_core > 0;
        global.lr_autotest_check("arcade: three machines run", _all, $"{_a.core} {_b.core} {test_core}");
        if (_all)
        {
            var _ia = libretro_video_get_info(_a.core), _ib = libretro_video_get_info(_b.core);
            global.lr_autotest_check("arcade: SameBoy twice, two games at once", _ia.frames_run > 600 && _ib.frames_run > 600 && libretro_video_hash(_a.core) != libretro_video_hash(_b.core),
                $"{_ia.frames_run} and {_ib.frames_run} frames");
            global.lr_autotest_check("arcade: pictures on their surfaces", surface_exists(_a.picture) && surface_get_width(_a.picture) == 160 && surface_exists(_b.picture));
            global.lr_autotest_check("arcade: the door reads a game's score", _new ? (A.goal == 56 && A.score > 0) : (A.goal == 23 || A.goal == 30), $"{A.score} of {A.goal}");
            global.lr_autotest_check("arcade: three coins open the present", A.prize.open == 1 && !A.machines[A.prize.index].halted, A.machines[A.prize.index].game.title);
            if (_new) global.lr_autotest_check("arcade: two TIC-80 games, and one of them as blocks", libretro_video_hash(A.machines[0].core) != libretro_video_hash(A.machines[2].core) && libretro_video_get_width(A.machines[0].core) == 240 && !array_all(A.blocks.owner, function(_o) { return _o == 0; }));
            var _s = libretro_audio_get_info(_a.core);
            global.lr_autotest_check("arcade: sound plays on the device", _s.device_rate == 48000 && _s.consumed > _s.sample_rate * 5, $"{_s.consumed} samples of {_s.sample_rate} Hz, {_s.buffered_ms} ms waiting");
            var _sound = $"ran empty {_s.underruns - test_underruns} times in 360 steps, {test_hitches} steps longer than 50 ms, dropped {_s.dropped}; ms waiting each second:{test_waiting}";
            global.lr_autotest_log($"arcade: {string_format(360000000 / max(1, test_steps), 0, 1)} steps a second, {string_format(test_cores / 360000, 0, 1)} ms of each for the machines; window {window_get_width()} x {window_get_height()}");
            var _had = array_length(history);
            for (_i = 0; _i < 60; _i++) back(_a.core);
            global.lr_autotest_check("arcade: rewinding", _had > 600 && array_length(history) == _had - 60 && libretro_video_get_info(_a.core).frames_run > 600, $"{_had} states kept");
            // a machine that can't run the demo at speed says nothing about the sound: not counted as a pass
            if (test_hitches > 10) global.lr_autotest_log("SKIPPED arcade: steady sound, this machine is too slow to tell  (" + _sound + ")");
            else global.lr_autotest_check("arcade: steady sound", _s.underruns - test_underruns <= test_hitches && _s.dropped < _s.sample_rate, _sound);
        }
    }
}

if (keyboard_check_pressed(ord("L"))) light = !light;
if (keyboard_check_pressed(ord("K")) && playing < 0) { rings = !rings; if (A.rings == undefined) A.rings = new LrRings(A, 0.85, 2.7); A.rings.show(rings); }

// ---- walking -----------------------------------------------------------------------------------------------------------
var _pad = lr_pad(), _bits = lr_touch_bits();
if (playing < 0)
{
    var _go = (keyboard_check(ord("W")) || keyboard_check(vk_up)) - (keyboard_check(ord("S")) || keyboard_check(vk_down));
    var _side = (keyboard_check(ord("D")) || keyboard_check(vk_right)) - (keyboard_check(ord("A")) || keyboard_check(vk_left));
    _go += (_bits >> LibretroJoypad.Up & 1) - (_bits >> LibretroJoypad.Down & 1);
    _side += (_bits >> LibretroJoypad.Right & 1) - (_bits >> LibretroJoypad.Left & 1);
    if (_pad >= 0)
    {
        var _ax = gamepad_axis_value(_pad, gp_axislh), _ay = gamepad_axis_value(_pad, gp_axislv);
        if (abs(_ax) > 0.2) _side += _ax;
        if (abs(_ay) > 0.2) _go -= _ay;
    }
    // in the secret room the camera looks the other way
    var _vx = _side, _vy = _go;
    if (px > 6.2) { _vx = _go; _vy = -_side; }
    // a tap or a click: walk there, or to that machine
    if (mouse_check_button_pressed(mb_left) && _bits == 0 && device_mouse_y_to_gui(0) > 60 && !(device_mouse_x_to_gui(0) > display_get_gui_width() - 150 && device_mouse_y_to_gui(0) < 160))
    {
        var _f = lr_v_unit([cam[3] - cam[0], cam[4] - cam[1], cam[5] - cam[2]]), _r = lr_v_unit([_f[1], -_f[0], 0]), _u = lr_v_cross(_r, _f), _th = dtan(cam[6] / 2);
        var _mx = (device_mouse_x_to_gui(0) / display_get_gui_width() * 2 - 1) * _th * display_get_gui_width() / display_get_gui_height(), _my = (1 - device_mouse_y_to_gui(0) / display_get_gui_height() * 2) * _th;
        var _d = lr_v_add(lr_v_add(_f, _r, _mx), _u, _my), _k;
        goal = undefined;
        if (_d[1] > 0.01 && px < 6)
        {
            _k = (5.3 - cam[1]) / _d[1];
            var _hx = cam[0] + _d[0] * _k, _hz = cam[2] + _d[2] * _k;
            if (_hz > 0.35 && _hz < 2.05) for (_i = 0; _i < array_length(A.machines); _i++) if (abs(A.machines[_i].x - _hx) < 0.45) goal = [A.machines[_i].x, 4.65, _i];
        }
        if (goal == undefined && _d[2] < -0.01) { _k = -cam[2] / _d[2]; goal = [cam[0] + _d[0] * _k, cam[1] + _d[1] * _k, -1]; }
    }
    if (_vx != 0 || _vy != 0) goal = undefined;
    else if (goal != undefined)
    {
        var _far = point_distance(px, py, goal[0], goal[1]);
        if (_far < 0.08) { if (goal[2] >= 0) enter(goal[2]); goal = undefined; }
        else { _vx = (goal[0] - px) / _far; _vy = (goal[1] - py) / _far; }
    }
    var _len = sqrt(_vx * _vx + _vy * _vy);
    pace = lerp(pace, min(1, _len), 1 - exp(-_dt * 10));
    if (_len > 0.01)
    {
        _vx /= _len; _vy /= _len;
        var _x0 = px, _y0 = py, _step = 1.7 * pace * _dt;
        if (stands(px + _vx * _step, py)) px += _vx * _step;
        if (stands(px, py + _vy * _step)) py += _vy * _step;
        walked += point_distance(_x0, _y0, px, py);
        turn -= angle_difference(turn, darctan2(-_vx, _vy)) * (1 - exp(-_dt * 12));
        if (goal != undefined && px == _x0 && py == _y0) goal = undefined;
    }
    near = -1;
    if (px < 5.5 && py > 3.9) for (_i = 0; _i < array_length(A.machines); _i++) if (abs(A.machines[_i].x - px) < 0.5 && A.machines[_i].core > 0 && (_i != A.prize.index || A.prize.unlocked)) near = _i;
    if (near >= 0 && playing < 0 && !global.lr_autotest)
    {
        var _press = keyboard_check_pressed(ord("E")) || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || (_bits >> LibretroJoypad.A & 1);
        if (_pad >= 0) _press = _press || gamepad_button_check_pressed(_pad, gp_face1);
        if (_press) enter(near);
    }
}
else if (keyboard_check_pressed(vk_escape) || (_pad >= 0 && gamepad_button_check_pressed(_pad, gp_stickr))) leave();
seated = clamp(seated + ((playing >= 0) ? _dt / 0.7 : -_dt / 0.5), 0, 1);

// ---- the machines: they all run as far as this computer can; the one being played gets the controls ------------------
var _from = get_timer(), _room = (px < 6.2) ? 7000 : 3000, _order = [];
for (_i = 0; _i < ready; _i++) array_push(_order, _i);
array_sort(_order, function(_p, _q) { return abs(A.machines[_p].x - px) - abs(A.machines[_q].x - px); });
if (playing >= 0)
{
    _m = A.machines[playing];
    if (global.lr_autotest) libretro_input_set_joypad(_m.core, 0, test_time mod 150 < 8 ? (1 << LibretroJoypad.Start) : 0);
    else if (seated > 0.6) lr_send_controls(_m.core);
    if (seated > 0.6 && !global.lr_autotest)
    {
        // where the mouse, a finger or the right stick points on the glass (the camera sits 0.66 m before it)
        if (_m.game[$ "aim"] == true)
        {
            var _th = dtan(43 / 2) * 0.66, _hx = (device_mouse_x_to_gui(0) / display_get_gui_width() * 2 - 1) * _th * display_get_gui_width() / display_get_gui_height() / (_m.metres[0] / 2), _hy = (device_mouse_y_to_gui(0) / display_get_gui_height() * 2 - 1) * _th / (_m.metres[1] / 2);
            if (_pad >= 0 && point_distance(0, 0, gamepad_axis_value(_pad, gp_axisrh), gamepad_axis_value(_pad, gp_axisrv)) > 0.3) { _hx = gamepad_axis_value(_pad, gp_axisrh) * 0.8; _hy = gamepad_axis_value(_pad, gp_axisrv) * 0.8; }
            libretro_input_set_pointer(_m.core, 0, 0, clamp(_hx, -1, 1), clamp(_hy, -1, 1), device_mouse_check_button(0, mb_left));
        }
        // the second player
        if (_m.game.bot == "paint")
        {
            var _two = (keyboard_check(ord("W")) << LibretroJoypad.Up) | (keyboard_check(ord("S")) << LibretroJoypad.Down) | (keyboard_check(ord("A")) << LibretroJoypad.Left) | (keyboard_check(ord("D")) << LibretroJoypad.Right);
            for (_i = 0; _i < gamepad_get_device_count(); _i++) if (_i != _pad && gamepad_is_connected(_i)) _two |= libretro_joypad_from_gamepad(_i);
            libretro_input_set_joypad(_m.core, 1, _two);
        }
    }
    _m.bits = libretro_joypad_from_keyboard() | libretro_joypad_from_gamepad(_pad) | _bits;
    // save, load, rewind, slow, fast: with a key or a finger
    var _tool = "", _once = "";
    if (seated > 0.6 && !global.lr_autotest) for (_i = 0; _i < array_length(tools); _i++)
    {
        if (!tool_works(_i)) continue;
        var _at = tool_at(_i), _on = keyboard_check(ord(tools[_i][1])), _new = keyboard_check_pressed(ord(tools[_i][1]));
        for (var _d = 0; _d < 5; _d++) if (point_in_rectangle(device_mouse_x_to_gui(_d), device_mouse_y_to_gui(_d), _at[0], _at[1], _at[0] + _at[2], _at[1] + _at[3]))
        {
            _on = _on || device_mouse_check_button(_d, mb_left); _new = _new || device_mouse_check_button_pressed(_d, mb_left);
        }
        if (_i < 2) { if (_new) _once = tools[_i][0]; }
        else if (_on) _tool = tools[_i][0];
    }
    if (_once == "save") { if (kept >= 0) buffer_delete(kept); kept = libretro_state_save_new(_m.core); }
    if (_once == "load" && kept >= 0) libretro_state_load(_m.core, kept, 0, buffer_get_size(kept));
    if (_tool != tool) libretro_set_speed(_m.core, (_tool == "slow") ? 0.25 : ((_tool == "fast") ? 4 : 1));
    tool = _tool;
    if (tool == "rewind") back(_m.core);
    else
    {
        libretro_update(_m.core, delta_time / 1000000);
        var _state = tool_works(2) ? libretro_state_save_new(_m.core) : -1;
        if (_state >= 0) array_push(history, _state);
        if (array_length(history) > 900) { buffer_delete(history[0]); array_delete(history, 0, 1); }
    }
}
for (_i = 0; _i < array_length(_order); _i++)
{
    _m = A.machines[_order[_i]];
    if (_m.core <= 0) continue;
    // the machine that opens the door goes first when nobody plays; those far away wait when there is no time left
    if (_order[_i] != playing && (get_timer() - _from < _room || _order[_i] == A.reads)) _m.play(_dt, (_order[_i] == A.reads) ? 4 : 2);
    _m.controls(_dt);
    // in the world the sound comes from the machine; while you play it, from everywhere
    if (_order[_i] == playing) libretro_audio_set_volume(_m.core, 0.9, 0);
    else libretro_audio_set_position(_m.core, _m.x, 0.4 - _m.y, px, -py, 0.85, 2.7, (_order[_i] == A.prize.index && !A.prize.unlocked) ? 0 : ((playing >= 0) ? 0.06 : 0.35), 90);
}
if (rings) A.rings.step(px, py, _dt);
if (test_time > 520 && test_time <= 880) { test_cores += get_timer() - _from; test_steps += delta_time; }
lr_arcade_door(A, _dt);
if (playing < 0) A.prize.take(px, py);
A.prize.step(_dt);

// ---- who we see, and from where -----------------------------------------------------------------------------------------
var _P = A.person, _w = _P.walk(px, py, turn, walked, pace, _S.time), _to;
if (px > 6.55) for (_i = 0; _i < 2; _i++) { _w.feet[_i][2] += 0.055; _w.hands[_i][2] += 0.055; }
if (px > 6.55) _w.at[2] += 0.055;
if (seated > 0 && playing >= 0)
{
    var _k = lr_smooth(0, 0.7, seated);
    _w = _P.mix(_w, _P.sit(A.machines[playing], _S.time, 0.4), _k);
    _w.at[2] += dsin(_k * 180) * 0.09;
}
_P.put(_w);
if (playing >= 0)
{
    _m = A.machines[playing];
    var _e = lr_v_add(_m.middle, _m.way, 0.66);
    if (seated < 0.85) _to = [_m.x - 0.75, _m.y - 1.35, 1.62, _m.x + 0.02, _m.y - 0.35, 1.22, 50];
    else _to = [_e[0], _e[1], _e[2], _m.middle[0], _m.middle[1], _m.middle[2] - 0.01, 43];
}
else if (px > 6.2) _to = [max(6.4, px - 2.3), clamp(py, 2.4, 5.4), 1.95, px + 0.9, py, 0.45, 60];
else _to = [px * 0.96, max(0.25, py - 2.75), 1.72, px + 0.25 * (px > 4), py + 1.1, 1.12, 56];
var _ease = 1 - exp(-_dt * 5);
if ((cam[0] > 6.2) != (_to[0] > 6.2)) _ease = 1;       // through the wall in one step
for (_i = 0; _i < 7; _i++) cam[_i] = lerp(cam[_i], _to[_i], _ease);
_P.show(true);
if (playing >= 0 && point_distance_3d(cam[0], cam[1], cam[2], _P.head_at[0], _P.head_at[1], _P.head_at[2]) < 0.42) _P.show(false);
_S.eye = [cam[0], cam[1], cam[2]]; _S.target = [cam[3], cam[4], cam[5]]; _S.fov = cam[6];
