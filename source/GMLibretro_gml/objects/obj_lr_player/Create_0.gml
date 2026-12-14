/// One machine and every function at hand. "Open..." takes any core and game from this computer.

core = -1;
picture = -1;
title = "";
help = "";
queue = undefined;      // LibretroAudioQueue when the sound goes through GameMaker's audio
emitter = audio_emitter_create();
sound = LibretroAudioMode.Speaker;
speeds = [0, 0.5, 1, 2, 4];
speed_index = 2;
option_scroll = 0;
option_list = [];
state_text = "";
test_time = 0;

/// Reads the options again (after a change some appear or go)
read_options = function()
{
    option_list = [];
    for (var _i = 0; _i < libretro_option_count(core); _i++)
    {
        var _o = libretro_option_get(core, _i);
        if (_o.visible) array_push(option_list, _o);
    }
};

/// LibretroAudioMode: Speaker = GMLibretro's own output, Buffer = GameMaker's audio
set_sound = function(_mode)
{
    sound = _mode;
    if (queue != undefined) queue.free();
    queue = undefined;
    if (_mode == LibretroAudioMode.Buffer) queue = new LibretroAudioQueue(core, emitter);
    else libretro_audio_set_mode(core, _mode);
};

close_core = function()
{
    if (queue != undefined) queue.free();
    queue = undefined;
    if (core > 0)
    {
        libretro_save_ram_save(core, $"libretro/saves/{title}.sav");
        libretro_core_unload(core);
    }
    core = -1;
};

open_core = function(_core_file, _game_file, _title, _help)
{
    close_core();
    global.lr_last_message = "";
    core = lr_start(_core_file, _game_file);
    title = _title;
    help = _help;
    state_text = "";
    if (core <= 0) return;
    libretro_save_ram_load(core, $"libretro/saves/{title}.sav");
    libretro_set_speed(core, speeds[speed_index]);
    set_sound(sound);
    option_scroll = 0;
    read_options();
};

open_game = function(_i)
{
    var _g = lr_games()[_i];
    open_core(libretro_core_file_name(_g.core), _g.file, _g.title, _g.help);
};
open_game(0);
