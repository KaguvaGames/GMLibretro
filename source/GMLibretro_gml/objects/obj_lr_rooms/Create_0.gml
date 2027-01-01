/// Rooms: five uses for a core's picture, sound and buttons (scr_lr_rooms). A bot plays until you press something.
// Films and pictures of them: GMLIBRETRO_SHOW=handheld,... and GMLIBRETRO_STILLS=handheld,2;... (as in obj_lr_arcade)
// GMLIBRETRO_SOUND=1 with GMLIBRETRO_SHOW: only the WAV file, no pictures
E = undefined; index = -1; time = 0; picture = -1; human = false; idle = 0; close = 0; look_near = undefined;
show_list = []; stills = []; show_frame = 0; sound_only = (environment_get_variable("GMLIBRETRO_SOUND") != "");
if (global.lr_show != "")
{
    var _t = environment_get_variable("GMLIBRETRO_STILLS");
    if (_t != "") { stills = array_map(string_split(_t, ";"), function(_s) { var _p = string_split(_s, ","); return [_p[0], real(_p[1])]; }); show_list = [stills[0][0]]; }
    else show_list = string_split(environment_get_variable("GMLIBRETRO_SHOW"), ",");
}
leave = function()
{
    if (E == undefined) return;
    for (var _i = 0; _i < array_length(E.machines); _i++) E.machines[_i].clean();
    E.stage.clean();
    if (surface_exists(E.paper)) surface_free(E.paper);
    if (E[$ "sound"] != undefined) buffer_delete(E.sound);
    E = undefined;
};
enter = function(_i)
{
    leave();
    index = _i; time = 0; human = false; close = 0; show_frame = 0;
    var _r = lr_rooms()[_i];
    E = _r.make();
    E.paper = surface_create(4, 4); E.stage.paper = E.paper;
    E.hear = E[$ "film_hear"] ?? (E[$ "now"] ?? 0); E.film = (array_length(show_list) > 0);
    if (E.film) for (var _k = 0; _k < array_length(E.machines); _k++)
    {
        E.machines[_k].sound_mode = (_k == E.hear || _r.key == "light") ? LibretroAudioMode.Buffer : LibretroAudioMode.Off;
        libretro_audio_set_mode(E.machines[_k].core, E.machines[_k].sound_mode);
        lr_show_drain(E.machines[_k].core);
    }
    else for (var _k = 0; _k < array_length(E.machines); _k++) if (_k != E.hear) { E.machines[_k].sound_mode = LibretroAudioMode.Off; libretro_audio_set_mode(E.machines[_k].core, LibretroAudioMode.Off); }
    E.sound = buffer_create(1 << 20, buffer_fixed, 1); E.sound_long = 44; E.sound_pictures = 0;
};
find = function(_key) { var _r = lr_rooms(); for (var _i = 0; _i < array_length(_r); _i++) if (_r[_i].key == _key) return _i; return 0; };
/// Which machine the keys play
played = function() { return E.machines[E[$ "now"] ?? 0]; };
enter((array_length(show_list) > 0) ? find(show_list[0]) : 0);
