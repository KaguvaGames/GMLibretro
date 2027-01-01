/// The arcade at night: a row of machines in a 3D room, each running its own core all the time. Walk up to one, sit
/// down and play. One of them opens a door: the number over it is read from the old game's memory (lr_arcade_door).

// films and pictures, for whoever makes them (scr_lr_show): GMLIBRETRO_SHOW=film, or GMLIBRETRO_STILLS=shot,second;...
show_list = []; show_frame = 0; show_big = 2; show_wide = 1920; show_high = 1080; show_every = 1;
stills = [];
var _kind = "";
if (global.lr_show != "")
{
    var _t = environment_get_variable("GMLIBRETRO_STILLS");
    if (_t != "") { show_big = 1.5; stills = array_map(string_split(_t, ";"), function(_s) { var _p = string_split(_s, ","); return [_p[0], real(_p[1])]; }); show_list = [stills[0][0]]; }
    else show_list = string_split(environment_get_variable("GMLIBRETRO_SHOW"), ",");
    if (environment_get_variable("GMLIBRETRO_DRAFT") != "") { show_big = 1; show_wide = 960; show_high = 540; show_every = 2; }
    var _shot = struct_get(lr_shots(), show_list[0]);
    if (struct_exists(_shot, "kind")) _kind = _shot.kind;   // (?? after two accessors crashes the compiler)
}
A = lr_arcade_make(_kind);
A.living = undefined;
ready = 0;              // machines that have run past their first pictures (one more in each step)
picture = -1;

// who walks
px = -0.6; py = 3.2; turn = 0; walked = 0; pace = 0;
light = (environment_get_variable("GMLIBRETRO_LIGHT") == "1");     // L or the button: a smaller picture without haze and mirrors, for slow graphics cards
goal = undefined;       // where a tap sends them: [x, y, machine or -1]
playing = -1; near = -1; seated = 0;    // 0 on their feet .. 1 on the stool
cam = [-0.6, 0.6, 1.7, -0.4, 5.0, 1.15, 56];
test_core = 0; test_time = 0; test_waiting = ""; test_underruns = 0; test_hitches = 0; test_cores = 0; test_steps = 0;
if (global.lr_autotest) test_core = lr_start(libretro_core_file_name("testcore"), "games/test.gmt");

// While you play: a state to come back to, and a state of every step of the last seconds, for rewinding
kept = -1; history = []; tool = "";
tools = [["save", "1", "Save"], ["load", "2", "Load"], ["rewind", "R", "Rewind"], ["slow", "C", "Slow"], ["fast", "V", "Fast"]];    // the last three while held
forget = function()
{
    if (kept >= 0) buffer_delete(kept);
    for (var _i = 0; _i < array_length(history); _i++) buffer_delete(history[_i]);
    kept = -1; history = []; tool = "";
};
/// One step back. False when there is nothing left
back = function(_core)
{
    if (array_length(history) == 0) return false;
    var _b = array_pop(history);
    libretro_state_load(_core, _b, 0, buffer_get_size(_b));
    libretro_run(_core, 1);         // a state has no picture: the core draws it
    buffer_delete(_b);
    return true;
};
/// Where button _i of the tools is: [x, y, w, h]
tool_at = function(_i) { return [16, 78 + _i * 50, 104, 42]; };
/// TIC-80 has no whole save states (its states only hold the game's save area): no saving, loading and rewinding there
tool_works = function(_i) { return _i > 2 || playing < 0 || A.machines[playing].game.core != "tic80"; };
rings = false;          // K: rings on the floor, as wide and bright as each machine sounds here

enter = function(_i)
{
    var _m = A.machines[_i];
    if (_m.core <= 0 || (_i == A.prize.index && !A.prize.unlocked)) return;
    playing = _i; goal = undefined;
    _m.human = true;
    libretro_input_clear(_m.core);
};
leave = function()
{
    if (playing < 0) return;
    var _m = A.machines[playing];
    libretro_input_clear(_m.core);
    _m.human = false;
    libretro_set_speed(_m.core, 1);
    forget();
    _m.skip(0);         // its bot plays again
    px = _m.x + 0.02; py = _m.y - _m.seat - 0.35; turn = 0;
    playing = -1;
};
/// Where they may stand
stands = function(_x, _y)
{
    if (_x > 6.45) return _x < 10.25 && _y > 1.5 && _y < 6.4;
    if (_x > 5.55) return A.opened > 0.7 && _y > 3.55 && _y < 4.35;
    if (A.blocks != undefined && abs(_x - A.blocks.x) < 1.55 && abs(_y - A.blocks.y) < 0.98) return false;
    return _x > -5.6 && _y > 0.5 && _y < 4.72;
};
if (array_length(show_list) > 0) while (ready < array_length(A.machines)) A.machines[ready++].boot();
if (array_length(show_list) > 0) lr_show_begin(A, show_list[0]);
