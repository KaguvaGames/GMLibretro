var _w = display_get_gui_width();
lr_ui_text(_w / 2, 90, "GMLibretro", LR_COL_ACCENT, fa_center, 4);
lr_ui_text(_w / 2, 160, "libretro cores inside a GameMaker game", LR_COL_DIM, fa_center, 1.4);
var _pages = [
    ["Arcade", "A 3D arcade: walk to a machine and play it", rm_lr_arcade],
    ["Player", "One machine with everything: speed, states, options, sound", rm_lr_player],
    ["Self-test", "Every function, checked with a test core", rm_lr_tests],
];
for (var _i = 0; _i < array_length(_pages); _i++)
{
    var _y = 250 + _i * 92;
    if (lr_ui_button(_w / 2 - 300, _y, 600, 72, "") && global.lr_ok) room_goto(_pages[_i][2]);
    lr_ui_text(_w / 2 - 276, _y + 12, _pages[_i][0], LR_COL_TEXT, fa_left, 1.4);
    lr_ui_text(_w / 2 - 276, _y + 42, _pages[_i][1], LR_COL_DIM);
}
var _games = lr_games();
for (var _i = 0; _i < array_length(_games); _i++) lr_ui_text(_w / 2, 560 + _i * 20, _games[_i].credit, LR_COL_DIM, fa_center);
lr_ui_text(_w / 2, 560 + _i * 20, "Game Boy core: SameBoy by Lior Halphon (MIT)", LR_COL_DIM, fa_center);
