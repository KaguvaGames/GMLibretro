/// GMLibretro demo app: shared state, footer, events of the cores, autotest. Persistent: lives across every demo room.

global.lr_last_message = "";
global.lr_events = [];      // LibretroEvents received (the newest 200)
global.lr_toast = "";
global.lr_toast_time = 0;
global.lr_test_core = 0;
global.lr_ok = (extension_exists("GMLibretro") && libretro_get_version() != undefined);
window_set_caption("GMLibretro demo");
if (global.lr_ok)
{
    show_debug_message("[GMLibretro demo] " + libretro_get_version());
    libretro_set_event_callback(function(_event)
    {
        array_push(global.lr_events, _event);
        if (array_length(global.lr_events) > 200) array_delete(global.lr_events, 0, 1);
        switch (_event.type)
        {
            case LibretroEventType.Log: show_debug_message($"[core {_event.core}] {_event.text}"); break;
            case LibretroEventType.Message:
                global.lr_toast = _event.text;
                global.lr_toast_time = _event.value / 1000;
                break;
        }
    });
}
else global.lr_last_message = "GMLibretro is not available on this platform";

// Unattended run (CI / test machines): GMLIBRETRO_AUTOTEST=1 (or the command-line argument -autotest) runs the
// self-test, visits every page (each page runs its own scripted check), saves screenshots to the save folder, writes
// gmlibretro_autotest_log.txt there and quits.
autotest = environment_get_variable("GMLIBRETRO_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
if (file_exists("gmlibretro_run_autotest.txt")) autotest = true; // an included file of test builds for phones (tools/windows/lr_android.ps1)
autotest_rooms = [rm_lr_arcade, rm_lr_rooms, rm_lr_player, rm_lr_tests];
autotest_frames = [960, 560, 560, 60];
autotest_index = -1;
autotest_timer = 30;
autotest_failed = 0;
autotest_passed = 0;
autotest_late = 10;
global.lr_autotest = autotest;
// The autotest plays every sound at volume 0 (the cores still make it, and the mixers still use it up, so the sound
// checks keep their meaning), and films are made without a sound (theirs goes to a WAV file: lr_show_sound)
if (autotest || environment_get_variable("GMLIBRETRO_SHOW") != "" || environment_get_variable("GMLIBRETRO_STILLS") != "")
{
    libretro_audio_set_master_volume(0);
    audio_master_gain(0);
}

/// Appends a line to <save folder>/gmlibretro_autotest_log.txt (show_debug_message does not reach -debugoutput)
global.lr_autotest_log = function(_line)
{
    show_debug_message("[GMLibretro autotest] " + _line);
    var _f = file_text_open_append("gmlibretro_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

/// A check made by a page during the autotest (counts towards the result)
global.lr_autotest_check = function(_name, _pass, _detail = "")
{
    if (!global.lr_autotest) return;
    if (_pass) obj_lr_app.autotest_passed++;
    else obj_lr_app.autotest_failed++;
    global.lr_autotest_log((_pass ? "PASS " : "FAIL ") + _name + "  (" + string(_detail) + ")");
};

if (autotest)
{
    if (file_exists("gmlibretro_autotest_log.txt")) file_delete("gmlibretro_autotest_log.txt");
    global.lr_autotest_log("start os=" + string(os_type) + " ok=" + string(global.lr_ok) + " " + (global.lr_ok ? libretro_get_version() : global.lr_last_message));
    if (global.lr_ok)
    {
        var _res = lr_run_checks();
        for (var _i = 0; _i < array_length(_res); _i++) global.lr_autotest_check(_res[_i].name, _res[_i].pass, _res[_i].detail);
    }
    else autotest_failed++;
}
global.lr_show = environment_get_variable("GMLIBRETRO_SHOW");   // a film or pictures of a page, for whoever makes them
if (global.lr_show != "" || environment_get_variable("GMLIBRETRO_STILLS") != "") 
{
    global.lr_show += "!";
    exception_unhandled_handler(function(_e)
    {
        var _f = file_text_open_write("gmlibretro_show/error.txt");
        file_text_write_string(_f, _e.longMessage + "\n" + string(_e.stacktrace));
        file_text_close(_f);
        return 1;
    });
    var _first = (environment_get_variable("GMLIBRETRO_STILLS") != "") ? environment_get_variable("GMLIBRETRO_STILLS") : global.lr_show, _rooms = lr_rooms(), _to = rm_lr_arcade;
    for (var _i = 0; _i < array_length(_rooms); _i++) if (string_pos(_rooms[_i].key, _first) == 1) _to = rm_lr_rooms;
    room_goto(_to);
}
