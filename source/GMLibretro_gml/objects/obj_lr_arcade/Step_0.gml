var _dt = min(delta_time / 1000000, 0.1);

// ---- autotest: a scripted visit ----------------------------------------------------------------------------------
if (global.lr_autotest)
{
    test_time++;
    if (test_time == 100) screen_save("gmlibretro_autotest_arcade_room.png");
    if (test_time == 120) { px = -1.5; py = 1.6; look = 92; }
    if (test_time == 130) enter(0);
    if (test_time mod 100 == 0 && test_time > 200 && test_time < 500) screen_save($"gmlibretro_autotest_arcade_{test_time}.png");
    // saving a screenshot stops the game longer than the sound that is ready: from here there are none
    if (test_time == 520 && machines[0].core > 0) test_underruns = libretro_audio_get_info(machines[0].core).underruns;
    if (test_time > 520 && delta_time > 50000) test_hitches++;
    if (test_time mod 60 == 0 && test_time < 880 && machines[0].core > 0)
    {
        var _w = libretro_audio_get_info(machines[0].core);
        test_waiting += $" {string_format(_w.buffered_ms, 0, 0)}" + (_w.underruns > 0 ? $"({_w.underruns})" : "");
    }
    if (test_time == 880)
    {
        var _a = machines[0], _b = machines[1], _c = machines[2];
        var _all = _a.core > 0 && _b.core > 0 && _c.core > 0;
        global.lr_autotest_check("arcade: three machines run", _all, $"{_a.core} {_b.core} {_c.core}");
        if (_all)
        {
            var _ia = libretro_video_get_info(_a.core), _ib = libretro_video_get_info(_b.core);
            global.lr_autotest_check("arcade: SameBoy twice, two games at once", _ia.frames_run > 600 && _ib.frames_run > 600 && libretro_video_hash(_a.core) != libretro_video_hash(_b.core),
                $"{_ia.frames_run} and {_ib.frames_run} frames");
            global.lr_autotest_check("arcade: pictures on their surfaces", surface_exists(_a.picture) && surface_get_width(_a.picture) == 160 && surface_exists(_c.picture));
            var _s = libretro_audio_get_info(_a.core);
            global.lr_autotest_check("arcade: sound plays on the device", _s.device_rate == 48000 && _s.consumed > _s.sample_rate * 5, $"{_s.consumed} samples of {_s.sample_rate} Hz, {_s.buffered_ms} ms waiting");
            var _sound = $"ran empty {_s.underruns - test_underruns} times in 360 steps, {test_hitches} steps longer than 50 ms, dropped {_s.dropped}; ms waiting each second:{test_waiting}";
            // a machine that can't run the demo at speed says nothing about the sound: not counted as a pass
            if (test_hitches > 10) global.lr_autotest_log("SKIPPED arcade: steady sound, this machine is too slow to tell  (" + _sound + ")");
            else global.lr_autotest_check("arcade: steady sound", _s.underruns - test_underruns <= test_hitches && _s.dropped < _s.sample_rate, _sound);
        }
    }
}

// ---- walking -------------------------------------------------------------------------------------------------------
if (playing < 0)
{
    var _walk = (keyboard_check(ord("W")) || keyboard_check(vk_up)) - (keyboard_check(ord("S")) || keyboard_check(vk_down));
    var _side = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _turn = keyboard_check(vk_left) - keyboard_check(vk_right);
    var _pad = lr_pad();
    if (_pad >= 0)
    {
        var _ax = gamepad_axis_value(_pad, gp_axislh), _ay = gamepad_axis_value(_pad, gp_axislv), _ar = gamepad_axis_value(_pad, gp_axisrh);
        if (abs(_ay) > 0.2) _walk -= _ay;
        if (abs(_ax) > 0.2) _side += _ax;
        if (abs(_ar) > 0.2) _turn -= _ar;
    }
    // drag to look around; on a phone the pad walks
    if (mouse_check_button_pressed(mb_left)) { drag_x = window_mouse_get_x(); drag_y = window_mouse_get_y(); }
    var _bits = lr_touch_bits();
    _walk += (_bits >> LibretroJoypad.Up & 1) - (_bits >> LibretroJoypad.Down & 1);
    _turn += (_bits >> LibretroJoypad.Left & 1) - (_bits >> LibretroJoypad.Right & 1);
    if (mouse_check_button(mb_left) && _bits == 0)
    {
        look += (window_mouse_get_x() - drag_x) * 0.2;
        pitch = clamp(pitch + (window_mouse_get_y() - drag_y) * 0.15, -50, 40);
        drag_x = window_mouse_get_x(); drag_y = window_mouse_get_y();
    }
    look += _turn * 110 * _dt;
    var _speed = 2.6 * _dt;
    px += lengthdir_x(clamp(_walk, -1, 1) * _speed, look) + lengthdir_x(clamp(_side, -1, 1) * _speed, look - 90);
    py += lengthdir_y(clamp(_walk, -1, 1) * _speed, look) + lengthdir_y(clamp(_side, -1, 1) * _speed, look - 90);
    px = clamp(px, room_x1 + 0.4, room_x2 - 0.4);
    py = clamp(py, room_y1 + 1.5, room_y2 - 0.4);

    near = -1;
    for (var _i = 0; _i < array_length(machines); _i++)
    {
        var _m = machines[_i];
        if (_m.core > 0 && point_distance(px, py, _m.x, _m.y + 1) < 0.85) near = _i;
    }
    if (near >= 0 && !global.lr_autotest)
    {
        var _press = keyboard_check_pressed(ord("E")) || keyboard_check_pressed(vk_enter) || (_bits >> LibretroJoypad.A & 1);
        if (_pad >= 0) _press = _press || gamepad_button_check_pressed(_pad, gp_face1);
        if (_press) enter(near);
    }
}
else if (keyboard_check_pressed(vk_escape) || (lr_pad() >= 0 && gamepad_button_check_pressed(lr_pad(), gp_stickr))) leave();

// ---- the machines: they all run, the one being played gets the controls ---------------------------------------------
for (var _i = 0; _i < array_length(machines); _i++)
{
    var _m = machines[_i];
    if (_m.core <= 0) continue;
    if (_i == playing)
    {
        if (global.lr_autotest) libretro_input_set_joypad(_m.core, 0, test_time mod 150 < 8 ? (1 << LibretroJoypad.Start) : 0);
        else if (point_distance(cam[0], cam[1], _m.x, _m.y + 1) < 0.5) lr_send_controls(_m.core);
    }
    libretro_update(_m.core, delta_time / 1000000);
    // in the world the sound comes from the machine; while you play it, from everywhere
    if (_i == playing) libretro_audio_set_volume(_m.core, 0.9, 0);
    else libretro_audio_set_position(_m.core, _m.x, _m.y, px, py, 0.8, 5, (playing >= 0 ? 0.12 : 0.6) * (_i == 2 ? 0.25 : 1), look);
}

// ---- camera ------------------------------------------------------------------------------------------------------------
var _to;
if (playing >= 0)
{
    // straight before the tilted screen (its middle: y 0.06, z -1.35; it looks along (0.976, -0.217) in y, z)
    var _m = machines[playing], _d = 0.62;
    _to = [_m.x, _m.y + 0.06 + 0.976 * _d, -1.35 - 0.217 * _d, _m.x, _m.y + 0.06, -1.35];
}
else
{
    var _c = dcos(pitch);
    _to = [px, py, -1.6, px + lengthdir_x(_c, look), py + lengthdir_y(_c, look), -1.6 - dsin(pitch)];
}
var _ease = 1 - exp(-_dt * ((playing >= 0 || point_distance(cam[0], cam[1], px, py) > 0.3) ? 6 : 30));
for (var _i = 0; _i < 6; _i++) cam[_i] = lerp(cam[_i], _to[_i], _ease);
