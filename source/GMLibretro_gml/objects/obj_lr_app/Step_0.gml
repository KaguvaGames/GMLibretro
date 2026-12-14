if (global.lr_toast_time > 0) global.lr_toast_time -= delta_time / 1000000;

if (keyboard_check_pressed(vk_escape) && !(instance_exists(obj_lr_arcade) && obj_lr_arcade.playing >= 0))
{
    if (room != rm_lr_menu) room_goto(rm_lr_menu);
    else game_end();
}

if (!autotest) exit;
if (global.lr_ok && autotest_late > 0 && --autotest_late == 0)
{
    var _res = lr_run_late_checks();
    for (var _i = 0; _i < array_length(_res); _i++) global.lr_autotest_check(_res[_i].name, _res[_i].pass, _res[_i].detail);
    global.lr_autotest_log($"self-test done, {autotest_passed} ok and {autotest_failed} not; the pages are next");
}
if (--autotest_timer <= 0)
{
    if (autotest_index >= 0)
    {
        screen_save("gmlibretro_autotest_" + room_get_name(room) + ".png");
        global.lr_autotest_log($"page {room_get_name(room)}: footer='{global.lr_last_message}'");
        global.lr_last_message = "";
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = autotest_frames[autotest_index];
    }
    else
    {
        global.lr_autotest_log(autotest_failed == 0 ? $"done RESULT=PASS ({autotest_passed} checks)" : $"done RESULT=FAIL ({autotest_failed} of {autotest_passed + autotest_failed} failed)");
        game_end();
    }
}
