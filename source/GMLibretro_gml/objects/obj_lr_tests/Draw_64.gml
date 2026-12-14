lr_draw_header("Self-test", "Every check of scr_lr_demo_checks (failures first). R runs it again, the wheel scrolls.");
var _list = [], _passed = 0;
for (var _i = 0; _i < array_length(results); _i++) if (!results[_i].pass) array_push(_list, results[_i]);
for (var _i = 0; _i < array_length(results); _i++) if (results[_i].pass) { array_push(_list, results[_i]); _passed++; }
lr_ui_text(24, 62, string(_passed) + " / " + string(array_length(results)) + " passed", _passed == array_length(results) ? LR_COL_OK : LR_COL_BAD);

var _col_w = 616, _per_col = 26;
for (var _i = scroll; _i < min(array_length(_list), scroll + _per_col * 2); _i++)
{
    var _k = _i - scroll;
    var _x = 24 + (_k div _per_col) * (_col_w + 16);
    var _y = 90 + (_k mod _per_col) * 22;
    var _c = _list[_i];
    lr_ui_text(_x, _y, _c.pass ? "PASS" : "FAIL", _c.pass ? LR_COL_OK : LR_COL_BAD);
    lr_ui_text(_x + 56, _y, string_copy(string_replace_all(_c.name + "   " + _c.detail, "\n", " "), 1, 54), _c.pass ? LR_COL_TEXT : LR_COL_BAD);
}
