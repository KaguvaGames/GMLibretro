if (core <= 0) exit;
if (global.lr_autotest)
{
    test_time++;
    libretro_input_set_joypad(core, 0, test_time mod 150 < 8 ? (1 << LibretroJoypad.Start) : 0);
    if (test_time == 5) set_sound(LibretroAudioMode.Buffer);
    if (test_time == 380)
    {
        global.lr_autotest_check("player: the buffers come back", queue.waiting < queue.most * 3, queue.waiting);
        var _n = libretro_state_save_file(core, "gmlibretro_autotest_gb.state");
        global.lr_autotest_check("player: state file", _n > 8192 && libretro_state_load_file(core, "gmlibretro_autotest_gb.state") == 0, $"{_n} bytes");
    }
}
else lr_send_controls(core);
libretro_update(core, delta_time / 1000000);
if (queue != undefined) queue.update();
// after update(), which starts the sound again when a step was longer than the sound that was ready
if (global.lr_autotest && test_time == 380)
    global.lr_autotest_check("player: sound through GameMaker's audio", queue.played > 120 && audio_is_playing(queue.voice), $"GameMaker played {queue.played} buffers, {queue.waiting} waiting, dropped {libretro_audio_get_info(core).dropped}");
if (keyboard_check_pressed(vk_f5)) lr_check(libretro_state_save_file(core, $"libretro/saves/{title}.state"), "save state");
if (keyboard_check_pressed(vk_f8)) lr_check(libretro_state_load_file(core, $"libretro/saves/{title}.state"), "load state");
