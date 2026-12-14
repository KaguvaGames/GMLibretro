if (late > 0 && --late == 0)
{
    var _more = lr_run_late_checks();
    for (var _i = 0; _i < array_length(_more); _i++) array_push(results, _more[_i]);
}
if (mouse_wheel_down()) scroll = min(scroll + 3, max(0, array_length(results) - 26));
if (mouse_wheel_up()) scroll = max(scroll - 3, 0);
if (late == 0 && keyboard_check_pressed(ord("R"))) event_perform(ev_create, 0);
