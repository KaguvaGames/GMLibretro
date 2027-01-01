var _w = display_get_gui_width();
lr_ui_text(_w / 2, 90, "GMLibretro", LR_COL_ACCENT, fa_center, 4);
lr_ui_text(_w / 2, 160, "libretro cores inside a GameMaker game", LR_COL_DIM, fa_center, 1.4);
var _pages = [
    ["Arcade", "A 3D arcade: walk to a machine and play it", rm_lr_arcade],
    ["Rooms", "A handheld, a console, two players, a wall of screens, a picture as light", rm_lr_rooms],
    ["Player", "One machine with everything: speed, states, options, sound", rm_lr_player],
    ["Self-test", "Every function, checked with a test core", rm_lr_tests],
];
for (var _i = 0; _i < array_length(_pages); _i++)
{
    var _y = 226 + _i * 82;
    if (lr_ui_button(_w / 2 - 300, _y, 600, 72, "") && global.lr_ok) room_goto(_pages[_i][2]);
    lr_ui_text(_w / 2 - 276, _y + 12, _pages[_i][0], LR_COL_TEXT, fa_left, 1.4);
    lr_ui_text(_w / 2 - 276, _y + 42, _pages[_i][1], LR_COL_DIM);
}
var _credits = [], _arcade = lr_arcade_games(), _games = lr_games();
if (file_exists(libretro_core_file_name("tic80"))) array_push(_credits, _arcade.panda.credit + "     " + _arcade.nib.credit, _arcade.tobu.credit, _arcade.paint.credit + "     " + _arcade.train.credit);
else for (var _i = 0; _i < array_length(_games); _i++) array_push(_credits, _games[_i].credit);
array_push(_credits, "Cores: SameBoy by Lior Halphon (MIT), TIC-80 by Vadim Grigoruk (MIT)");
for (var _i = 0; _i < array_length(_credits); _i++) lr_ui_text(_w / 2, 566 + _i * 22, _credits[_i], LR_COL_DIM, fa_center);
