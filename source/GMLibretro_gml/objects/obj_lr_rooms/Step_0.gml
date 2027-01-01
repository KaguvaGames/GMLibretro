if (array_length(show_list) > 0 || E == undefined) exit;     // films: see Draw
var _dt = min(delta_time / 1000000, 0.1), _i, _all = lr_rooms(), _n = array_length(_all);
if (global.lr_autotest)
{
    // each room for a moment
    test_time = (variable_instance_exists(id, "test_time") ? test_time : 0) + 1;
    if (test_time mod 110 == 50) { human = true; idle = 0; }     // the second half as if somebody plays
    if (test_time mod 110 == 100)
    {
        var _ok = true;
        for (_i = 0; _i < array_length(E.machines); _i++) _ok = _ok && E.machines[_i].core > 0 && surface_exists(E.machines[_i].picture);
        _ok = _ok && time > 0.5;
        global.lr_autotest_check("rooms: " + _all[index].title, _ok && surface_exists(picture), $"{array_length(E.machines)} cores");
        screen_save($"gmlibretro_autotest_rooms_{_all[index].key}.png");
        if (index < _n - 1) { enter(index + 1); exit; }
    }
}
for (_i = 0; _i < _n; _i++) if (keyboard_check_pressed(ord("1") + _i)) { enter(_i); exit; }
time += _dt; E.stage.time += _dt;
// the player's buttons; a bot goes on when nobody has pressed anything for a while
var _bits = libretro_joypad_from_keyboard() | libretro_joypad_from_gamepad(lr_pad()) | lr_touch_bits(), _bits2 = 0, _m = played();
if (_all[index].key == "light") _m.halted = false;
if (_all[index].key == "two")
{
    _bits2 = (keyboard_check(ord("W")) << LibretroJoypad.Up) | (keyboard_check(ord("S")) << LibretroJoypad.Down) | (keyboard_check(ord("A")) << LibretroJoypad.Left) | (keyboard_check(ord("D")) << LibretroJoypad.Right);
    var _pads = 0;
    for (_i = 0; _i < gamepad_get_device_count(); _i++) if (gamepad_is_connected(_i)) { _pads++; if (_pads == 2) _bits2 |= libretro_joypad_from_gamepad(_i); }
    if (_bits2 != 0 && lr_pad() < 0 && !keyboard_check(vk_left) && !keyboard_check(vk_right) && !keyboard_check(vk_up) && !keyboard_check(vk_down)) _bits = 0;
}
if (E[$ "now"] != undefined && keyboard_check_pressed(vk_space)) { E.now = (E.now + 1) mod array_length(E.machines); _bits = 0; _m = played(); for (_i = 0; _i < array_length(E.machines); _i++) { E.machines[_i].sound_mode = (_i == E.now) ? LibretroAudioMode.Speaker : LibretroAudioMode.Off; libretro_audio_set_mode(E.machines[_i].core, E.machines[_i].sound_mode); } human = false; }
else if (_bits != 0 || _bits2 != 0) { human = true; idle = 0; }
else { idle += _dt; if (human && idle > 12) { human = false; _m.skip(0); } }
var _from = get_timer();
for (_i = 0; _i < array_length(E.machines); _i++)
{
    if (human && E.machines[_i] == _m && !_m.halted)
    {
        _m.bits = _bits; _m.bits2 = _bits2;
        libretro_input_set_joypad(_m.core, 0, _bits); libretro_input_set_joypad(_m.core, 1, _bits2);
        libretro_update(_m.core, _dt);
    }
    else if (_i == 0 || get_timer() - _from < 9000) E.machines[_i].play(_dt, 2);
    E.machines[_i].look(_dt);
}
_all[index].step(E, time, _dt);
