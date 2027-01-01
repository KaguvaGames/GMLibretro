// The arcade itself: which machine runs what, the pictures on the cabinets, and the room.

/// The games of the arcade. bot: whose buttons in games/bots.json play it, run: which of them. shape: 0 and 1, + 2 with a wide picture.
/// score(core): how far the game is, [now, all], read from the console's own memory
function lr_arcade_games() {
    static wide = [["tic80_crop_border", "enabled"], ["tic80_pointer_device", "touchscreen"]];
    static games = {
        tobu: { title: "TOBU TOBU GIRL", core: "sameboy", bot: "tobudx", file: "games/tobudx.gb", help: "Arrows move, Z (B) fly, X (A) dash. Climb: the door opens when you are at the top", credit: "Tobu Tobu Girl Deluxe by Tangram Games, music by potato-tan (CC BY 4.0)",
            score: function(core) { return [libretro_memory_peek(core, LibretroMemory.SystemRam, LR_TOBU_CLIMB) div 2, 56]; } },
        panda: { title: "8 BIT PANDA", core: "tic80", bot: "panda", file: "games/panda.tic", options: wide, help: "Arrows walk, Z (B) jumps, X (A) hits", credit: "8 Bit Panda by Bruno Oliveira (Apache 2.0)" },
        nib: { title: "NIBIRUMAN 2080", core: "tic80", bot: "nib", file: "games/nibiruman.tic", options: wide, aim: true, help: "Arrows fly, the mouse, a finger or the right stick aims, Z (B) or a click shoots", credit: "Nibiruman:2080 by tasogare66 (MIT)" },
        paint: { title: "PAINT DUEL", core: "tic80", bot: "paint", file: "games/paint_duel.tic", options: wide, help: "Arrows roll. Second player: the second gamepad, or W A S D", credit: "Paint Duel by Kaguva (MIT)" },
        train: { title: "NIGHT TRAIN", core: "tic80", bot: "train", file: "games/night_train.tic", options: wide, help: "Arrows steer the train to the lanterns", credit: "Night Train by Kaguva (MIT)" },
    };
    return games;
}
/// One machine's game with its colours
function lr_arcade_game(name, more) {
    var g = {}, from = lr_arcade_games()[$ name];
    struct_foreach(from, method(g, function(k, v) { self[$ k] = v; }));
    struct_foreach(more, method(g, function(k, v) { self[$ k] = v; }));
    g[$ "options"] ??= []; g[$ "tint"] ??= undefined; g[$ "run"] ??= 0; g[$ "boot"] ??= [];
    return g;
}
/// The machines along the wall
function lr_arcade_machines(kind = "") {
    if (kind == "same" || !file_exists(libretro_core_file_name("tic80"))) return lr_arcade_machines_old(kind);
    return [
        lr_arcade_game("nib",   { run: 0, shape: 2, body: #2a1048, trim: #40a0ff, second: #40d8ff, light: 2.4, art: "space" }),
        lr_arcade_game("tobu",  { run: 0, shape: 1, body: #1848b8, trim: #ffd040, second: #ff5a78, light: 2.2, art: "clouds" }),
        lr_arcade_game("panda", { run: 0, shape: 2, body: #14704a, trim: #c8ff50, second: #ffffff, light: 2.2, art: "bamboo" }),
        lr_arcade_game("paint", { run: 0, shape: 3, body: #302448, trim: #ff5a50, second: #ff4f5e, light: 2.4, art: "paint" }),
        lr_arcade_game("panda", { run: 1, shape: 2, body: #d05818, trim: #ff8a28, second: #60c040, light: 2.2, art: "suns" }),
        lr_arcade_game("tobu",  { run: 1, shape: 0, body: #c01848, trim: #ff60c0, second: #ff7090, light: 2.4, art: "waves" }),
        lr_arcade_game("train", { run: 0, shape: 3, body: #142050, trim: #8a70ff, second: #e0405a, light: 2.2, art: "rails" }),
        lr_arcade_game("nib",   { run: 1, shape: 2, body: #101c30, trim: #30ffd0, second: #ff30a0, light: 2.4, art: "space" }),
    ];
}

/// The machines without the TIC-80 core, and eight times the same game for the films about states and speed.
/// boot: buttons to press until the game runs, [frames, buttons]: nobody sees that part. tint: the colours of a picture that has none, from dark to light
function lr_arcade_machines_old(kind = "") {
    static start = 1 << LibretroJoypad.Start, a = 1 << LibretroJoypad.A;
    static tobu = "games/tobu.gb", libbet = "games/libbet.gb";
    static libbet_score = function(core) { return [libretro_memory_peek(core, LibretroMemory.SystemRam, LR_LIBBET_SCORE), max(1, libretro_memory_peek(core, LibretroMemory.SystemRam, LR_LIBBET_TILES))]; };
    var tobu_boot = [], i;
    for (i = 0; i < 34; i++) array_push(tobu_boot, [30, 0], [4, (i mod 4 == 3) ? start : ((i mod 4 == 1 && i > 8) ? a : 0)]);
    var list = [
        { title: "TOBU TOBU GIRL", core: "sameboy", bot: "tobu", file: tobu, boot: tobu_boot, shape: 0, body: #c01848, trim: #ffb020, second: #ff5a78, light: 2.4, art: "clouds", tint: [ #101c50, #e06048, #fff0c0] },
        { title: "LIBBET", core: "sameboy", bot: "libbet", score: libbet_score, file: libbet, boot: [], shape: 1, body: #1848b8, trim: #40e8ff, second: #7a50ff, light: 2.2, art: "tiles", tint: undefined },
        { title: "TOBU TOBU GIRL", core: "sameboy", bot: "tobu", file: tobu, boot: tobu_boot, shape: 0, body: #147050, trim: #b0ff50, second: #20c890, light: 2.2, art: "suns", tint: [ #083028, #30a050, #ecffa0] },
        { title: "LIBBET", core: "sameboy", bot: "libbet", score: libbet_score, file: libbet, boot: [], shape: 0, body: #6a20a8, trim: #ff60e0, second: #ff9030, light: 2.4, art: "waves", tint: undefined },
        { title: "TOBU TOBU GIRL", core: "sameboy", bot: "tobu", file: tobu, boot: tobu_boot, shape: 1, body: #d8d8e4, trim: #ff4048, second: #3868ff, light: 2.0, art: "stripes", tint: [ #2a1050, #e84078, #ffe8a8] },
        { title: "LIBBET", core: "sameboy", bot: "libbet", score: libbet_score, file: libbet, boot: [], shape: 0, body: #c85010, trim: #ffe050, second: #e01838, light: 2.4, art: "clouds", tint: undefined },
        { title: "TOBU TOBU GIRL", core: "sameboy", bot: "tobu", file: tobu, boot: tobu_boot, shape: 0, body: #102038, trim: #30ffd0, second: #2070d0, light: 2.4, art: "waves", tint: [ #06203c, #1c90b8, #d8fff0] },
        { title: "LIBBET", core: "sameboy", bot: "libbet", score: libbet_score, file: libbet, boot: [], shape: 1, body: #a01060, trim: #ffd0f0, second: #ff7030, light: 2.0, art: "suns", tint: undefined },
    ];
    // eight times the same game, for the films about states and speed
    if (kind == "same") for (i = 0; i < 8; i++) { var c = list[(i & 1) ? i - 1 : i]; list[i].title = c.title; list[i].file = c.file; list[i].bot = c.bot; list[i].boot = c.boot; list[i].tint = [[ #101c50, #e06048, #fff0c0], [ #083028, #30a050, #ecffa0], [ #2a1050, #e84078, #ffe8a8], [ #06203c, #1c90b8, #d8fff0]][i mod 4]; }
    return list;
}

/// Button presses found by a search, for each game: [{ wait, keys: [[frames, buttons], ...] }, ...]
function lr_arcade_bots() {
    static bots = undefined;
    if (bots == undefined) {
        var b = buffer_load("games/bots.json");
        bots = json_parse(buffer_read(b, buffer_text));
        buffer_delete(b);
    }
    return bots;
}

/// One machine: its core, its picture, the light that picture throws
function LrMachine(_game, _number = 0, _twin = undefined) constructor {
    game = _game;
    number = _number;       // machines with the same game play different bots
    // iOS loads a library once: there the second machine uses a copy of the core, "sameboy2" (build_ios_cores.sh), and
    // every other machine shows the picture of the one with its game
    twin = _twin;
    core = (twin != undefined) ? 0 : lr_start(libretro_core_file_name(game.core + ((os_type == os_ios && game.bot == "libbet") ? "2" : "")), game.file, game[$ "options"] ?? []);
    picture = -1;
    fresh_start = (game.core == "tic80");   // this core's saved states only hold the save area: to go back, the game starts anew
    dots = 1; bright = 1.5; part = [0, 0, 1, 1]; flat = 0; warm = 0; noise = 0.012; metres = ((game[$ "shape"] ?? 0) >= 2) ? [0.58, 0.329] : [0.50, 0.45];
    tint_low = [0, 0, 0, 0]; tint_mid = [0.5, 0.5, 0.5, 1]; tint_high = [1, 1, 1, 1];
    if (game.tint != undefined) {
        var a = lr_light(game.tint[0]), b = lr_light(game.tint[2]), c = lr_light(game.tint[1]);
        tint_mid = [c[0], c[1], c[2], 1];
        tint_low = [a[0], a[1], a[2], 1]; tint_high = [b[0], b[1], b[2], 1];
    }
    average = [0, 0, 0]; gain = 1.5; faded = 1;    // gain: how much light the picture gives
    screen = undefined;
    pixels = -1; seen = -1;
    booted = false;
    start = -1;             // the state in which a bot takes over
    bot = undefined; bot_at = 0; bot_left = 0; bits = 0; speed_now = 1; owed = 0;
    stick_now = [0, 0]; stick_top = [0, 0, 0]; hand_at = [0, 0, 0]; pressed = [0, 0, 0]; seat = 0.70;

    /// The bot's next button presses. Bots play for the show: their buttons were found by a search (tools/arcade_bots)
    static bot_bits = function() {
        if (bot == undefined) return 0;
        while (bot_left <= 0) {
            if (bot_at >= array_length(bot)) again();
            bot_left = bot[bot_at][0]; bot_bit = bot[bot_at][1]; more(bot[bot_at]); bot_at++;
        }
        bot_left--;
        return bot_bit;
    };
    bot_bit = 0; halted = false; human = false;
    /// What a step of a bot has besides the first player's buttons: [frames, buttons, the second player's buttons, x, y of the pointer]
    static more = function(step) {
        if (array_length(step) < 5) return;
        libretro_input_set_joypad(core, 1, step[2]); bits2 = step[2];
        libretro_input_set_pointer(core, 0, 0, step[3] / 32767, step[4] / 32767, false);
    };
    bits2 = 0;
    /// Back to where the bot begins
    static again = function() {
        bot_at = 0; bot_left = 0; owed = 0;
        if (fresh_start) {
            libretro_audio_set_mode(core, LibretroAudioMode.Off);
            libretro_core_reset(core);
            press(opening);
            libretro_audio_set_mode(core, sound_mode);
        }
        else if (start >= 0) libretro_state_load(core, start, 0, buffer_get_size(start));
    };
    opening = []; sound_mode = LibretroAudioMode.Speaker;
    /// Goes on n pictures from where the bot begins
    static skip = function(n) {
        if (core <= 0 || (start < 0 && !fresh_start)) return;
        again();
        repeat (n) { bits = bot_bits(); libretro_input_set_joypad(core, 0, bits); libretro_run(core, 1); }
    };
    /// One picture of the game at a time, so that a bot's presses fall where they were found
    static play = function(dt, most = 12) {
        if (core <= 0 || halted) return;
        owed = min(owed + dt * 60 * speed_now, most);
        while (owed >= 0.999) {
            owed -= 1;
            bits = bot_bits();
            libretro_input_set_joypad(core, 0, bits);
            libretro_run(core, 1);
        }
    };
    /// Stick and buttons go where the game's buttons are
    static controls = function(dt) {
        var k = 1 - exp(-dt * 38), i, b = [LibretroJoypad.B, LibretroJoypad.A, LibretroJoypad.Start], best = -1;
        stick_now[0] = lerp(stick_now[0], ((bits >> LibretroJoypad.Right) & 1) - ((bits >> LibretroJoypad.Left) & 1), k);
        stick_now[1] = lerp(stick_now[1], ((bits >> LibretroJoypad.Up) & 1) - ((bits >> LibretroJoypad.Down) & 1), k);
        var a = lr_v_unit([stick_now[0] * 0.27, deck_v[1] * stick_now[1] * 0.27 + deck_n[1], deck_v[2] * stick_now[1] * 0.27 + deck_n[2]]), across = lr_v_unit(lr_v_cross(deck_v, a));
        stick.matrix = lr_basis(stick_at, across, lr_v_cross(a, across), a);
        stick_top = lr_v_add(stick_at, a, 0.080);
        for (i = 0; i < 3; i++) {
            pressed[i] = lerp(pressed[i], (bits >> b[i]) & 1, k);
            buttons[i].matrix = lr_basis(lr_v_add(button_at[i], deck_n, -0.007 * pressed[i]), [1, 0, 0], deck_v, deck_n);
            if (pressed[i] > 0.2) best = i;
        }
        // the hand rests over the first two and goes to the one it presses
        var to = lr_v_mix(button_at[0], button_at[1], 0.5), down = 0.012;
        if (best >= 0) { to = lr_v_mix(to, button_at[best], 0.55); down = 0.012 - 0.012 * pressed[best]; }
        to = lr_v_add(to, deck_n, down);
        k = 1 - exp(-dt * 26);
        if (hand_at[2] == 0) k = 1;
        hand_at = lr_v_mix(hand_at, to, k);
    };

    static press = function(list) {
            for (var i = 0; i < array_length(list); i++) {
                // [-1, place, number]: into the console's memory, [-2, ...]: into its save area (which level to begin with)
                if (list[i][0] < 0) { libretro_memory_poke(core, (list[i][0] == -1) ? LibretroMemory.SystemRam : LibretroMemory.SaveRam, list[i][1], list[i][2]); continue; }
                more(list[i]);
                libretro_input_set_joypad(core, 0, list[i][1]);
                for (var n = list[i][0]; n > 0; n -= 40) libretro_run(core, min(n, 40));
            }
    };
    /// plays the part nobody should see
    static boot = function() {
        if (core <= 0 || booted) return;
        var i;
        libretro_audio_set_mode(core, LibretroAudioMode.Off);       // these seconds go by at once: nobody hears them
        press(game.boot);
        libretro_input_clear(core);
        booted = true;
        var list = lr_arcade_bots()[$ game.bot];
        if (is_array(list) && array_length(list) > 0) {
            var b = list[(game[$ "run"] ?? number) mod array_length(list)];
            if (b[$ "boot"] != undefined) { opening = b.boot; press(opening); }
            else {
                if (b[$ "pre"] != undefined) press(b.pre);
                press([[b.wait, 0]]);
            }
            bot = b.keys;
        }
        if (!fresh_start) start = libretro_state_save_new(core);
        for (i = 0; i < number * 97; i++) if (bot != undefined) { bits = bot_bits(); libretro_input_set_joypad(core, 0, bits); libretro_run(core, 1); }
        libretro_audio_set_mode(core, LibretroAudioMode.Speaker);
        warm = 1;
    };
    /// The picture's colour, from 60 of its points: that is what lights the room
    static look = function(dt) {
        if (twin != undefined) {
            picture = twin.picture; warm = twin.warm; tint_low = twin.tint_low; tint_mid = twin.tint_mid; tint_high = twin.tint_high;
            for (var j = 0; j < 3; j++) screen.light[j] = twin.screen.light[j];
            return;
        }
        if (core <= 0) return;
        picture = libretro_video_update_surface(core, picture);
        var frame = libretro_video_get_frame(core), w = libretro_video_get_width(core), h = libretro_video_get_height(core), i, r = 0, g = 0, b = 0, c, at;
        if (frame != seen && w > 0) {
            seen = frame;
            if (pixels < 0) pixels = buffer_create(w * h * 4, buffer_fixed, 1);
            if (buffer_get_size(pixels) < w * h * 4) buffer_resize(pixels, w * h * 4);
            libretro_video_read(core, pixels, 0, LibretroPixelOrder.Rgba);
            for (i = 0; i < 60; i++) {
                at = (floor((i div 10 + 0.5) * h / 6) * w + floor((i mod 10 + 0.3 + 0.4 * ((i div 10) & 1)) * w / 10)) * 4;
                c = buffer_peek(pixels, at, buffer_u8); r += c * c;
                c = buffer_peek(pixels, at + 1, buffer_u8); g += c * c;
                c = buffer_peek(pixels, at + 2, buffer_u8); b += c * c;
            }
            c = 60 * 65025; r /= c; g /= c; b /= c;
            if (tint_low[3] > 0) {
                c = sqrt(r * 0.3 + g * 0.6 + b * 0.1) * 2;
                var t0 = (c < 1) ? tint_low : tint_mid, t1 = (c < 1) ? tint_mid : tint_high;
                c = frac(min(c, 1.999));
                r = lerp(t0[0], t1[0], c); g = lerp(t0[1], t1[1], c); b = lerp(t0[2], t1[2], c);
            }
            fresh = [r, g, b];
            fresh_part = [r, g, b];
        }
        c = 1 - exp(-dt * 14);
        for (i = 0; i < 3; i++) average[i] = lerp(average[i], fresh[i], c);
        if (screen != undefined) for (i = 0; i < 3; i++) screen.light[i] = average[i] * bright * warm * gain * faded;
    };
    fresh = [0, 0, 0]; fresh_part = [0, 0, 0];
    static clean = function() {
        if (core > 0 && libretro_is_valid(core)) libretro_core_unload(core);
        if (twin == undefined && surface_exists(picture)) surface_free(picture);
        if (pixels >= 0) buffer_delete(pixels);
        if (start >= 0) buffer_delete(start);
    };
}

/// Thick round letters on a picture. Returns how wide they are
function lr_ink(word, px, py, high, thick, colour, tilt = 0) {
    var i, j, k, l, e, p, q, s = high / 6, x0 = px;
    draw_set_colour(colour);
    for (i = 1; i <= string_length(word); i++) {
        l = lr_neon_letter(string_char_at(word, i));
        if (l == undefined) { px += s * 3; continue; }
        for (j = 0; j < array_length(l); j++) for (k = 0; k < array_length(l[j]); k++) {
            p = l[j][k];
            var ax = px + (p[0] + p[1] * tilt) * s, ay = py - p[1] * s;
            draw_circle(ax, ay, thick / 2, false);
            if (k > 0) { q = l[j][k - 1]; draw_line_width(ax, ay, px + (q[0] + q[1] * tilt) * s, py - q[1] * s, thick); }
        }
        px += s * 5.5;
    }
    return px - x0 - s * 1.5;
}
function lr_ink_wide(word, high) {
    var n = 0;
    for (var i = 1; i <= string_length(word); i++) n += (string_char_at(word, i) == " ") ? 3 : 5.5;
    return (n - 1.5) * high / 6;
}

/// A long name in two lines, cut where they come out most alike
function lr_two_lines(title) {
    if (string_length(title) < 9 || string_pos(" ", title) == 0) return [title];
    var best = [title], most = 99, i;
    for (i = 2; i < string_length(title); i++) if (string_char_at(title, i) == " ") {
        var a = string_copy(title, 1, i - 1), b = string_delete(title, 1, i), n = max(string_length(a), string_length(b));
        if (n < most) { most = n; best = [a, b]; }
    }
    return best;
}

/// The picture on a cabinet's side or front
function lr_art(style, x1, y1, x2, y2, body, trim, second, seed) {
    var w = x2 - x1, h = y2 - y1, i, k, dark = merge_colour(body, c_black, 0.45), old = random_get_seed();
    random_set_seed(seed);
    draw_rectangle_colour(x1, y1, x2, y2, body, body, dark, dark, false);
    switch (style) {
        case "clouds":
            draw_circle_colour(x1 + w * 0.55, y1 + h * 0.36, w * 0.36, trim, trim, false);
            draw_circle_colour(x1 + w * 0.55, y1 + h * 0.36, w * 0.30, second, trim, false);
            for (k = 0; k < 3; k++) {
                draw_set_colour(merge_colour(c_white, body, 0.15 + k * 0.28));
                for (i = 0; i < 9; i++) draw_circle(x1 + w * i / 8, y1 + h * (0.92 - k * 0.17) + dsin(i * 77 + k * 50) * h * 0.02, w * (0.10 + 0.05 * dsin(i * 131 + k * 71)), false);
                draw_rectangle(x1, y1 + h * (0.92 - k * 0.17), x2, y1 + h * (1.0 - k * 0.17), false);
            }
            break;
        case "tiles":
            for (k = 0; k < 9; k++) for (i = 0; i < 5; i++) {
                draw_set_colour(merge_colour(((i + k) & 1) ? second : trim, body, 0.15 + k * 0.085));
                var tx = x1 + w * (i + 0.5 * (k & 1)) / 4.6, ty = y1 + h * (0.98 - k * 0.085), r = w * 0.115 * (1 - k * 0.06);
                draw_triangle(tx - r, ty, tx, ty - r * 0.62, tx + r, ty, false);
                draw_triangle(tx - r, ty, tx, ty + r * 0.62, tx + r, ty, false);
            }
            draw_circle_colour(x1 + w * 0.5, y1 + h * 0.16, w * 0.19, c_white, trim, false);
            break;
        case "suns":
            for (i = 0; i < 24; i += 2) {
                draw_set_colour(merge_colour(second, body, 0.25));
                draw_triangle(x1 + w * 0.5, y1 + h * 0.42, x1 + w * 0.5 + dcos(i * 15) * h, y1 + h * 0.42 + dsin(i * 15) * h, x1 + w * 0.5 + dcos(i * 15 + 15) * h, y1 + h * 0.42 + dsin(i * 15 + 15) * h, false);
            }
            draw_circle_colour(x1 + w * 0.5, y1 + h * 0.42, w * 0.34, c_white, trim, false);
            draw_set_colour(body);
            for (i = 0; i < 6; i++) draw_rectangle(x1, y1 + h * (0.42 + i * 0.028), x2, y1 + h * (0.42 + i * 0.028) + 1 + i * 1.3, false);
            break;
        case "waves":
            for (k = 0; k < 7; k++) {
                draw_set_colour(merge_colour(merge_colour(trim, second, k / 6), body, 0.1));
                for (i = 0; i < 24; i++) {
                    var a = x1 + w * i / 24, b = x1 + w * (i + 1) / 24;
                    draw_line_width(a, y1 + h * (0.16 + k * 0.11 + 0.055 * dsin(i * 21 + k * 24)), b, y1 + h * (0.16 + k * 0.11 + 0.055 * dsin(i * 21 + 21 + k * 24)), h * 0.018 * (1 + k * 0.45));
                }
            }
            break;
        case "space":
            for (i = 0; i < 90; i++) { draw_set_colour(merge_colour(body, c_white, random(1))); draw_circle(x1 + random(w), y1 + random(h), 0.6 + random(1.6), false); }
            for (i = 0; i < 4; i++) draw_circle_colour(x1 + w * 0.5, y1 + h * 0.40, w * (0.44 - i * 0.012), second, second, true);
            for (i = 0; i < 10; i++) {
                var sa = i * 36 + 10, sr = w * 0.40, sx = x1 + w * 0.5 + dcos(sa) * sr, sy = y1 + h * 0.40 + dsin(sa) * sr;
                draw_set_colour((i & 1) ? trim : #ffb030);
                draw_triangle(sx + dcos(sa) * -16, sy + dsin(sa) * -16, sx + dcos(sa + 90) * 9 + dcos(sa) * 8, sy + dsin(sa + 90) * 9 + dsin(sa) * 8, sx - dcos(sa + 90) * 9 + dcos(sa) * 8, sy - dsin(sa + 90) * 9 + dsin(sa) * 8, false);
            }
            draw_set_colour(c_white);
            draw_triangle(x1 + w * 0.5, y1 + h * 0.40 - 24, x1 + w * 0.5 - 16, y1 + h * 0.40 + 18, x1 + w * 0.5 + 16, y1 + h * 0.40 + 18, false);
            draw_set_colour(second);
            for (i = 1; i < 6; i++) draw_circle(x1 + w * 0.5 + i * 9, y1 + h * 0.40 - 20 - i * 14, 3.5, false);
            break;
        case "bamboo":
            for (i = 0; i < 6; i++) {
                var bx = x1 + w * (i + 0.4) / 6, bt = w * 0.045;
                draw_rectangle_colour(bx - bt, y1, bx + bt, y2, merge_colour(trim, body, 0.25), merge_colour(trim, body, 0.65), merge_colour(trim, body, 0.65), merge_colour(trim, body, 0.25), false);
                draw_set_colour(merge_colour(body, c_black, 0.3));
                for (k = 0; k < 9; k++) draw_line_width(bx - bt - 2, y1 + h * (k + frac(i * 0.37)) / 8, bx + bt + 2, y1 + h * (k + frac(i * 0.37)) / 8, 3);
            }
            var px = x1 + w * 0.5, py = y1 + h * 0.40, r0 = w * 0.30;
            draw_set_colour(#16161c); draw_circle(px - r0 * 0.78, py - r0 * 0.72, r0 * 0.36, false); draw_circle(px + r0 * 0.78, py - r0 * 0.72, r0 * 0.36, false);
            draw_set_colour(c_white); draw_circle(px, py, r0, false);
            draw_set_colour(#16161c); draw_circle(px - r0 * 0.42, py - r0 * 0.05, r0 * 0.27, false); draw_circle(px + r0 * 0.42, py - r0 * 0.05, r0 * 0.27, false); draw_circle(px, py + r0 * 0.34, r0 * 0.12, false);
            draw_set_colour(c_white); draw_circle(px - r0 * 0.36, py - r0 * 0.10, r0 * 0.10, false); draw_circle(px + r0 * 0.36, py - r0 * 0.10, r0 * 0.10, false);
            break;
        case "paint":
            for (k = 0; k < 2; k++) for (i = 0; i < 26; i++) {
                draw_set_colour(k ? #2fc4ff : #ff4f5e);
                var pa = random(360), pr = power(random(1), 0.6) * w * 0.36;
                draw_circle(x1 + w * (k ? 0.72 : 0.28) + dcos(pa) * pr, y1 + h * (k ? 0.55 : 0.30) + dsin(pa) * pr, w * (0.03 + 0.09 * random(1)), false);
            }
            for (k = 0; k < 2; k++) for (i = 0; i < 7; i++) { draw_set_colour(k ? #2fc4ff : #ff4f5e); var qx = x1 + w * ((k ? 0.48 : 0.06) + i * 0.075), ql = h * (0.12 + random(0.25)); draw_line_width(qx, y1 + h * (k ? 0.60 : 0.34), qx, y1 + h * (k ? 0.60 : 0.34) + ql, w * 0.03); draw_circle(qx, y1 + h * (k ? 0.60 : 0.34) + ql, w * 0.024, false); }
            break;
        case "rails":
            for (i = 0; i < 70; i++) { draw_set_colour(merge_colour(body, c_white, random(1))); draw_circle(x1 + random(w), y1 + random(h * 0.6), 0.6 + random(1.4), false); }
            draw_circle_colour(x1 + w * 0.70, y1 + h * 0.20, w * 0.17, c_white, trim, false);
            for (i = 0; i < 9; i++) { draw_set_colour(merge_colour(#1c5247, body, 0.3 + 0.05 * i)); var tx = x1 + w * i / 8, th = h * (0.14 + 0.08 * frac(i * 0.618)); draw_triangle(tx - w * 0.10, y1 + h * 0.66, tx, y1 + h * 0.66 - th, tx + w * 0.10, y1 + h * 0.66, false); }
            draw_set_colour(merge_colour(body, c_black, 0.5)); draw_rectangle(x1, y1 + h * 0.66, x2, y2, false);
            for (i = 0; i < 12; i++) { draw_set_colour(#8a6a4a); draw_line_width(x1 + w * i / 11, y1 + h * 0.78, x1 + w * i / 11, y1 + h * 0.81, 6); }
            draw_set_colour(#c9d6ee); draw_line_width(x1, y1 + h * 0.785, x2, y1 + h * 0.785, 4);
            for (i = 0; i < 4; i++) { draw_set_colour([second, trim, #57d0e8, #6cc96a][i]); draw_roundrect(x1 + w * (0.72 - i * 0.24), y1 + h * 0.69, x1 + w * (0.93 - i * 0.24), y1 + h * 0.765, false); draw_set_colour(#fff0b0); draw_rectangle(x1 + w * (0.77 - i * 0.24), y1 + h * 0.705, x1 + w * (0.88 - i * 0.24), y1 + h * 0.73, false); draw_set_colour(#202030); draw_circle(x1 + w * (0.77 - i * 0.24), y1 + h * 0.775, 5, false); draw_circle(x1 + w * (0.88 - i * 0.24), y1 + h * 0.775, 5, false); }
            break;
        default:
            for (i = 0; i < 5; i++) {
                draw_set_colour([trim, second, c_white, second, trim][i]);
                var o = y1 + h * (0.20 + i * 0.075);
                draw_line_width(x1 - w * 0.1, o + h * 0.32, x1 + w * 0.5, o, h * 0.05);
                draw_line_width(x1 + w * 0.5, o, x2 + w * 0.1, o + h * 0.32, h * 0.05);
            }
    }
    random_set_seed(old);
}

/// Every picture of the room in one surface: 5 blocks of 512 x 680 across
function lr_arcade_paper(paper, machines) {
    if (surface_exists(paper)) return paper;
    paper = surface_create(2560, 2048);
    surface_set_target(paper);
    draw_clear(c_black);
    gpu_push_state();
    draw_set_circle_precision(48);
    for (var i = 0; i < array_length(machines); i++) {
        var g = machines[i].game, bx = (i mod 5) * 512, by = (i div 5) * 680, w, k;
        gpu_set_scissor(bx + 4, by + 180, 238, 496);
        lr_art(g.art, bx + 4, by + 180, bx + 241, by + 676, g.body, g.trim, g.second, i);
        // the name up the side
        gpu_set_scissor(bx + 260, by + 270, 248, 406);
        lr_art(g.art, bx + 260, by + 268, bx + 508, by + 676, g.body, g.trim, g.second, i + 5);
        gpu_set_scissor(bx + 260, by + 180, 248, 88);
        draw_rectangle_colour(bx + 260, by + 180, bx + 508, by + 268, merge_colour(g.body, c_black, 0.35), merge_colour(g.second, c_black, 0.35), merge_colour(g.second, c_black, 0.2), merge_colour(g.body, c_black, 0.2), false);
        draw_set_colour(g.trim);
        draw_line_width(bx + 260, by + 254, bx + 508, by + 232, 4);
        draw_line_width(bx + 260, by + 244, bx + 508, by + 222, 2);
        // the sign: the machine's own picture, and the name in one line or two
        gpu_set_scissor(bx, by, 512, 164);
        lr_art(g.art, bx, by - 130, bx + 512, by + 250, g.body, g.trim, g.second, i);
        draw_set_alpha(0.45);
        draw_rectangle_colour(bx, by, bx + 512, by + 164, g.second, g.body, g.body, g.second, false);
        draw_set_alpha(1);
        var lines = lr_two_lines(g.title), high = (array_length(lines) > 1) ? 54 : 88, gap = 16;
        for (k = 0; k < array_length(lines); k++) high = min(high, high * 440 / lr_ink_wide(lines[k], high));
        for (k = 0; k < array_length(lines); k++) {
            var base = by + 82 + high / 2 + (k - (array_length(lines) - 1) / 2) * (high + gap), left = bx + 256 - lr_ink_wide(lines[k], high) / 2;
            lr_ink(lines[k], left + 4, base + 5, high, high * 0.42, merge_colour(g.body, c_black, 0.8));
            lr_ink(lines[k], left, base, high, high * 0.38, merge_colour(g.body, c_black, 0.65));
            lr_ink(lines[k], left, base, high, high * 0.19, merge_colour(g.trim, c_white, 0.75));
        }
        draw_set_colour(g.trim);
        draw_rectangle(bx, by, bx + 512, by + 7, false);
        draw_rectangle(bx, by + 155, bx + 512, by + 164, false);
    }
    gpu_pop_state();
    surface_reset_target();
    draw_set_colour(c_white);
    return paper;
}

/// The hall: x -6 to 6, y 0 (the street) to 6.2 (the machines), 3.2 high. The door is in the wall at x = 6
function lr_model_hall(door_y1, door_y2, door_z) {
    var m = new LrMesh(), x1 = -6, x2 = 6, y1 = 0, y2 = 6.2, h = 3.2, i, brick = #7a5068;
    static wall = function(m, p, q, z1, z2) {
        var long = point_distance(p[0], p[1], q[0], q[1]);
        m.quad([p[0], p[1], z2], [q[0], q[1], z2], [q[0], q[1], z1], [p[0], p[1], z1], 0, z2, long, z1);
    };
    m.paint(brick, 0.6, 0.04, 2);
    // the wall of the machines; at its end an archway into the next room
    var ax1 = 3.80, ax2 = 5.60, az = 2.30, by1 = 6.95, by2 = 10.2, bx1 = 3.0, bx2 = 12.0;
    wall(m, [x1, y2], [ax1, y2], 0, h); wall(m, [ax2, y2], [x2, y2], 0, h); wall(m, [ax1, y2], [ax2, y2], az, h);
    wall(m, [ax1, by1], [ax1, y2], 0, az); wall(m, [ax2, y2], [ax2, by1], 0, az);
    wall(m, [bx1, by2], [bx2, by2], 0, h); wall(m, [bx1, by1], [bx1, by2], 0, h); wall(m, [bx2, by2], [bx2, by1], 0, h);
    m.paint(#2c2836, 0.8, 0.02, 8);
    m.quad([bx1, by1, h], [bx2, by1, h], [bx2, by2, h], [bx1, by2, h], 0, 0, 9, 3.2);
    m.quad([ax1, y2, az], [ax2, y2, az], [ax2, by1, az], [ax1, by1, az], 0, 0, 1.3, 0.7);
    // its frame, and a rope: the next room is for looking
    m.paint(#30303a, 0.25, 0.4);
    m.box(ax1 - 0.09, y2 - 0.05, 0, ax1 + 0.01, y2 + 0.04, az + 0.09, 0.012); m.box(ax2 - 0.01, y2 - 0.05, 0, ax2 + 0.09, y2 + 0.04, az + 0.09, 0.012); m.box(ax1, y2 - 0.05, az - 0.01, ax2, y2 + 0.04, az + 0.09, 0.012);
    m.paint(#c89a50, 0.2, 0.7);
    var rope = [];
    for (i = 0; i < 2; i++) { var rx = i ? ax2 - 0.14 : ax1 + 0.14; m.turned(rx, 6.02, [[0, 0.012], [0.13, 0.010], [0.13, 0.022], [0.03, 0.05], [0.018, 0.08], [0.018, 0.88], [0.035, 0.90], [0.03, 0.95], [0, 0.965]], 16); }
    for (i = 0; i <= 14; i++) rope[i] = [lerp(ax1 + 0.14, ax2 - 0.14, i / 14), 6.02, 0.86 - 0.20 * dsin(i * 180 / 14), 0.018];
    m.paint(#a01838, 0.7, 0.03, 5);
    m.bar(rope, 8);
    m.paint(brick, 0.6, 0.04, 2);
    wall(m, [x1, y1], [x1, y2], 0, h);
    wall(m, [x2, y2], [x2, door_y2], 0, h); wall(m, [x2, door_y1], [x2, y1], 0, h); wall(m, [x2, door_y2], [x2, door_y1], door_z, h);
    wall(m, [x2, y1], [x1, y1], 0, h);
    m.paint(#2c2836, 0.8, 0.02, 8);
    m.quad([x1, y1, h], [x2, y1, h], [x2, y2, h], [x1, y2, h], 0, 0, 12, 6.2);
    // skirting, rail, beams, pipes
    m.paint(#17151c, 0.35, 0.05);
    m.box(x1, y2 - 0.03, 0, ax1 - 0.09, y2 + 0.1, 0.16, 0.01); m.box(ax2 + 0.09, y2 - 0.03, 0, x2, y2 + 0.1, 0.16, 0.01); m.box(x1 - 0.1, y1, 0, x1 + 0.03, y2, 0.16, 0.01); m.box(x1, y1 - 0.1, 0, x2, y1 + 0.03, 0.16, 0.01);
    m.box(x2 - 0.03, y1, 0, x2 + 0.1, door_y1 - 0.12, 0.16, 0.01); m.box(x2 - 0.03, door_y2 + 0.12, 0, x2 + 0.1, y2, 0.16, 0.01);
    m.paint(#201c28, 0.45, 0.05);
    for (i = -5; i <= 5; i += 2) m.box(i - 0.09, y1, h - 0.24, i + 0.09, y2, h + 0.05, 0.012);
    m.paint(#5a5a68, 0.28, 0.5);
    m.bar([[x1, 4.9, h - 0.40, 0.11], [x2, 4.9, h - 0.40, 0.11]], 16);
    for (i = -5; i <= 5; i += 1) { m.paint(#44444f, 0.35, 0.4); m.bar([[i + 0.4, 4.9, h - 0.40, 0.118], [i + 0.44, 4.9, h - 0.40, 0.118]], 16, false); }
    m.paint(#6a4a3a, 0.3, 0.45);
    m.bar([[x1, 4.55, h - 0.34, 0.025], [x2, 4.55, h - 0.34, 0.025]], 8);
    m.bar([[x1, 4.47, h - 0.34, 0.016], [x2, 4.47, h - 0.34, 0.016]], 8);
    // the door's frame
    m.paint(#30303a, 0.25, 0.4);
    m.box(x2 - 0.07, door_y1 - 0.12, 0, x2 + 0.35, door_y1, door_z + 0.12, 0.015); m.box(x2 - 0.07, door_y2, 0, x2 + 0.35, door_y2 + 0.12, door_z + 0.12, 0.015); m.box(x2 - 0.07, door_y1, door_z, x2 + 0.35, door_y2, door_z + 0.12, 0.015);
    return m.done();
}
function lr_model_floor(x1, y1, x2, y2) {
    var m = new LrMesh(), i, j;
    m.paint(c_white);
    for (i = x1; i < x2; i += 1) for (j = y1; j < y2; j += 1) m.quad([i, j, 0], [i + 1, j, 0], [i + 1, min(y2, j + 1), 0], [i, min(y2, j + 1), 0]);
    // the way into the next room, and that room
    m.quad([3.80, y2, 0], [5.60, y2, 0], [5.60, 6.95, 0], [3.80, 6.95, 0]);
    for (i = 3; i < 12; i += 1) m.quad([i, 6.95, 0], [i + 1, 6.95, 0], [i + 1, 10.2, 0], [i, 10.2, 0]);
    return m.done();
}

/// Everything: { stage, machines, ... }
function lr_arcade_make(kind = "") {
    var A = { kind: kind, best: [0, 0], stage: new LrStage(), machines: [], sticks: [] }, S = A.stage, list = lr_arcade_machines(kind), i, g, m, s, c;
    A.door = [3.3, 4.6, 2.15];
    S.add(lr_model_hall(A.door[0], A.door[1], A.door[2]));
    S.floor_model = lr_model_floor(-6, 0, 6, 6.2);
    var glass = [lr_model_glass(0), lr_model_glass(1), lr_model_glass(2), lr_model_glass(3)], stick = lr_model_stick(), stool = lr_model_stool(), red = lr_model_button(#ff3040, 1.2), yellow = lr_model_button(#ffc020, 1.2), white = lr_model_button(#e8f0ff, 0.8);
    for (i = 0; i < array_length(list); i++) {
        g = list[i];
        m = new LrMachine(g, (kind == "same") ? 0 : i div 2, (os_type == os_ios && i > 1) ? A.machines[i & 1] : undefined);
        m.x = -4.3 + i * 1.06; m.y = 5.72; m.turn = 0;
        array_push(A.machines, m);
        S.add(lr_model_cabinet(g.shape, g.body, g.trim, g.light), m.x, m.y, 0, m.turn, { paper: [(i mod 5) * 512 / 2560, (i div 5) * 680 / 2048, 512 / 2560, 680 / 2048] });
        S.add(glass[g.shape], m.x, m.y, 0, m.turn, { glass: true, show: m });
        c = lr_cabinet_glass(g.shape);
        m.middle = [m.x, m.y + (c.y1 + c.y2) / 2, (c.z1 + c.z2) / 2]; m.way = [0, c.ny, c.nz];
        s = { x: m.middle[0], y: m.middle[1] + c.ny * 0.02, z: m.middle[2] + c.nz * 0.02, w: c.w / 2, h: c.h / 2, nx: 0, ny: c.ny, nz: c.nz, light: [0, 0, 0], side: -6.2 };
        m.screen = s;
        array_push(S.screens, s);
        array_push(S.boxes, { x: m.x, y: m.y, z: 0.95, turn: 0, w: 0.335, d: 0.36, h: 1.0 });
        var side = lr_cabinet_side(g.shape), desk = side[6], rim = side[5], py = lerp(-desk[0], -rim[0], 0.52), pz = lerp(desk[1], rim[1], 0.52);
        var dv = lr_v_unit([0, rim[0] - desk[0], desk[1] - rim[1]]);
        m.deck_v = dv; m.deck_n = [0, -dv[2], dv[1]];
        m.stick = S.add(stick);
        m.stick_at = [m.x - 0.15, m.y + py, pz];
        m.buttons = []; m.button_at = [];
        for (var k = 0; k < 3; k++) {
            m.buttons[k] = S.add([red, yellow, white][k]);
            m.button_at[k] = lr_v_add([m.x + 0.05 + k * 0.066, m.y + py, pz], dv, [-0.018, 0.004, 0.010][k]);
        }
        m.controls(1);
        m.stool = S.add(stool, m.x - 0.02, m.y - m.seat, 0, i * 40);
    }
    // more of them in the next room, with the pictures of the first ones
    for (i = 0; i < 5; i++) {
        var j = [2, 5, 0, 6, 3][i], from = A.machines[j], g2 = list[j];
        var ox = (i < 2) ? 3.55 + i * 1.0 : 6.55 + (i - 2) * 1.06;
        S.add(lr_model_cabinet(g2.shape, g2.body, g2.trim, g2.light), ox, 9.72, 0, 0, { paper: [(j mod 5) * 512 / 2560, (j div 5) * 680 / 2048, 512 / 2560, 680 / 2048] });
        S.add(glass[g2.shape], ox, 9.72, 0, 0, { glass: true, show: from });
        S.add(stool, ox, 9.72 - from.seat, 0, i * 40);
    }
    // neon: pictures of tubes, and the light they give
    var neon = function(S, colour, k, build, a, b, on) {
        var m = new LrMesh();
        m.paint(merge_colour(colour, c_white, 0.35), 0.3, 0.04, 3, max(6, 7 * k));
        if (build != undefined) { build(m); S.add(m.done()); }
        else { vertex_end(m.b); vertex_delete_buffer(m.b); }
        array_push(S.lines, { a: a, b: b, radius: 0.015, light: lr_light(colour, k), on: on, side: (a[0] > 6.1) ? 6.1 : -6.2 });
    };
    neon(S, #ff2890, 1.3, function(m) { m.bar([[-5.7, 6.13, 2.45, 0.013], [3.6, 6.13, 2.45, 0.013]], 8); }, [-5.7, 6.05, 2.42], [3.9, 6.05, 2.42], 1);
    neon(S, #20c8ff, 1.2, function(m) { m.bar([[-5.7, 6.13, 2.58, 0.013], [3.6, 6.13, 2.58, 0.013]], 8); }, [-5.7, 6.05, 2.55], [3.9, 6.05, 2.55], 1);
    neon(S, #ff7a18, 0.5, function(m) { lr_neon_word(m, "ARCADE", -5.93, 1.35, 2.05, 0, 1, 0.095, 0.015); }, [-5.45, 1.4, 2.3], [-5.45, 4.5, 2.3], 1);
    neon(S, #a040ff, 0.6, function(m) { m.bar([[-5.5, 1.6, 2.93, 0.012], [5.5, 1.6, 2.93, 0.012]], 8); }, [-5.5, 1.6, 2.9], [5.5, 1.6, 2.9], 1);
    neon(S, #30d8ff, 1.3, function(m) { m.bar([[3.1, 10.13, 2.50, 0.013], [11.9, 10.13, 2.50, 0.013]], 8); }, [3.4, 10.0, 2.5], [11.6, 10.0, 2.5], 1);
    array_last(S.lines).side = 0;
    neon(S, #ffd860, 0.16, undefined, [5.7, 4.4, 2.6], [5.7, 3.5, 2.6], 1);
    A.number = new LrNumber(S, 5.94, 3.95 + 0.72, 2.40, 0.052);
    A.number.set(0, 20);
    // the door, shut in red and open in green
    var rim_of = function(m) { m.bar([[5.90, 3.24, 0.02, 0.010], [5.90, 3.24, 2.21, 0.010], [5.90, 4.66, 2.21, 0.010], [5.90, 4.66, 0.02, 0.010]], 8); };
    neon(S, #ff2030, 0.16, rim_of, [5.6, 3.24, 2.0], [5.6, 4.66, 2.0], 1);
    A.rim_shut = array_last(S.things); A.rim_light = array_last(S.lines);
    array_last(S.things).matrix = matrix_build_identity();
    var mm = new LrMesh();
    mm.paint(#60ffa0, 0.3, 0.04, 3, 5); rim_of(mm);
    A.rim_open = S.add(mm.done()); A.rim_open.hidden = true;
    var panel = lr_model_door();
    A.doors = [S.add(panel, 6.08, 3.29, 0), S.add(panel, 6.08, 3.95, 0)];
    // the secret room: the picture of a game is its floor
    S.add(lr_model_secret(A.door[0], A.door[1], A.door[2]));
    A.floor_from = array_find_index(list, function(g) { return g.bot == "paint"; });
    if (A.floor_from < 0) A.floor_from = 1;
    A.magic = { picture: -1, dots: 0, bright: 1.9, part: [0, 0, 1, 1], flat: 2, warm: 1, noise: 0, metres: [4.80, 2.72], tint_low: [0, 0, 0, 0], tint_mid: [0.5, 0.5, 0.5, 1], tint_high: [1, 1, 1, 1] };
    A.tiles = S.add(lr_model_tiles(7.04, 1.55, 9.76, 6.35, 0.055), 0, 0, 0, 0, { glass: true, show: A.magic, mirrored: false });
    A.magic_light = { x: 8.4, y: 3.95, z: 0.06, w: 1.35, h: 2.4, nx: 0, ny: 0.01, nz: 0.99995, light: [0, 0, 0], side: 6.3 };
    A.leak = { x: 6.02, y: 3.95, z: 1.05, w: 0.65, h: 1.05, nx: -0.995, ny: 0, nz: -0.1, light: [0, 0, 0], side: -6.2 };
    array_push(S.screens, A.magic_light, A.leak);
    neon(S, #ff30a0, 0.8, function(m) { m.bar([[6.36, 6.60, 2.85, 0.012], [10.52, 6.60, 2.85, 0.012], [10.52, 1.3, 2.85, 0.012]], 8); }, [6.5, 6.5, 2.85], [10.4, 6.5, 2.85], 1);
    neon(S, #30a0ff, 0.8, function(m) { m.bar([[6.36, 6.64, 0.12, 0.012], [10.54, 6.64, 0.12, 0.012], [10.54, 1.3, 0.12, 0.012]], 8); }, [10.45, 6.4, 0.2], [10.45, 1.4, 0.2], 1);
    A.person = new LrPerson(S);
    A.blocks = (list[A.floor_from].bot == "paint") ? new LrBlocks(S, A.machines[A.floor_from], A.machines[A.floor_from].x, 2.75, 0.42) : undefined;
    // the two rollers of Paint Duel as real balls
    A.balls = [];
    for (i = 0; i < 2; i++) {
        mm = new LrMesh();
        mm.paint(i ? #2090ff : #ff2840, 0.22, 0.06); mm.ball(0, 0, 0, 1, 1, 1, 32);
        mm.paint(c_white, 0.25);
        for (var kk = 0; kk < 3; kk++) { var ring = []; for (var q = 0; q <= 32; q++) { var qa = q * 11.25; ring[q] = (kk == 0) ? [dcos(qa) * 0.97, dsin(qa) * 0.97, 0, 0.055] : ((kk == 1) ? [dcos(qa) * 0.97, 0, dsin(qa) * 0.97, 0.055] : [0, dcos(qa) * 0.97, dsin(qa) * 0.97, 0.055]); } mm.bar(ring, 6, false); }
        A.balls[i] = { thing: S.add(mm.done()), at: [8.4, 3.95], way: [[1, 0, 0], [0, 1, 0], [0, 0, 1]], size: 0.13 };
    }
    A.opened = 0;           // 0 shut .. 1 open
    A.score = 0; A.goal = 20; A.unlocked = false;
    A.prize = new LrPrize(A, 6);
    A.rings = undefined;
    A.reads = 1;            // the machine whose memory opens the door
    return A;
}

/// The door asks the old game: how high has the girl climbed? That number lies in the console's own memory
#macro LR_TOBU_CLIMB 0x233
/// Libbet, where the demo has no TIC-80 core: the score of this floor, and the score that ends it
#macro LR_LIBBET_SCORE 0x4ED
#macro LR_LIBBET_TILES 0x4EC
/// Paint Duel keeps this in its save area, four bytes each: tiles of 1, tiles of 2, seconds, state, x1, y1, x2, y2
#macro LR_PAINT_PLACES 16
/// Its floor, a byte for each tile: 240 for each row
#macro LR_PAINT_FLOOR 0x8000
function lr_arcade_door(A, dt) {
    var m = A.machines[A.reads], S = A.stage;
    if (m.core > 0 && A.kind != "same" && m.booted) {
        var read = m.game[$ "score"], now = (read == undefined) ? [0, 20] : read(m.core);
        A.score = now[0]; A.goal = now[1];
        if (A.score >= A.goal && !A.unlocked) { A.unlocked = true; A.best = [A.score, A.goal]; }
    }
    if (A.unlocked) A.number.set(A.best[0], A.best[1]); else A.number.set(A.score, A.goal);
    A.opened = clamp(A.opened + (A.unlocked ? dt / 1.6 : -dt), 0, 1);
    var o = lr_smooth(0, 1, A.opened), i, k;
    A.doors[0].matrix = matrix_build(6.08, 3.29 - o * 0.64, 0, 0, 0, 0, 1, 1, 1); A.doors[1].matrix = matrix_build(6.08, 3.95 + o * 0.64, 0, 0, 0, 0, 1, 1, 1);
    A.rim_shut.hidden = A.unlocked; A.rim_open.hidden = !A.unlocked;
    A.rim_light.light = A.unlocked ? lr_light(#40ff90, 0.22) : lr_light(#ff2030, 0.18);
    // the floor behind it is the picture of a game; its two players roll there as real balls, their places read from its memory
    var f = A.machines[A.floor_from];
    A.magic.picture = f.picture;
    if (A.blocks != undefined) A.blocks.step(dt);
    S.balls = [];
    for (i = 0; i < 2; i++) {
        var b = A.balls[i];
        b.thing.hidden = (f.game.bot != "paint" || f.core <= 0);
        if (b.thing.hidden) continue;
        var gx = libretro_memory_peek(f.core, LibretroMemory.SaveRam, LR_PAINT_PLACES + i * 8), gy = libretro_memory_peek(f.core, LibretroMemory.SaveRam, LR_PAINT_PLACES + 4 + i * 8);
        // the picture's right is towards -y, its upper edge at the far side (x)
        var tx = 9.76 - (gy * 10 + 11) / 136 * 2.72, ty = 6.35 - (gx * 10 + 5) / 240 * 4.80, far = point_distance(tx, ty, b.at[0], b.at[1]);
        if (far > 1.5) { b.at = [tx, ty]; far = 0; }
        if (far > 0.0005) {
            var way = min(far, max(2.6 * dt, far * (1 - exp(-dt * 9)))), dx = (tx - b.at[0]) / far * way, dy = (ty - b.at[1]) / far * way, turn = way / b.size, axis = [-dy / way, dx / way, 0];
            b.at[0] += dx; b.at[1] += dy;
            for (k = 0; k < 3; k++) b.way[k] = lr_v_unit(lr_v_add(lr_v_mix([0, 0, 0], b.way[k], cos(turn)), lr_v_add(lr_v_mix([0, 0, 0], lr_v_cross(axis, b.way[k]), sin(turn)), axis, lr_v_dot(axis, b.way[k]) * (1 - cos(turn)))));
        }
        b.thing.matrix = lr_basis([b.at[0], b.at[1], 0.055 + b.size], b.way[0], b.way[1], b.way[2], b.size, b.size, b.size);
        S.balls[i] = [b.at[0], b.at[1], 0.055 + b.size, b.size];
    }
    for (i = 0; i < 3; i++) { A.magic_light.light[i] = f.fresh_part[i] * A.magic.bright * 0.9; A.leak.light[i] = A.magic_light.light[i] * o * 1.4; }
    A.leak.w = max(0.02, 0.65 * o);
}
