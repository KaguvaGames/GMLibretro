/// The arcade: machines in a 3D room, each running its own core all the time. Walk up to one and play.

room_x1 = -5; room_y1 = 0; room_x2 = 5; room_y2 = 7;
machines = [];
var _games = lr_games();
var _used = []; // iOS loads a library once: the second machine with a core uses a copy of it, "sameboy2" (build_ios_cores.sh)
for (var _i = 0; _i < array_length(_games); _i++)
{
    var _g = _games[_i];
    var _core = _g.core;
    if (os_type == os_ios && array_contains(_used, _core)) _core += "2";
    array_push(_used, _g.core);
    array_push(machines, {
        game: _g, x: (_i - 1) * 1.7, y: 0.55, trim: _g.trim,
        core: lr_start(libretro_core_file_name(_core), _g.file),
        picture: -1, sign_surface: -1,
        body: lr_make_cabinet(_g.body, _g.trim),
    });
}
for (var _i = 0; _i < array_length(machines); _i++) if (machines[_i].core > 0) libretro_save_ram_load(machines[_i].core, $"libretro/saves/{machines[_i].game.title}.sav");
room_model = lr_make_room(room_x1, room_y1, room_x2, room_y2, machines);
screen_model = lr_make_screen();
sign_model = lr_make_sign();

// the player's eyes
px = 0; py = 5; look = 90; pitch = -6;  // look: 90 = towards the machines (as a direction in a room)
// the camera follows them, or sits before a screen
cam = [px, py, -1.6, px, py - 1, -1.6];
near = -1;          // the machine the player can use
playing = -1;
camera3d = camera_create();
drag_x = 0; drag_y = 0;
test_time = 0;
test_waiting = "";
test_underruns = 0;
test_hitches = 0;

enter = function(_i)
{
    playing = _i;
    if (machines[_i].core > 0) libretro_input_clear(machines[_i].core);
};
leave = function()
{
    if (playing < 0) return;
    var _m = machines[playing];
    if (_m.core > 0)
    {
        libretro_input_clear(_m.core);
        libretro_save_ram_save(_m.core, $"libretro/saves/{_m.game.title}.sav");
    }
    playing = -1;
};
