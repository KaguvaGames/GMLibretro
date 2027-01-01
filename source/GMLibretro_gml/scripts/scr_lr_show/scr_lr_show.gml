// Films of the arcade, for whoever makes them: GMLIBRETRO_SHOW=film (or the name of one shot) saves every picture as a PNG
// in the save folder. All of it runs live; only the camera, the walk and which bot plays are written down here.

/// keys: [[second, eye x, y, z, target x, y, z, angle, sharp at, blur], ...], a soft way through all of them
function lr_way(keys, t) {
    var n = array_length(keys), i = 0, k, out = [];
    if (t <= keys[0][0]) return keys[0];
    if (t >= keys[n - 1][0]) return keys[n - 1];
    while (i < n - 2 && t > keys[i + 1][0]) i++;
    var b = keys[i], c = keys[i + 1], h = c[0] - b[0], u = (t - b[0]) / h;
    var h00 = (1 + 2 * u) * (1 - u) * (1 - u), h10 = u * (1 - u) * (1 - u), h01 = u * u * (3 - 2 * u), h11 = u * u * (u - 1);
    for (k = 0; k < array_length(b); k++) {
        var m0 = (i > 0) ? (c[k] - keys[i - 1][k]) / (c[0] - keys[i - 1][0]) * h : 0, m1 = (i < n - 2) ? (keys[i + 2][k] - b[k]) / (keys[i + 2][0] - b[0]) * h : 0;
        out[k] = h00 * b[k] + h10 * m0 + h01 * c[k] + h11 * m1;
    }
    return out;
}
function lr_aim(S, c) {
    S.eye = [c[1], c[2], c[3]]; S.target = [c[4], c[5], c[6]]; S.fov = c[7];
    S.sharp = max(0.05, c[8]); S.blur = c[9];
}

/// The shots. at: where Libbet's bot is when it begins; step(A, t, dt): the camera and who does what
function lr_shots() {
    static near_screen = function(m, d, across = 0, up = 0) { return [m.middle[0] + across, m.middle[1] + m.way[1] * d, m.middle[2] + m.way[2] * d + up]; };
    static shots = undefined;
    if (shots != undefined) return shots;
    shots = {
        big: { long: 9.5, at: 0, hear: 4, step: function(A, t) {
            var m = A.machines[4], a = lr_shots_near(m, 0.29), b = lr_shots_near(m, 0.50, -0.02), q = m.middle;
            lr_aim(A.stage, lr_way([[0, a[0], a[1], a[2], q[0], q[1], q[2], 50, 0.25, 0], [1.3, a[0], a[1], a[2] + 0.004, q[0], q[1], q[2], 50, 0.25, 0], [3.0, b[0], b[1] - 0.35, b[2] + 0.02, q[0], q[1], q[2] - 0.02, 50, 1, 0.4], [6.0, -1.5, 1.7, 1.62, 0.35, 5.6, 1.25, 52, 4, 1], [9.5, -1.6, 1.5, 1.64, 0.35, 5.6, 1.25, 52, 4.2, 1]], t));
        } },
        row: { long: 5.0, at: 0, step: function(A, t) {
            lr_aim(A.stage, lr_way([[0, -5.0, 4.2, 1.50, -3.4, 5.75, 1.28, 54, 1.8, 2], [2.5, -1.9, 4.15, 1.46, -0.6, 5.75, 1.27, 54, 1.8, 2], [5.0, 2.15, 3.35, 1.52, 4.35, 6.2, 1.30, 54, 3.0, 1.5]], t));
        } },
        sit: { long: 4.2, at: 500, who: true, step: function(A, t) {
            var P = A.person, m = A.machines[1], seat = [m.x - 0.02, m.y - m.seat], a = [-1.55, 3.7], b = [seat[0] + 0.05, seat[1] - 0.30], far = point_distance(a[0], a[1], b[0], b[1]), s = min(far, t * 0.95), k = s / far, way = darctan2(a[0] - b[0], b[1] - a[1]);
            var slow = lr_smooth(far, far - 0.25, s), turn = way * (1 - lr_smooth(far - 0.45, far, s)), w = P.walk(lerp(a[0], b[0], k), lerp(a[1], b[1], k), turn, s, slow, t), u = clamp((t - far / 0.95 - 0.05) / 0.55, 0, 1);
            if (u > 0) { w = P.mix(w, P.sit(m, t, 0), lr_smooth(0, 1, u)); var hop = dsin(u * 180) * 0.10; w.at[2] += hop; w.feet[0][2] += hop * 0.8; w.feet[1][2] += hop; }
            P.put(w);
            lr_aim(A.stage, lr_way([[0, -5.0, 3.75, 1.45, -2.6, 4.9, 0.90, 46, 2.6, 2.5], [4.2, -4.55, 4.15, 1.42, -3.05, 5.2, 1.08, 44, 1.9, 3]], t));
        } },
        hands: { long: 3.0, at: 700, who: true, step: function(A, t) {
            A.person.put(A.person.sit(A.machines[1], t + 5, 0.3));
            lr_aim(A.stage, lr_way([[0, -2.74, 5.30, 1.27, -3.34, 5.43, 1.06, 42, 0.52, 4], [3, -2.72, 5.18, 1.34, -3.30, 5.46, 1.09, 42, 0.60, 4]], t));
        } },
        face: { long: 2.4, at: 860, who: true, step: function(A, t) {
            A.person.put(A.person.sit(A.machines[1], t + 9, 0.6));
            lr_aim(A.stage, lr_way([[0, -2.86, 5.52, 1.40, -3.22, 5.08, 1.20, 46, 0.55, 5], [2.4, -2.98, 5.54, 1.40, -3.24, 5.08, 1.21, 46, 0.52, 5]], t));
        } },
        shoulder: { long: 2.6, at: 1062, who: true, step: function(A, t) {
            A.person.put(A.person.sit(A.machines[1], t + 12, 0.8));
            lr_aim(A.stage, lr_way([[0, -2.92, 4.62, 1.56, -3.24, 5.6, 1.32, 40, 1.0, 3], [2.6, -3.0, 4.78, 1.52, -3.24, 5.6, 1.33, 38, 0.86, 3]], t));
        } },
        door: { long: 4.6, at: 1118, who: true, step: function(A, t) {
            A.person.put(A.person.sit(A.machines[1], t + 14, 0.8));
            lr_aim(A.stage, lr_way([[0, 2.2, 3.5, 1.72, 6, 3.95, 1.75, 46, 3.6, 1], [1.6, 2.6, 3.6, 1.68, 6, 3.95, 1.66, 46, 3.4, 1], [4.6, 5.5, 3.93, 1.50, 8.4, 3.95, 0.75, 56, 3, 1]], t));
        } },
        magic: { long: 4.4, at: 200, who: true, open: true, step: function(A, t) {
            var s = min(1.75, t * 0.85), w = A.person.walk(6.3 + s, 3.0 - s * 0.16, -95 - 45 * lr_smooth(1.3, 1.8, s), s, lr_smooth(1.75, 1.5, s), t);
            if (w.at[0] > 6.6) { var up = 0.055 * lr_smooth(6.6, 6.75, w.at[0]); w.at[2] += up; w.feet[0][2] += up; w.feet[1][2] += up; w.hands[0][2] += up; w.hands[1][2] += up; }
            w.look = -20 * lr_smooth(1, 2.2, t); w.nod = 14;
            A.person.put(w);
            lr_aim(A.stage, lr_way([[0, 6.62, 5.7, 1.05, 8.6, 3.7, 0.45, 60, 2.4, 1], [4.4, 6.75, 5.9, 2.35, 8.7, 3.75, 0.15, 60, 3, 1]], t));
        } },
        tv: { long: 6.6, at: 330, open: true, living: true, step: function(A, t) {
            var P = A.person, m = A.machines[1];
            P.put(P.sit(m, t, 0.5));
            lr_aim(A.stage, lr_way([[0, 4.7, 0.9, 1.75, -2.6, 5.4, 1.15, 58, 6, 0], [6.6, 4.1, 1.1, 1.72, -2.9, 5.4, 1.15, 58, 6, 0]], t));
            var R = A.living, q = R.middle, k = 0.4 * dsin(t * 50);
            R.person.put({ at: [-0.42, -1.98, 0.60], turn: -2, lean: -9, roll: k, look: 2 * dsin(t * 40), nod: 2, hands: [[-0.56, -1.72, 0.62], [-0.28, -1.72, 0.62]], feet: [[-0.50, -1.50, 0.44], [-0.34, -1.50, 0.44]], grip: 0, blink: 1, brow: 0, toes: [0, 0] });
            lr_aim(R, lr_way([[0, q[0], q[1] - 0.40, q[2], q[0], q[1], q[2], 50, 0.4, 0], [0.8, q[0], q[1] - 0.405, q[2], q[0], q[1], q[2], 50, 0.4, 0], [3.2, 0.02, -1.15, 1.02, 0.0, 0.3, 0.92, 48, 1.5, 1], [6.6, 0.16, -3.25, 1.36, 0.10, 0.3, 0.88, 44, 3.5, 2]], t));
        } },
        // one feature each
        prize: { long: 8.0, at: 0, who: true, prize: true, hear: 6, step: function(A, t, dt) {
            var go = min(t * 0.72, 2.02), wx = -0.05 + go, wy = 4.18, P = A.person, k = lr_smooth(2.02, 1.85, go), turn = -90 + 78 * lr_smooth(1.82, 2.02, go), w = P.walk(wx, wy, turn, go, k, t);
            A.prize.take(wx + 0.10, wy);
            if (A.prize.unlocked) { w.nod = -14 * lr_smooth(0, 0.3, A.prize.open); var j = max(0, dsin(clamp((A.prize.open - 0.25) / 0.5, 0, 1) * 540)) * 0.10; w.at[2] += j; for (var i = 0; i < 2; i++) { w.feet[i][2] += j; w.hands[i][2] += j + 0.50 * lr_smooth(0.2, 0.4, A.prize.open) * (1 - lr_smooth(0.9, 1, A.prize.open) * 0.7); } }
            P.put(w);
            lr_aim(A.stage, lr_way([[0, 0.15, 1.95, 1.18, 0.55, 4.6, 0.80, 50, 2.4, 0.8], [2.8, 1.45, 1.75, 1.28, 1.90, 5.0, 0.95, 52, 2.6, 0.6], [4.6, 1.10, 1.70, 1.42, 1.98, 5.4, 1.05, 52, 3.6, 0.5], [8, 0.72, 2.75, 1.52, 1.98, 5.6, 1.14, 50, 3.0, 0.5]], t));
        } },
        sound: { long: 9.0, at: 330, mix: true, table: false, step: function(A, t, dt) {
            var c = lr_way([[0, -3.55, 2.55, 1.72, -3.15, 5.2, 0.62, 58, 2.7, 0.4], [9, 1.55, 2.55, 1.72, 1.95, 5.2, 0.62, 58, 2.7, 0.4]], t);
            lr_aim(A.stage, c);
            if (A.rings == undefined) A.rings = new LrRings(A, 0.85, 2.7);
            A.listen = [c[1] + 0.35, 4.3];
            A.rings.step(A.listen[0], A.listen[1], dt);
        } },
        blocks: { long: 9.0, at: 0, from: 330, hear: 3, step: function(A, t) {
            var m = A.machines[3], q = m.middle, a = lr_shots_near(m, 0.31), b = lr_shots_near(m, 0.9);
            lr_aim(A.stage, lr_way([[0, a[0], a[1], a[2], q[0], q[1], q[2], 50, 0.3, 0], [0.9, a[0], a[1] - 0.01, a[2], q[0], q[1], q[2], 50, 0.3, 0], [2.2, b[0] - 0.03, b[1] - 0.6, b[2] + 0.02, q[0], q[1], q[2] - 0.06, 50, 1.5, 0.3], [4.4, -1.55, 1.15, 1.62, -1.14, 3.7, 0.78, 50, 2.2, 0.5], [9, -0.62, 1.0, 1.66, -1.08, 3.6, 0.74, 50, 2.2, 0.5]], t));
        } },
        states: { long: 9.0, at: 0, kind: "same", hear: 3, step: function(A, t, dt) { lr_show_states(A, t, dt); } },
        rewind: { long: 8.0, at: 0, kind: "same", hear: 3, step: function(A, t, dt) { lr_show_rewind(A, t, dt); } },
        speeds: { long: 6.5, at: 0, kind: "same", hear: 3, step: function(A, t) {
            A.machines[2].speed_now = 0.25; A.machines[3].speed_now = 1; A.machines[4].speed_now = 4;
            lr_aim(A.stage, lr_way([[0, -1.12, 4.0, 1.50, -1.12, 5.7, 1.30, 50, 1.7, 1], [6.5, -1.12, 4.25, 1.46, -1.12, 5.7, 1.31, 50, 1.5, 1]], t));
        } },
        copies: { long: 9.0, at: 0, kind: "same", hear: 0, step: function(A, t) {
            if (t > 4.2 && !A.parted) { A.parted = true; var b = lr_arcade_bots().tobu, i; for (i = 0; i < 8; i++) A.machines[i].bot = lr_bot_mixed(A.machines[i], i); }
            lr_aim(A.stage, lr_way([[0, -3.6, 4.0, 1.50, -2.6, 5.7, 1.3, 52, 2, 1], [4.0, -0.75, 2.15, 1.62, -0.6, 5.7, 1.22, 60, 3.5, 1], [9.0, -0.45, 2.0, 1.60, -0.55, 5.7, 1.22, 60, 3.6, 1]], t));
        } },
        floor: { long: 8.0, at: 200, open: true, step: function(A, t) {
            A.person.show(false);
            lr_aim(A.stage, lr_way([[0, 6.7, 2.2, 0.75, 8.4, 4.0, 0.15, 58, 2, 2], [4, 6.9, 5.4, 1.5, 8.6, 3.9, 0.1, 58, 2.4, 1], [8, 7.6, 3.95, 2.75, 8.6, 3.95, 0, 64, 2.7, 0]], t));
        } },
    };
    return shots;
}
function lr_shots_near(m, d, across = 0) { return [m.middle[0] + across, m.middle[1] + m.way[1] * d, m.middle[2] + m.way[2] * d]; }

/// The same buttons as the bot, but each machine starts to press them at another time: from one game come many
function lr_bot_mixed(m, i) {
    var b = lr_arcade_bots().tobu[i mod 3].keys, out = [[1 + i * 5, (i & 1) ? (1 << LibretroJoypad.Left) : (1 << LibretroJoypad.Right)]], j;
    for (j = i; j < array_length(b); j++) array_push(out, b[j]);
    m.bot_at = 0; m.bot_left = 0;
    return out;
}

/// A glass card with the picture the machine shows now, and the state that belongs to it
function LrCard(A, m, with_edge = true) constructor {
    static model = lr_model_tube(0.40, 0.36, 0);
    static rim = function(colour, own) {
        var e = new LrMesh();
        e.paint(colour, 0.3, 0.04, 3, own);
        e.bar([[-0.20, 0, -0.18, 0.006], [0.20, 0, -0.18, 0.006], [0.20, 0, 0.18, 0.006], [-0.20, 0, 0.18, 0.006], [-0.20, 0, -0.18, 0.006]], 6);
        return e.done();
    };
    static edge_model = rim(#60f0ff, 4);
    show = { picture: surface_create(160, 144), dots: 0.2, bright: 0.85, part: [0, 0, 1, 1], flat: 1, warm: 1, noise: 0, metres: [0.4, 0.36], tint_low: m.tint_low, tint_mid: m.tint_mid, tint_high: m.tint_high };
    surface_copy(show.picture, 0, 0, m.picture);
    glass = A.stage.add(model, 0, 0, 0, 0, { glass: true, show: show });
    edge = A.stage.add(edge_model);
    state = libretro_state_save_new(m.core);
    bot_at = m.bot_at; bot_left = m.bot_left; bot_bit = m.bot_bit; time = 0;
    static put = function(p, turn, k) {
        var tc = dcos(turn), ts = dsin(turn);
        edge.matrix = lr_basis(p, [tc, -ts, 0], [ts, tc, 0], [0, 0, 1], k, k, k); glass.matrix = edge.matrix;
    };
    static hide = function(on) { edge.hidden = on; glass.hidden = on; };
    static clean = function() {
        hide(true);
        if (surface_exists(show.picture)) surface_free(show.picture);
        if (state >= 0) { buffer_delete(state); state = -1; }
    };
}

/// Three states are saved as glass cards; then nobody plays; then a card goes back and the game stands there again
function lr_show_states(A, t, dt) {
    var m = A.machines[3], S = A.stage, i, u;
    if (array_length(A.cards) < 3 && t >= 1.0 + array_length(A.cards) * 1.2) { array_push(A.cards, new LrCard(A, m)); array_last(A.cards).time = t; }
    for (i = 0; i < array_length(A.cards); i++) {
        var c = A.cards[i], from = [m.middle[0], m.middle[1] - 0.04, m.middle[2]], to = [m.x + 0.52, m.y - 0.60, 1.645 - i * 0.235], back = (i == 1) ? lr_smooth(6.2, 6.9, t) : 0;
        u = lr_smooth(0, 0.7, t - c.time) * (1 - back);
        var p = lr_v_mix(from, to, u); p[1] -= 0.30 * dsin(u * 180);
        c.put(p, 14 * u + 2 * dsin(t * 80 + i * 90) * u, lerp(1.05, 0.56, u));
        if (i == 1 && t >= 6.9) c.hide(true);
    }
    if (t > 4.2 && t < 6.9) m.bot = undefined;                      // nobody presses: the girl only bounces
    if (t >= 6.9 && !A.parted) {
        A.parted = true;
        libretro_state_load(m.core, A.cards[1].state, 0, buffer_get_size(A.cards[1].state));
        m.bot = A.bot; m.bot_at = A.cards[1].bot_at; m.bot_left = A.cards[1].bot_left; m.bot_bit = A.cards[1].bot_bit;
    }
    lr_aim(S, lr_way([[0, m.x + 0.05, 4.55, 1.50, m.x + 0.06, 5.7, 1.34, 50, 1.1, 0], [1.8, m.x + 0.26, 4.22, 1.50, m.x + 0.26, 5.7, 1.34, 50, 1.2, 1], [9, m.x + 0.22, 4.30, 1.49, m.x + 0.22, 5.7, 1.34, 50, 1.2, 1]], t));
}

/// A state is kept for every picture (a glass card shows every 12th); then they are loaded from the last to the first
function lr_show_rewind(A, t, dt) {
    var m = A.machines[3], S = A.stage, i, c, b;
    if (t < 4.0) {
        A.now += dt;
        array_push(A.kept, { time: A.now, state: libretro_state_save_new(m.core) });
        if (A.now >= array_length(A.cards) * 0.2 + 0.2) { c = new LrCard(A, m); c.time = A.now; array_push(A.cards, c); }
    }
    else if (t < 6.8 && array_length(A.kept) > 1) {
        m.halted = true;
        A.now -= dt;
        while (array_length(A.kept) > 1 && array_last(A.kept).time > A.now) { b = array_pop(A.kept); buffer_delete(b.state); }
        b = array_last(A.kept);
        libretro_state_load(m.core, b.state, 0, buffer_get_size(b.state));
        libretro_run(m.core, 1);                                    // a state has no picture: the core draws it
    }
    else if (m.halted) { m.halted = false; m.bot = [[50, 1 << LibretroJoypad.Left], [4, 1 << LibretroJoypad.A], [40, 1 << LibretroJoypad.Right], [4, 1 << LibretroJoypad.A], [50, 1 << LibretroJoypad.Left]]; m.bot_at = 0; m.bot_left = 0; }
    var stay = (t < 6.8) ? A.now : A.now + (t - 6.8) * 0.2;
    for (i = 0; i < array_length(A.cards); i++) {
        c = A.cards[i];
        var age = stay - c.time, u = clamp(age / 0.5, 0, 1);
        c.hide(age <= 0.02);
        if (age > 0.02) c.put([m.middle[0] + 0.30 * age + 0.24 * u, m.middle[1] - 0.05 - 0.28 * u + 0.02 * age, m.middle[2] + 0.02 * u + 0.055 * age], 52 * u, lerp(1.0, 0.72, u));
    }
    lr_aim(S, lr_way([[0, m.x + 0.02, 4.55, 1.50, m.x + 0.05, 5.7, 1.35, 48, 1.1, 1], [2.2, m.x + 0.30, 4.12, 1.50, m.x + 0.40, 5.7, 1.38, 50, 1.3, 1], [8, m.x + 0.36, 4.10, 1.52, m.x + 0.40, 5.7, 1.38, 50, 1.3, 1]], t));
}

/// The camera, the bots and the doors as they are when a shot begins
function lr_show_begin(A, name) {
    var s = lr_shots()[$ name], i;
    A.shot = s; A.shot_time = 0; A.parted = false; A.now = 0;
    if (A[$ "cards"] != undefined) { for (i = 0; i < array_length(A.cards); i++) A.cards[i].clean(); for (i = 0; i < array_length(A.kept); i++) buffer_delete(A.kept[i].state); }
    A.cards = []; A.kept = [];
    A.unlocked = s[$ "open"] ?? false; A.opened = A.unlocked ? 1 : 0; A.best = [23, 23];
    A.person.show(s[$ "who"] ?? false);
    if (s[$ "living"]) {
        A.person.show(true);
        A.living = lr_living_room({ picture: -1, dots: 0.35, bright: 1.25, part: [0.125, 0, 0.75, 1], flat: 0, warm: 1, noise: 0.012, metres: [0.66, 0.58], tint_low: [0, 0, 0, 0], tint_mid: [0.5, 0.5, 0.5, 1], tint_high: [1, 1, 1, 1] });
    }
    if (A[$ "living"] != undefined) { if (!s[$ "living"]) { A.living.clean(); A.living = undefined; } }
    if ((s[$ "kind"] ?? "") != "same") {
        A.machines[1].skip(s.at);
        // Tobu's levels have parts, with an empty picture in between: start where the next one is far away
        A.machines[0].skip(20); A.machines[2].skip(240); A.machines[4].skip(100); A.machines[5].skip(300); A.machines[6].skip(2400); A.machines[7].skip(600);
    }
    if (s[$ "from"] != undefined) A.machines[3].skip(s.from);
    if ((s[$ "kind"] ?? "") == "same") for (i = 0; i < 8; i++) {
        var m = A.machines[i];
        if (A[$ "bot"] == undefined) A.bot = m.bot;
        m.bot = A.bot; m.halted = false; m.speed_now = 1; m.skip(12);
    }
    for (i = 0; i < 40; i++) { A.machines[1].controls(1 / 60); }
    A.prize.away(!(s[$ "prize"] ?? false));
    if (A.rings != undefined) A.rings.show(false);
    if (A.blocks != undefined) A.blocks.show(s[$ "table"] ?? true);
    A.mix = s[$ "mix"] ?? false;
    // nothing is played: what one of the machines sounds like is kept for a WAV file
    A.hear = s[$ "hear"] ?? 1;
    for (i = 0; i < 8; i++) { A.machines[i].sound_mode = (i == A.hear || A.mix) ? LibretroAudioMode.Buffer : LibretroAudioMode.Off; libretro_audio_set_mode(A.machines[i].core, A.machines[i].sound_mode); }
    if (A.mix) for (i = 0; i < 8; i++) lr_show_drain(A.machines[i].core);
    if (A[$ "sound"] == undefined) A.sound = buffer_create(1 << 22, buffer_fixed, 1);
    A.sound_long = 44; A.sound_pictures = 0;
}

/// Takes the sound of one picture's time, or (name) writes all of it as a WAV file: 48000 Hz, 16 bits, stereo
function lr_show_sound(A, name = "") {
    if (name == "") {
        if (A[$ "mix"] ?? false) { lr_show_mix(A); return; }
        var n = libretro_audio_get_info(A.machines[A.hear].core).buffered * 2 + 64;
        if (buffer_get_size(A.sound) < A.sound_long + n * 4) buffer_resize(A.sound, (A.sound_long + n * 4) * 2);
        n = libretro_audio_read(A.machines[A.hear].core, A.sound, A.sound_long, n, 2, 48000);
        A.sound_long += max(0, n) * 4; A.sound_pictures++;
        n = 44 + A.sound_pictures * 3200 - A.sound_long;
        if (A.machines[A.hear].halted && n > 0)                     // a core that waits is silent
        {
            if (buffer_get_size(A.sound) < A.sound_long + n) buffer_resize(A.sound, (A.sound_long + n) * 2);
            buffer_fill(A.sound, A.sound_long, buffer_u8, 0, n); A.sound_long += n;
        }
        return;
    }
    var h = [[0, buffer_u32, 0x46464952], [4, buffer_u32, A.sound_long - 8], [8, buffer_u32, 0x45564157], [12, buffer_u32, 0x20746D66], [16, buffer_u32, 16], [20, buffer_u16, 1], [22, buffer_u16, 2],
        [24, buffer_u32, 48000], [28, buffer_u32, 192000], [32, buffer_u16, 4], [34, buffer_u16, 16], [36, buffer_u32, 0x61746164], [40, buffer_u32, A.sound_long - 44]];
    for (var i = 0; i < array_length(h); i++) buffer_poke(A.sound, h[i][0], h[i][1], h[i][2]);
    buffer_set_used_size(A.sound, A.sound_long);                    // the extension's bytes don't count by themselves
    buffer_save_ext(A.sound, name, 0, A.sound_long);
}

/// Throws away the sound that waits
function lr_show_drain(core) {
    var b = buffer_create(65536, buffer_fixed, 1);
    libretro_audio_read(core, b, 0, 16384, 2, 48000);
    buffer_delete(b);
}
/// All machines at once, each as loud and as far to a side as libretro_audio_set_position makes it for a listener at A.listen:
/// the extension's mixer plays on a device, so for the WAV file the same sums are done here
function lr_show_mix(A) {
    static one = buffer_create(800 * 4, buffer_fixed, 1);
    static ears = [];
    var n = 800, i, k, l = array_create(n, 0), r = array_create(n, 0), L = A[$ "listen"] ?? [0, 4];
    if (buffer_get_size(A.sound) < A.sound_long + n * 4) buffer_resize(A.sound, (A.sound_long + n * 4) * 2);
    for (i = 0; i < array_length(A.machines); i++) {
        var m = A.machines[i], got = libretro_audio_read(m.core, one, 0, n, 2, 48000), d = point_distance(L[0], L[1], m.x, m.y - 0.4);
        var g = sqr(1 - clamp((d - 0.85) / (2.7 - 0.85), 0, 1)), side = clamp((m.x - L[0]) / max(0.001, d), -1, 1) * min(1, d / 0.85) * 0.8;
        var gl = g * min(1, 1 - side), gr = g * min(1, 1 + side), e = (i < array_length(ears)) ? ears[i] : [gl, gr];
        ears[i] = [gl, gr];
        if (g <= 0) continue;
        for (k = 0; k < got; k++) { var q = k / n; l[k] += buffer_peek(one, k * 4, buffer_s16) * lerp(e[0], gl, q); r[k] += buffer_peek(one, k * 4 + 2, buffer_s16) * lerp(e[1], gr, q); }
    }
    for (k = 0; k < n; k++) { buffer_poke(A.sound, A.sound_long + k * 4, buffer_s16, clamp(l[k] * 0.9, -32767, 32767)); buffer_poke(A.sound, A.sound_long + k * 4 + 2, buffer_s16, clamp(r[k] * 0.9, -32767, 32767)); }
    A.sound_long += n * 4;
}
