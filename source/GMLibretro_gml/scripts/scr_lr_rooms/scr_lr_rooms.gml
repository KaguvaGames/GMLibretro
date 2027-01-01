// Five small rooms, each with another use for a core's picture, sound and buttons: a handheld console, a console under the
// TV, two players on a sofa, a wall of screens, and a room that only the picture lights.

/// A machine without a cabinet: its game, played by a bot until somebody presses a button
function lr_room_machine(name, run = 0, at = 0) {
    if (!file_exists(libretro_core_file_name(lr_arcade_games()[$ name].core))) { name = "tobu"; at = 60 + at mod 700; }     // where the demo has no TIC-80 core
    var m = new LrMachine(lr_arcade_game(name, { run: run }));
    m.boot();
    if (at > 0) m.skip(at);
    m.metres = (m.game.core == "tic80") ? [0.58, 0.329] : [0.50, 0.45];
    return m;
}
function lr_room_light(px, py, pz, w, h, nx, ny, nz) { return { x: px, y: py, z: pz, w: w, h: h, nx: nx, ny: ny, nz: nz, light: [0, 0, 0] }; }

/// A handheld console: 0.28 m wide, the picture's middle at (0, 0, 0), looking to -y, up is z
function lr_model_handheld() {
    var m = new LrMesh(), i, k, a;
    m.paint(#28b8a0, 0.28, 0.05);
    m.box(-0.120, 0.003, -0.056, 0.120, 0.024, 0.056, 0.010);
    for (i = -1; i <= 1; i += 2) { m.ball(i * 0.112, 0.013, 0, 0.032, 0.0125, 0.060, 26); m.ball(i * 0.112, 0.022, -0.020, 0.024, 0.014, 0.036, 20); }
    m.paint(#17171f, 0.12, 0.06);
    m.box(-0.085, 0.0005, -0.050, 0.085, 0.010, 0.050, 0.004);
    m.paint(#0a0a0e, 0.4);
    m.box(-0.079, -0.0005, -0.0455, 0.079, 0.004, 0.0455, 0.001);
    // a round pad with four marks
    m.paint(#fff0d0, 0.3, 0.05);
    m.ball(-0.112, 0.002, 0.0145, 0.0200, 0.0055, 0.0200, 28);
    m.paint(#e07848, 0.3, 0.05);
    for (i = 0; i < 4; i++) m.ball(-0.112 + 0.0125 * dcos(i * 90), -0.0022, 0.0145 + 0.0125 * dsin(i * 90), 0.0026, 0.0016, 0.0026, 10);
    // three buttons on a bow
    for (i = 0; i < 3; i++) { a = -48 + i * 48; m.paint((i == 1) ? #ffc830 : #fff0d0, 0.2, 0.06); m.ball(0.098 + 0.021 * dcos(a), 0.001, 0.0145 + 0.024 * dsin(a), 0.0082, 0.0060, 0.0082, 18); }
    // a handle along the top
    m.paint(#fff0d0, 0.3, 0.05);
    a = []; for (i = 0; i <= 16; i++) a[i] = [-0.058 * dcos(i * 11.25), 0.014, 0.054 + 0.024 * power(dsin(i * 11.25), 0.6), 0.0048];
    m.bar(a, 12);
    m.paint(#262632, 0.3, 0.05);
    for (i = 0; i < 2; i++) m.box(-0.118 + i * 0.012, -0.002, -0.031, -0.110 + i * 0.012, 0.004, -0.0275, 0.001);
    for (k = 0; k < 3; k++) for (i = 0; i < 3; i++) m.ball(0.106 + i * 0.007, 0.0005, -0.026 - k * 0.007, 0.0019, 0.0015, 0.0019, 8);
    m.paint(#80ff60, 0.3, 0.04, 3, 4);
    m.ball(-0.112, 0.0005, 0.043, 0.0022, 0.0015, 0.0022, 8);
    m.paint(#1c8878, 0.3, 0.05);
    m.box(-0.112, 0.008, 0.052, -0.080, 0.020, 0.061, 0.004); m.box(0.080, 0.008, 0.052, 0.112, 0.020, 0.061, 0.004);
    return m.done();
}
/// A gamepad, 0.15 m wide, its buttons up (z), the player at -y
function lr_model_pad(colour) {
    var m = new LrMesh(), i;
    m.paint(colour, 0.3, 0.05);
    m.box(-0.055, -0.026, -0.010, 0.055, 0.034, 0.010, 0.009);
    for (i = -1; i <= 1; i += 2) { m.ball(i * 0.050, 0.006, 0, 0.032, 0.036, 0.0135, 22); m.bar([[i * 0.056, 0, -0.002, 0.018], [i * 0.066, -0.034, -0.006, 0.0135], [i * 0.070, -0.050, -0.008, 0.009]], 14); }
    m.paint(#1c1c26, 0.3, 0.05);
    m.box(-0.065, 0.003, 0.008, -0.037, 0.011, 0.0175, 0.002); m.box(-0.055, -0.007, 0.008, -0.047, 0.021, 0.0175, 0.002);
    for (i = 0; i < 2; i++) { m.paint(i ? #ffd040 : #f4f4f8, 0.2, 0.06); m.bar([[0.043 + i * 0.016, 0.000 + i * 0.013, 0.006, 0.0068], [0.043 + i * 0.016, i * 0.013, 0.0175, 0.0062]], 16); }
    m.paint(#1c1c26, 0.35);
    m.box(-0.014, 0.008, 0.008, -0.003, 0.012, 0.012, 0.001); m.box(0.003, 0.008, 0.008, 0.014, 0.012, 0.012, 0.001);
    return m.done();
}
/// A console for the living room and the cartridge that goes into it
function lr_model_console() {
    var m = new LrMesh(), i;
    m.paint(#e4e0d8, 0.38, 0.05);
    m.box(-0.165, -0.105, 0, 0.165, 0.105, 0.045, 0.010); m.box(-0.155, -0.080, 0.040, 0.155, 0.100, 0.068, 0.012);
    m.paint(#5a4a9c, 0.35, 0.05);
    m.box(-0.150, -0.110, 0.012, 0.150, -0.100, 0.036, 0.003);
    m.paint(#15151c, 0.3);
    m.box(-0.062, 0.000, 0.060, 0.062, 0.030, 0.0695, 0.001);                      // the slot
    m.box(-0.120, -0.112, 0.018, -0.080, -0.104, 0.030, 0.002); m.box(-0.070, -0.112, 0.018, -0.030, -0.104, 0.030, 0.002);
    m.paint(#e8405a, 0.3, 0.05); m.box(-0.140, -0.066, 0.066, -0.095, -0.040, 0.076, 0.003);
    m.paint(#40a0e8, 0.3, 0.05); m.box(0.095, -0.066, 0.066, 0.140, -0.040, 0.076, 0.003);
    m.paint(#a8a498, 0.5);
    for (i = 0; i < 9; i++) m.box(-0.06 + i * 0.014, 0.050, 0.066, -0.054 + i * 0.014, 0.092, 0.0705, 0.001);
    return m.done();
}
function lr_model_cartridge() {
    var m = new LrMesh();
    m.paint(#3a3a48, 0.35, 0.05);
    m.box(-0.056, -0.010, 0, 0.056, 0.010, 0.095, 0.004);
    m.paint(#1860d0, 0.35, 0.05); m.box(-0.045, -0.0118, 0.030, 0.045, -0.009, 0.088, 0.001);
    m.paint(#ffffff, 0.4); m.ball(-0.012, -0.012, 0.060, 0.014, 0.001, 0.009, 14); m.ball(0.006, -0.012, 0.064, 0.016, 0.001, 0.012, 14); m.ball(0.020, -0.012, 0.059, 0.012, 0.001, 0.008, 14);
    m.paint(#ffd040, 0.4); m.ball(0.030, -0.012, 0.078, 0.007, 0.001, 0.007, 12);
    m.paint(#50c040, 0.4); m.box(-0.045, -0.0124, 0.030, 0.045, -0.010, 0.042, 0.0005);
    return m.done();
}
/// Somebody on the sofa of the living room, at x, holding something with both hands
function lr_on_sofa(P, px, t, hold, busy, look = 0, nod = 6) {
    return { at: [px, -1.94, 0.500], turn: 0, lean: 6 + dsin(t * 60 + px * 99) + busy, roll: 1.4 * dsin(t * 47 + px * 200), look: look, nod: nod,
        hands: [[hold[0] - hold[3], hold[1], hold[2]], [hold[0] + hold[3], hold[1], hold[2]]], feet: [[px - 0.075, -1.53, 0.285 + 0.012 * dsin(t * 130)], [px + 0.075, -1.53, 0.285 + 0.012 * dsin(t * 110 + 60)]],
        grip: 0, blink: P.wink(t + 40 + px * 7), brow: 0.003 * busy, toes: [12, 12] };
}

/// The rooms. make() gives { stage, machines, ... }; step(E, t, dt) moves what moves; way: the camera, [second, eye, target, angle, sharp, blur].
/// close: the camera while somebody plays
function lr_rooms() {
    static rooms = undefined;
    if (rooms != undefined) return rooms;
    rooms = [
        { key: "handheld", title: "Handheld", help: "The game runs on a small console that somebody holds. Arrows walk, Z jumps, X hits", long: 9, close: [0, -0.42, -1.755, 0.850, -0.42, -1.665, 0.735, 52, 0.14, 0],
          make: function() {
            var E = { machines: [lr_room_machine("panda", 0, 60)] }, m = E.machines[0], S = lr_living_room({ picture: -1 });
            E.stage = S; S.ambient = [0.120, 0.120, 0.165]; S.lines[0].light = lr_light(#ffa050, 0.9);
            m.metres = [0.152, 0.0855]; m.bright = 1.7; m.dots = 0.5;
            E.shell = S.add(lr_model_handheld()); E.glass = S.add(lr_model_tube(0.152, 0.0855, 0), 0, 0, 0, 0, { glass: true, show: m });
            m.screen = lr_room_light(0, -1.7, 0.8, 0.076, 0.043, 0, -0.8, 0.6); S.screens = [m.screen, lr_room_light(0.9, -1.0, 2.1, 0.45, 0.35, -0.55, -0.35, -0.75)]; S.screens[1].light = [5.0, 3.6, 2.3]; m.gain = 10;
            E.person = S.person; E.tip = [0, 0]; E.push = 0;
            return E;
          },
          step: function(E, t, dt) {
            var m = E.machines[0], S = E.stage, b = m.bits, k = 1 - exp(-dt * 16), px = -0.42;
            E.tip = [lerp(E.tip[0], ((b >> LibretroJoypad.Right) & 1) - ((b >> LibretroJoypad.Left) & 1), k), 0];
            E.push = lerp(E.push, ((b >> LibretroJoypad.A) & 1) | ((b >> LibretroJoypad.B) & 1), k);
            var at = [px + 0.004 * E.tip[0], -1.665, 0.735 - 0.005 * E.push + 0.004 * dsin(t * 70)], back = 38 + 1.5 * dsin(t * 55), r = [dcos(2.5 * E.tip[0]), 0, -dsin(2.5 * E.tip[0])], f = [0, dcos(back), -dsin(back)], u;
            // in the film the arms go out to the side, so the camera sees the screen past the head
            var out = (E[$ "film"] ?? false) ? lr_smooth(3.9, 6.2, t) : 0, ct = dcos(24 * out), st = dsin(24 * out);
            at = lr_v_add(at, [0.12, 0.03, 0.08], out); r = [r[0] * ct, r[0] * st, r[2]]; f = [-f[1] * st, f[1] * ct, f[2]]; u = lr_v_cross(r, f);
            E.at = at; E.n = [-f[0], -f[1], -f[2]];
            E.shell.matrix = lr_basis(at, r, f, u); E.glass.matrix = lr_basis(lr_v_add(at, f, -0.0012), r, f, u);
            m.screen.x = at[0]; m.screen.y = at[1] + E.n[1] * 0.01; m.screen.z = at[2] + E.n[2] * 0.01; m.screen.nx = E.n[0]; m.screen.ny = E.n[1]; m.screen.nz = E.n[2];
            var w = lr_on_sofa(S.person, px, t, [at[0], at[1] - 0.030, at[2] - 0.012, 0.152], 1.5 * E.push, -12 * out, 24);
            w.hands[0][1] -= 0.152 * st; w.hands[1][1] += 0.152 * st; w.hands[1][0] -= 0.046 * out; w.hands[1][2] -= 0.030 * out; w.roll -= 5 * out;
            S.person.put(w);
          },
          way: [[0, -0.435, -1.750, 0.838, -0.42, -1.665, 0.735, 50, 0.13, 0], [3.5, -0.407, -1.746, 0.844, -0.42, -1.665, 0.735, 50, 0.135, 0], [3.9, -0.390, -1.742, 0.850, -0.42, -1.665, 0.736, 50, 0.14, 0], [4.6, -0.200, -1.740, 0.980, -0.38, -1.655, 0.755, 43, 0.32, 0.2], [5.2, -0.08, -1.92, 1.18, -0.33, -1.65, 0.79, 34, 0.52, 0.3], [6.6, 0.01, -2.13, 1.46, -0.325, -1.66, 0.812, 17.5, 0.88, 0.3], [9, 0.01, -2.15, 1.48, -0.325, -1.66, 0.812, 16, 0.90, 0.3]] },

        { key: "console", title: "TV and console", help: "A cartridge goes in, and the core starts. Arrows move, Z flies, X dashes", long: 9, close: [0, -0.10, -0.95, 0.96, -0.10, 0.3, 0.88, 46, 1.2, 0],
          make: function() {
            var E = { machines: [lr_room_machine("tobu", 0, 60)] }, m = E.machines[0], S = lr_living_room(m), i;
            E.stage = S; m.screen = S.screen; m.gain = 2.0; m.bright = 1.35;
            var t = new LrMesh();
            t.paint(#a06838, 0.3, 0.05, 6); t.box(-0.34, -0.72, 0.215, 0.34, -0.26, 0.24, 0.006);
            t.paint(#603818, 0.4, 0.05); for (i = 0; i < 4; i++) t.bar([[((i & 1) ? 0.29 : -0.29), ((i & 2) ? -0.31 : -0.67), 0.22, 0.016], [((i & 1) ? 0.31 : -0.31), ((i & 2) ? -0.29 : -0.69), 0, 0.011]], 10);
            S.add(t.done());
            array_push(S.boxes, { x: 0, y: -0.49, z: 0.228, turn: 0, w: 0.34, d: 0.23, h: 0.012 });
            S.add(lr_model_console(), -0.02, -0.50, 0.24);
            // the lead to the gamepad
            var lead = new LrMesh(), q = [], u; lead.paint(#202028, 0.5);
            for (i = 0; i <= 30; i++) { u = i / 30; q[i] = [-0.12 - 0.30 * u + 0.10 * dsin(u * 540), lerp(-0.62, -1.62, u), (u < 0.12) ? lerp(0.265, 0.03, power(u / 0.12, 2)) : ((u > 0.9) ? lerp(0.03, 0.69, (u - 0.9) * 10) : 0.03), 0.0032]; }
            lead.bar(q, 6); S.add(lead.done());
            E.cart = S.add(lr_model_cartridge());
            var on = function(colour, own) { var l = new LrMesh(); l.paint(colour, 0.3, 0.04, 3, own); l.ball(0, 0, 0, 0.005, 0.003, 0.005, 10); return l.done(); };
            E.led_off = S.add(on(#a01010, 1), 0.115, -0.611, 0.264); E.led_on = S.add(on(#50ff70, 6), 0.115, -0.611, 0.264); 
            E.pad = S.add(lr_model_pad(#5a4a9c)); E.push = 0; E.tip = 0;
            return E;
          },
          step: function(E, t, dt) {
            var m = E.machines[0], S = E.stage, px = -0.42, k = 1 - exp(-dt * 16), b = m.bits;
            var fall = lr_smooth(0.75, 1.5, t), near = 1 - lr_smooth(-0.3, 0.9, t), z = lerp(0.40, 0.262, fall * fall) + 0.03 * near, turn = 70 * near;
            E.cart.matrix = matrix_build(-0.02 + 0.20 * near, -0.485 - 0.10 * near, z, 0, 0, turn, 1, 1, 1);
            m.halted = (t < 1.75); m.faded = lr_smooth(1.75, 2.25, t);
            E.led_on.hidden = t < 1.62; E.led_off.hidden = !E.led_on.hidden;
            E.tip = lerp(E.tip, ((b >> LibretroJoypad.Right) & 1) - ((b >> LibretroJoypad.Left) & 1), k); E.push = lerp(E.push, ((b >> LibretroJoypad.A) & 1) | ((b >> LibretroJoypad.B) & 1), k);
            var at = [px, -1.66, 0.70 - 0.006 * E.push];
            E.pad.matrix = matrix_build(at[0], at[1], at[2], 14, 5 * E.tip, -4 * E.tip, 1, 1, 1);
            S.person.put(lr_on_sofa(S.person, px, t, [at[0], at[1] - 0.030, at[2] - 0.004, 0.080], 2 * E.push, 14 + 2 * E.tip, 3));
          },
          way: [[0, -0.26, -1.00, 0.52, -0.01, -0.45, 0.37, 44, 0.60, 1.5], [1.5, -0.22, -0.98, 0.50, -0.01, -0.45, 0.33, 44, 0.58, 1.5], [2.9, -0.12, -1.10, 0.78, -0.06, 0.20, 0.86, 50, 1.3, 0.6], [5.2, 0.30, -1.95, 1.18, -0.12, 0.1, 0.80, 50, 2.0, 0.6], [9, 0.62, -2.75, 1.40, -0.18, -0.4, 0.74, 46, 2.9, 0.8]] },

        { key: "two", title: "Two players", help: "Player 1: arrows. Player 2: W A S D or the second gamepad. Paint more tiles than the other", long: 8.5, close: [0, 0, -1.08, 0.98, 0, 0.35, 0.96, 46, 1.4, 0],
          make: function() {
            var E = { machines: [lr_room_machine("paint", 0, 150)] }, m = E.machines[0], S = lr_living_room(m, true), i;
            E.stage = S; m.screen = S.screen; m.gain = 6; m.bright = 1.35; m.dots = 0.25; S.ambient = [0.075, 0.082, 0.125];
            S.person.show(false);
            E.players = [new LrPerson(S, #d82838, #2c3040, #50301c), new LrPerson(S, #1880e0, #3a3430, #181c30, #a87050)];
            E.pads = [S.add(lr_model_pad(#e03040)), S.add(lr_model_pad(#2090f0))];
            E.tips = [[0, 0], [0, 0]];
            return E;
          },
          step: function(E, t, dt) {
            var m = E.machines[0], S = E.stage, k = 1 - exp(-dt * 14), i;
            for (i = 0; i < 2; i++) {
                var b = i ? m.bits2 : m.bits, px = i ? 0.30 : -0.30, q = E.tips[i], P = E.players[i];
                q[0] = lerp(q[0], ((b >> LibretroJoypad.Right) & 1) - ((b >> LibretroJoypad.Left) & 1), k); q[1] = lerp(q[1], ((b >> LibretroJoypad.Up) & 1) - ((b >> LibretroJoypad.Down) & 1), k);
                var at = [px + 0.02 * q[0], -1.65, 0.70 + 0.015 * q[1]];
                E.pads[i].matrix = matrix_build(at[0], at[1], at[2], 16 + 10 * q[1], 14 * q[0], -8 * q[0], 1, 1, 1);
                var w = lr_on_sofa(P, px, t, [at[0], at[1] - 0.030, at[2] - 0.004, 0.080], 1 + abs(q[0]), (i ? 6 : -6) - 5 * q[0], 2);
                w.roll += 5 * q[0];
                P.put(w);
            }
          },
          way: [[0, 0.0, -0.95, 0.94, 0.0, -1.95, 0.80, 50, 0.95, 1.2], [2.6, -0.62, -0.88, 0.98, 0.0, -1.9, 0.78, 50, 1.15, 1.2], [4.4, -1.48, -1.75, 1.22, 0.05, -1.2, 0.80, 52, 1.4, 0.8], [6.3, -0.70, -3.05, 1.60, 0.0, 0.1, 0.90, 48, 2.7, 0.5], [8.5, 0.0, -3.15, 1.60, 0.0, 0.3, 0.90, 46, 3.2, 0.4]] },

        { key: "wall", title: "Wall of screens", help: "Twelve cores at once, each with its own game and memory. Arrows and Z play one of them, SPACE goes to the next", long: 8,
          make: function() {
            var list = [["panda", 0, 200], ["tobu", 0, 300], ["nib", 0, 500], ["paint", 0, 500],   ["tobu", 1, 260], ["nib", 1, 900], ["panda", 1, 60], ["train", 0, 2500],   ["paint", 0, 1100], ["panda", 2, 100], ["train", 0, 1500], ["tobu", 2, 700]];
            var E = { machines: [] }, S = new LrStage(), i, frame = new LrMesh(), walls = new LrMesh();
            E.stage = S; S.wet = 0.62; S.thick = 0.020; S.floor_model = lr_model_floor(-6, 0, 6, 6.2); S.ambient = [0.006, 0.006, 0.010];
            walls.paint(#1a1c2c, 0.6, 0.04, 8);
            walls.quad([-6, 6.0, 4], [6, 6.0, 4], [6, 6.0, 0], [-6, 6.0, 0], 0, 0, 12, 4);
            S.add(walls.done());
            for (i = 0; i < 12; i++) {
                var m = lr_room_machine(list[i][0], list[i][1], list[i][2]), row = i div 4, tall = 0.70, c;
                array_push(E.machines, m);
                m.wide = (m.game.core == "tic80") ? 1.244 : 0.778;
                m.dots = 0.8; m.bright = (m.game.bot == "nib" || m.game.bot == "train") ? 2.0 : 1.4;
                m.metres = [m.wide, tall];
            }
            for (var row = 0; row < 3; row++) {
                var whole = 0, x0, k; for (k = 0; k < 4; k++) whole += E.machines[row * 4 + k].wide + 0.07;
                x0 = -whole / 2 + 0.035;
                for (k = 0; k < 4; k++) {
                    m = E.machines[row * 4 + k];
                    var cx = x0 + m.wide / 2, cz = 2.36 - row * 0.80;
                    frame.paint(#101016, 0.25, 0.08); frame.box(cx - m.wide / 2 - 0.028, 5.84, cz - 0.378, cx + m.wide / 2 + 0.028, 6.0, cz + 0.378, 0.012);
                    S.add(lr_model_tube(m.wide, 0.70, 0), cx, 5.836, cz, 0, { glass: true, show: m });
                    m.screen = lr_room_light(cx, 5.80, cz, m.wide / 2, 0.35, 0, -1, 0); m.gain = 2.2;
                    if (row * 4 + k != 4 && row * 4 + k != 3) array_push(S.screens, m.screen);
                    m.middle = [cx, 5.836, cz];
                    x0 += m.wide + 0.07;
                }
            }
            S.add(frame.done());
            E.now = 6; E.person = new LrPerson(S);
            array_push(S.boxes, { x: 0, y: 3.4, z: 0.45, turn: 0, w: 0.13, d: 0.10, h: 0.45 });
            return E;
          },
          step: function(E, t, dt) {
            var w = E.person.walk(0, 3.4, 0, 0, 0, t);
            w.look = 24 * dsin(t * 38); w.nod = -10;
            E.person.put(w);
          },
          way: [[0, 0.42, 5.30, 1.56, 0.42, 5.84, 1.56, 56, 0.55, 0], [1.0, 0.42, 5.26, 1.56, 0.42, 5.84, 1.56, 56, 0.55, 0], [3.6, -0.35, 3.75, 1.54, 0.1, 5.84, 1.56, 60, 2.2, 0], [5.8, -0.85, 2.1, 1.22, 0, 5.84, 1.44, 58, 3.8, 0], [8, -0.60, 1.35, 1.12, 0, 5.84, 1.40, 56, 4.5, 0]] },

        { key: "light", title: "Picture as light", help: "Only the picture lights this room: nine lamps take their colours from its nine parts. SPACE changes the game", long: 9, close: [0, 0.10, 0.95, 1.50, -3.13, 1.10, 1.60, 50, 3.2, 0],
          make: function() {
            var E = { machines: [lr_room_machine("paint", 0, 420), lr_room_machine("panda", 0, 560), lr_room_machine("nib", 0, 900)], now: 0 }, S = new LrStage(), i, k, q = new LrMesh();
            E.stage = S; S.wet = -9; S.mirror = false; S.thick = 0.045; S.ambient = [0.003, 0.003, 0.004];
            q.paint(#e8e8e8, 0.8, 0.03);
            q.quad([-3.2, 4, 3.2], [3.2, 4, 3.2], [3.2, 4, 0], [-3.2, 4, 0]); q.quad([-3.2, -3, 3.2], [-3.2, 4, 3.2], [-3.2, 4, 0], [-3.2, -3, 0]); q.quad([3.2, 4, 3.2], [3.2, -3, 3.2], [3.2, -3, 0], [3.2, 4, 0]);
            q.quad([-3.2, -3, 3.2], [3.2, -3, 3.2], [3.2, 4, 3.2], [-3.2, 4, 3.2]);
            q.paint(#e8e8e8, 0.22, 0.06);
            q.quad([-3.2, 4, 0], [-3.2, -3, 0], [3.2, -3, 0], [3.2, 4, 0]);
            q.paint(#f4f4f4, 0.55, 0.05);
            // white things: a ball, a stair, a column, an arch, a cone, a box to stand on
            q.ball(-1.15, 0.35, 0.36, 0.36, 0.36, 0.36, 40);
            for (i = 0; i < 4; i++) q.box(0.95 + i * 0.26, 2.35, 0, 2.30, 3.35, 0.24 + i * 0.24, 0.012);
            q.turned(-1.75, 3.15, [[0.30, 0], [0.30, 0.10], [0.22, 0.16], [0.19, 0.30], [0.17, 1.75], [0.21, 1.86], [0.30, 1.93], [0.30, 2.03], [0, 2.03]], 32);
            q.turned(0.55, 0.45, [[0.26, 0], [0.002, 0.70]], 36);
            var arch = []; for (i = 0; i <= 20; i++) arch[i] = [1.55 + dcos(i * 9) * 0.36, 1.30 + dcos(i * 9) * 0.22, 0.60 + dsin(i * 9) * 0.42, 0.095];
            arch = array_concat([[1.91, 1.52, 0, 0.095]], arch, [[1.19, 1.08, 0, 0.095]]); q.bar(arch, 18);
            q.box(-0.32, 1.65, 0, 0.10, 2.07, 0.36, 0.02);
            q.paint(#0c0c10, 0.3); q.box(-3.2, -0.62, 0.62, -3.14, 2.82, 2.58, 0.01);
            S.add(q.done());
            E.look_at = { picture: -1, dots: 0.15, bright: 1.6, part: [0, 0, 1, 1], flat: 0, warm: 1, noise: 0.008, metres: [3.34, 1.88], tint_low: [0, 0, 0, 0], tint_mid: [0.5, 0.5, 0.5, 1], tint_high: [1, 1, 1, 1] };
            S.add(lr_model_tube(3.34, 1.88, 0), 0, 0, 0, 0, { glass: true, show: E.look_at });
            array_last(S.things).matrix = lr_basis([-3.135, 1.10, 1.60], [0, 1, 0], [-1, 0, 0], [0, 0, 1]);
            for (k = 0; k < 3; k++) for (i = 0; i < 3; i++) array_push(S.screens, lr_room_light(-3.10, 1.10 + (i - 1) * 1.113, 1.60 + (1 - k) * 0.627, 0.556, 0.313, 1, 0, 0));
            S.boxes = [{ x: 1.62, y: 2.85, z: 0.36, turn: 0, w: 0.66, d: 0.48, h: 0.36 }, { x: -0.11, y: 1.86, z: 0.18, turn: 0, w: 0.2, d: 0.2, h: 0.18 }, { x: -1.75, y: 3.15, z: 1.0, turn: 0, w: 0.18, d: 0.18, h: 1.0 }];
            S.balls = [[-1.15, 0.35, 0.36, 0.36], [0.55, 0.45, 0.18, 0.18]];
            E.person = new LrPerson(S, #f4f4f4, #f0f0f0, #f0f0f0, #f8f8f8);
            array_push(S.boxes, { x: -0.11, y: 1.86, z: 0.80, turn: 0, w: 0.10, d: 0.10, h: 0.40 });
            E.parts = [];
            for (i = 0; i < 9; i++) E.parts[i] = [0, 0, 0];
            return E;
          },
          step: function(E, t, dt) {
            var S = E.stage, i, k, c, m, w = E.person.walk(-0.11, 1.86, 78, 0, 0, t);
            if (E[$ "film"]) E.now = min(2, floor(t / 3.0));
            for (i = 0; i < 3; i++) E.machines[i].halted = (i != E.now);
            m = E.machines[E.now];
            E.look_at.picture = m.picture;
            var was = lr_nine_parts(m), boost = (m.game.bot == "nib") ? 14.0 : 4.2;
            c = 1 - exp(-dt * 22);
            for (i = 0; i < 9; i++) for (k = 0; k < 3; k++) { E.parts[i][k] = lerp(E.parts[i][k], was[i][k], c); S.screens[i].light[k] = E.parts[i][k] * boost; }
            w.at[2] += 0.36; for (i = 0; i < 2; i++) { w.feet[i][2] += 0.36; w.hands[i][2] += 0.36; }
            w.nod = -6; w.look = 6 * dsin(t * 40);
            E.person.put(w);
          },
          way: [[0, 2.35, -1.95, 1.30, -1.05, 1.75, 0.98, 60, 4.4, 0], [4.5, 1.75, -2.25, 1.38, -1.00, 1.80, 0.98, 60, 4.4, 0], [9, 0.95, -2.45, 1.46, -0.90, 1.85, 0.98, 60, 4.4, 0]] },
    ];
    return rooms;
}
/// The colours of the picture's nine parts, as light
function lr_nine_parts(m) {
    var out = [], i, k, a, r, g, b, c, at, w = libretro_video_get_width(m.core), h = libretro_video_get_height(m.core);
    if (m.pixels < 0 || buffer_get_size(m.pixels) < w * h * 4) { for (i = 0; i < 9; i++) out[i] = [0, 0, 0]; return out; }
    for (i = 0; i < 9; i++) {
        r = 0; g = 0; b = 0;
        for (k = 0; k < 24; k++) {
            at = (floor(((i div 3) + ((k div 6) + 0.5) / 4) * h / 3) * w + floor(((i mod 3) + ((k mod 6) + 0.2 + 0.5 * ((k div 6) & 1)) / 6) * w / 3)) * 4;
            c = buffer_peek(m.pixels, at, buffer_u8); r += c * c; c = buffer_peek(m.pixels, at + 1, buffer_u8); g += c * c; c = buffer_peek(m.pixels, at + 2, buffer_u8); b += c * c;
        }
        a = 24 * 65025;
        // a little more colour than the average has, as the eye sees it
        r /= a; g /= a; b /= a; c = r * 0.3 + g * 0.55 + b * 0.15;
        out[i] = [max(0, lerp(c, r, 1.7)), max(0, lerp(c, g, 1.7)), max(0, lerp(c, b, 1.7))];
    }
    return out;
}
