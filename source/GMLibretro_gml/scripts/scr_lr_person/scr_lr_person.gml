// The one who plays: a small figure made of round parts, moved by its hands and feet.

/// A matrix from its ways: right, front, up, and a place
function lr_basis(at, r, f, u, sx = 1, sy = 1, sz = 1) {
    return [r[0] * sx, r[1] * sx, r[2] * sx, 0, f[0] * sy, f[1] * sy, f[2] * sy, 0, u[0] * sz, u[1] * sz, u[2] * sz, 0, at[0], at[1], at[2], 1];
}
function lr_v_add(a, b, k = 1) { return [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k]; }
function lr_v_mix(a, b, k) { return [lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)]; }
function lr_v_unit(a) { var d = max(0.000001, sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2])); return [a[0] / d, a[1] / d, a[2] / d]; }
function lr_v_dot(a, b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
function lr_v_cross(a, b) { return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]; }

/// A round limb along z, from radius r1 at 0 to r2 at l
function lr_model_limb(l, r1, r2, colour, rough, shine, kind, middle = undefined) {
    var m = new LrMesh();
    m.paint(colour, rough, shine, kind);
    m.bar([[0, 0, 0, r1], [0, 0, l * 0.5, middle ?? (r1 + r2) / 2], [0, 0, l, r2]], 14);
    return m.done();
}
/// rings: [[z, half width, half depth, y], ...], an even body around z
function lr_loft(m, rings, sides = 24) {
    var list = [], i, k, n = array_length(rings), p, q;
    for (i = 0; i < n; i++) {
        var ring = [], g = rings[i];
        p = rings[max(0, i - 1)]; q = rings[min(n - 1, i + 1)];
        for (k = 0; k <= sides; k++) {
            var c = dcos(k * 360 / sides), s = dsin(k * 360 / sides);
            var nx = c * g[2], ny = s * g[1], d = max(0.000001, sqrt(nx * nx + ny * ny));
            nx /= d; ny /= d;
            var out = ((q[1] - p[1]) * abs(c) + (q[2] - p[2]) * abs(s) + (q[3] - p[3]) * s), nz = -out / max(0.0001, q[0] - p[0]), e = sqrt(1 + nz * nz);
            ring[k] = [c * g[1], g[3] + s * g[2], g[0], nx / e, ny / e, nz / e, k / sides * 0.6, g[0]];
        }
        list[i] = ring;
    }
    m.weave(list);
}

function LrPerson(_stage, hood = #e05a28, jeans = #30406a, hair = #2a1a3c, skin = #e8b090) constructor {
    stage = _stage;
    var m, i, s;
    static thigh = 0.225, shin = 0.225, arm = 0.185, fore = 0.175;
    // body: hoodie with a hood on the back and a pocket
    m = new LrMesh();
    m.paint(hood, 0.75, 0.03, 5);
    lr_loft(m, [[-0.045, 0.001, 0.001, 0], [-0.045, 0.085, 0.066, 0], [-0.035, 0.112, 0.086, 0], [-0.005, 0.116, 0.090, 0], [0.01, 0.128, 0.102, 0.004], [0.10, 0.132, 0.106, 0.006], [0.20, 0.134, 0.100, 0.002], [0.28, 0.130, 0.086, -0.002], [0.325, 0.105, 0.070, -0.004], [0.350, 0.066, 0.056, -0.004], [0.362, 0.050, 0.046, 0]]);
    var ring = [];
    for (i = 0; i <= 20; i++) ring[i] = [dcos(i * 18) * 0.068, dsin(i * 18) * 0.062 - 0.012, 0.345 - dsin(i * 18) * 0.022, 0.024 + 0.010 * max(0, -dsin(i * 18))];
    m.bar(ring, 10, false);
    m.ball(0, -0.092, 0.300, 0.075, 0.042, 0.062);
    m.paint(merge_colour(hood, c_black, 0.15), 0.8, 0.03, 5);
    m.box(-0.075, 0.095, 0.045, 0.075, 0.116, 0.135, 0.012);
    m.paint(c_white, 0.6);
    for (s = -1; s <= 1; s += 2) m.bar([[s * 0.022, 0.066, 0.315, 0.0035], [s * 0.026, 0.094, 0.27, 0.0035], [s * 0.025, 0.106, 0.225, 0.0035]], 6);
    body = stage.add(m.done());
    // head: face, ears, hair, headphones
    m = new LrMesh();
    m.paint(skin, 0.5, 0.04, 7);
    lr_loft(m, [[-0.115, 0.001, 0.001, 0.018], [-0.113, 0.034, 0.034, 0.018], [-0.095, 0.074, 0.072, 0.014], [-0.06, 0.105, 0.102, 0.008], [-0.01, 0.120, 0.118, 0.002], [0.05, 0.115, 0.115, 0], [0.10, 0.075, 0.080, 0], [0.125, 0.001, 0.001, 0]], 28);
    m.bar([[0, 0, -0.17, 0.040], [0, 0.004, -0.09, 0.040]], 12, false);
    m.ball(0, 0.122, -0.030, 0.0135, 0.013, 0.011);
    m.paint(merge_colour(skin, #e05050, 0.35), 0.6, 0.03, 7);
    for (s = -1; s <= 1; s += 2) m.ball(s * 0.070, 0.091, -0.042, 0.019, 0.008, 0.012);
    m.paint(#602828, 0.5);
    m.bar([[-0.022, 0.1125, -0.064, 0.0032], [-0.010, 0.1155, -0.0705, 0.0036], [0.010, 0.1155, -0.0705, 0.0036], [0.022, 0.1125, -0.064, 0.0032]], 6);
    m.paint(hair, 0.35, 0.06);
    lr_loft(m, [[-0.055, 0.100, 0.060, -0.066], [-0.03, 0.118, 0.092, -0.044], [0.02, 0.129, 0.112, -0.020], [0.06, 0.127, 0.121, -0.006], [0.10, 0.100, 0.105, -0.002], [0.135, 0.050, 0.055, 0], [0.145, 0.001, 0.001, 0]], 24);
    // locks over the forehead and on top
    for (i = 0; i < 7; i++) {
        var a = -54 + i * 18, hx = dsin(a) * 0.112, hy = dcos(a) * 0.112;
        m.bar([[hx * 0.75, hy * 0.75, 0.095, 0.026], [hx * 1.03, hy * 1.03, 0.066, 0.024], [hx * 1.08 + 0.008, hy * 1.07, 0.036 + 0.010 * (i & 1), 0.006]], 8);
    }
    m.bar([[0, 0, 0.13, 0.022], [0.012, -0.012, 0.158, 0.014], [0.034, -0.016, 0.172, 0.004]], 8);
    m.bar([[-0.02, 0.01, 0.125, 0.022], [-0.034, 0.006, 0.150, 0.012], [-0.054, 0.01, 0.158, 0.003]], 8);
    m.paint(#f0f0f4, 0.25, 0.05);
    var band = [];
    for (i = 0; i <= 14; i++) { var b = i * 180 / 14; band[i] = [dcos(b) * 0.143, -0.012, 0.005 + dsin(b) * 0.150, 0.0095]; }
    m.bar(band, 8);
    for (s = -1; s <= 1; s += 2) {
        m.paint(#f0f0f4, 0.25, 0.05);
        m.bar([[s * 0.128, -0.006, -0.012, 0.040], [s * 0.150, -0.006, -0.012, 0.037]], 18);
        m.paint(#30e0ff, 0.3, 0.04, 3, 4);
        var cup = [];
        for (i = 0; i <= 16; i++) cup[i] = [s * 0.1735, -0.006 + dcos(i * 22.5) * 0.024, -0.012 + dsin(i * 22.5) * 0.024, 0.0032];
        m.bar(cup, 6, false);
    }
    head = stage.add(m.done());
    m = new LrMesh();
    for (s = -1; s <= 1; s += 2) {
        m.paint(#0c0a14, 0.08, 0.06);
        m.ball(s * 0.043, 0.1065, 0, 0.0145, 0.010, 0.0205);
        m.paint(c_white, 0.3, 0.04, 3, 1.1);
        m.ball(s * 0.043 + 0.004, 0.1155, 0.0075, 0.0038, 0.002, 0.0045, 8);
    }
    eyes = stage.add(m.done());
    m = new LrMesh();
    m.paint(hair, 0.5);
    for (s = -1; s <= 1; s += 2) m.bar([[s * 0.028, 0.114, 0.030, 0.0036], [s * 0.044, 0.1115, 0.0345, 0.0042], [s * 0.060, 0.104, 0.031, 0.003]], 6);
    brows = stage.add(m.done());
    // arms, legs
    var sleeve = lr_model_limb(arm, 0.050, 0.040, hood, 0.75, 0.03, 5), cuff, thigh_model = lr_model_limb(thigh, 0.066, 0.052, jeans, 0.8, 0.03, 5), shin_model;
    m = new LrMesh();
    m.paint(hood, 0.75, 0.03, 5);
    m.bar([[0, 0, 0, 0.040], [0, 0, fore * 0.5, 0.040], [0, 0, fore * 0.80, 0.037], [0, 0, fore * 0.86, 0.031]], 14);
    m.paint(merge_colour(hood, c_black, 0.2), 0.8, 0.03, 5);
    m.bar([[0, 0, fore * 0.84, 0.0325], [0, 0, fore * 0.98, 0.0315]], 14);
    cuff = m.done();
    m = new LrMesh();
    m.paint(jeans, 0.8, 0.03, 5);
    m.bar([[0, 0, 0, 0.052], [0, 0, shin * 0.5, 0.047], [0, 0, shin * 0.9, 0.046]], 14);
    m.paint(merge_colour(jeans, c_white, 0.25), 0.8, 0.03, 5);
    m.bar([[0, 0, shin * 0.80, 0.0495], [0, 0, shin * 0.93, 0.0505]], 14);
    shin_model = m.done();
    m = new LrMesh();
    m.paint(#f4f4f4, 0.45, 0.04);
    lr_loft(m, [[-0.055, 0.001, 0.001, 0.035], [-0.055, 0.040, 0.088, 0.035], [-0.050, 0.044, 0.093, 0.035], [-0.032, 0.043, 0.091, 0.035], [-0.030, 0.038, 0.086, 0.034]], 22);
    m.paint(#d02040, 0.5, 0.04);
    lr_loft(m, [[-0.030, 0.0385, 0.086, 0.034], [-0.012, 0.038, 0.080, 0.030], [0.006, 0.035, 0.060, 0.014], [0.022, 0.034, 0.042, 0.0], [0.026, 0.026, 0.034, 0.0], [0.026, 0.001, 0.001, 0]], 22);
    m.paint(c_white, 0.5);
    for (i = 0; i < 3; i++) m.bar([[-0.022, 0.070 - i * 0.017, -0.004 + i * 0.008, 0.0035], [0.022, 0.070 - i * 0.017, -0.004 + i * 0.008, 0.0035]], 6);
    var shoe = m.done(), fist = lr_model_hand(skin, true, 1), flat = lr_model_hand(skin, false, -1), rest = lr_model_hand(skin, true, -1);
    upper = []; lower = []; legs = []; shins = []; shoes = []; hands = []; rests = [];
    for (i = 0; i < 2; i++) {
        upper[i] = stage.add(sleeve); lower[i] = stage.add(cuff);
        legs[i] = stage.add(thigh_model); shins[i] = stage.add(shin_model); shoes[i] = stage.add(shoe);
        hands[i] = stage.add(i ? flat : fist);
    }
    rest_hand = stage.add(rest);
    parts = [body, head, eyes, brows, rest_hand];
    parts = array_concat(parts, upper, lower, legs, shins, shoes, hands);
    static show = function(on) { for (var i = 0; i < array_length(parts); i++) parts[i].hidden = !on; };

    /// Two bones from a to b (as far as they reach), bent towards way. Returns [middle, end]
    static bend = function(a, b, l1, l2, way) {
        var d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], l = max(0.001, sqrt(lr_v_dot(d, d)));
        d = [d[0] / l, d[1] / l, d[2] / l];
        l = clamp(l, abs(l1 - l2) + 0.02, l1 + l2 - 0.0015);
        var k = (l1 * l1 - l2 * l2 + l * l) / (2 * l), h = sqrt(max(0, l1 * l1 - k * k)), w = lr_v_unit(lr_v_add(way, d, -lr_v_dot(way, d)));
        return [lr_v_add(lr_v_add(a, d, k), w, h), lr_v_add(a, d, l)];
    };
    static limb = function(thing, a, b, long, hint) {
        var z0 = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], l = sqrt(lr_v_dot(z0, z0)), w = lr_v_unit(z0), r = lr_v_unit(lr_v_add(hint, w, -lr_v_dot(hint, w)));
        thing.matrix = lr_basis(a, r, lr_v_cross(w, r), w, 1, 1, l / long);
    };
    /// pose: { at: [x, y, height of the hips], turn, lean, roll, look, nod, hands: [l, r], feet: [l, r], grip (0: hands hang, 1: they play), blink, brow, toes }
    static put = function(p) {
        var c = dcos(p.turn), s = dsin(p.turn), r = [c, s, 0], f = [-s, c, 0], u = [0, 0, 1], i;
        var cl = dcos(p.lean), sl = dsin(p.lean), t = [f[0] * sl, f[1] * sl, cl], g = [f[0] * cl, f[1] * cl, -sl];
        // sideways lean
        var cr = dcos(p.roll), sr = dsin(p.roll), r2 = lr_v_add([r[0] * cr, r[1] * cr, r[2] * cr], t, -sr), t2 = lr_v_add([t[0] * cr, t[1] * cr, t[2] * cr], r, sr);
        body.matrix = lr_basis(p.at, r2, g, t2);
        var cy = dcos(p.look), sy = dsin(p.look), hr = [c * cy - s * sy, s * cy + c * sy, 0], hf = [-(s * cy + c * sy), c * cy - s * sy, 0], cn = dcos(p.nod), sn = dsin(p.nod);
        var hu = [hf[0] * sn, hf[1] * sn, cn], hg = [hf[0] * cn, hf[1] * cn, -sn];
        var k = p.roll * 0.6, ck = dcos(k), sk = dsin(k), hr2 = lr_v_add([hr[0] * ck, hr[1] * ck, 0], hu, -sk), hu2 = lr_v_add([hu[0] * ck, hu[1] * ck, hu[2] * ck], hr, sk);
        var neck = lr_v_add(p.at, t2, 0.355), at = lr_v_add(neck, hu2, 0.135);
        head.matrix = lr_basis(at, hr2, hg, hu2);
        eyes.matrix = lr_basis(at, hr2, hg, hu2, 1, 1, p.blink);
        brows.matrix = lr_basis(lr_v_add(at, hu2, p.brow), hr2, hg, hu2);
        head_at = at;
        for (i = 0; i < 2; i++) {
            var side = i ? 1 : -1;
            var a = lr_v_add(lr_v_add(p.at, t2, 0.295), r2, side * 0.118), way = [r[0] * side * 0.42 - f[0] * 0.30, r[1] * side * 0.42 - f[1] * 0.30, -1.0], e = bend(a, p.hands[i], arm, fore, way);
            limb(upper[i], a, e[0], arm, f); limb(lower[i], e[0], e[1], fore, f);
            var h = hands[i], d = lr_v_unit([e[1][0] - e[0][0], e[1][1] - e[0][1], e[1][2] - e[0][2]]);
            var flat = lr_v_unit(lr_v_mix(d, [f[0], f[1], (i == 0) ? -0.15 : -0.32], p.grip)), across = lr_v_unit(lr_v_cross(flat, lr_v_mix([r[0] * -side, r[1] * -side, 0.0001], u, p.grip)));
            var over = lr_v_cross(across, flat);
            h.matrix = lr_basis(e[1], across, flat, over);
            if (i) { h.hidden = body.hidden || p.grip < 0.5; rest_hand.hidden = body.hidden || p.grip >= 0.5; rest_hand.matrix = h.matrix; }
            a = lr_v_add(p.at, r, side * 0.066);
            e = bend(a, p.feet[i], thigh, shin, f);
            limb(legs[i], a, e[0], thigh, r); limb(shins[i], e[0], e[1], shin, r);
            var tc = dcos(p.toes[i]), ts = dsin(p.toes[i]);
            shoes[i].matrix = lr_basis(e[1], r, [f[0] * tc, f[1] * tc, -ts], [f[0] * ts, f[1] * ts, tc]);
        }
    };
    static mix = function(a, b, k) {
        return { at: lr_v_mix(a.at, b.at, k), turn: a.turn - angle_difference(a.turn, b.turn) * k, lean: lerp(a.lean, b.lean, k), roll: lerp(a.roll, b.roll, k), look: lerp(a.look, b.look, k), nod: lerp(a.nod, b.nod, k),
            hands: [lr_v_mix(a.hands[0], b.hands[0], k), lr_v_mix(a.hands[1], b.hands[1], k)], feet: [lr_v_mix(a.feet[0], b.feet[0], k), lr_v_mix(a.feet[1], b.feet[1], k)], grip: lerp(a.grip, b.grip, k), blink: b.blink, brow: lerp(a.brow, b.brow, k),
            toes: [lerp(a.toes[0], b.toes[0], k), lerp(a.toes[1], b.toes[1], k)] };
    };
    static wink = function(t) { var b = t mod 3.7; return (b < 0.13) ? max(0.1, abs(b - 0.065) / 0.065) : 1; };
    /// Standing or walking at (px, py), looking to turn. s: how far they have walked, k: 0 standing .. 1 walking
    static walk = function(px, py, turn, s, k, t) {
        var c = dcos(turn), z0 = dsin(turn), r = [c, z0, 0], f = [-z0, c, 0], feet = [], hands = [], toes = [], i;
        for (i = 0; i < 2; i++) {
            var side = i ? 1 : -1, q = frac(s / 0.62 + i * 0.5), along, up, toe;
            if (q < 0.55) { along = lerp(0.15, -0.16, q / 0.55); up = 0; toe = (q > 0.42) ? (q - 0.42) / 0.13 * 28 : max(0, 0.1 - q) * -150; }
            else { var w = (q - 0.55) / 0.45; along = lerp(-0.16, 0.15, w * w * (3 - 2 * w)); up = dsin(w * 180) * 0.055; toe = lerp(28, -15, w); }
            feet[i] = [px + r[0] * side * 0.058 + f[0] * along * k, py + r[1] * side * 0.058 + f[1] * along * k, 0.056 + up * k + max(0, toe) * 0.0011 * k];
            toes[i] = toe * k;
            var a = -dcos((s / 0.62 + i * 0.5) * 360) * 0.13 * k;
            hands[i] = [px + r[0] * side * (0.185 - 0.02 * k) + f[0] * (a + 0.02 + 0.03 * k), py + r[1] * side * (0.185 - 0.02 * k) + f[1] * (a + 0.02 + 0.03 * k), 0.52 + abs(a) * 0.35 + 0.05 * k + 0.004 * dsin(t * 100)];
        }
        return { at: [px, py, 0.492 - 0.012 * k + 0.012 * k * dcos(s / 0.62 * 720 + 20)], turn: turn, lean: 3 + 5 * k, roll: 2.2 * k * dsin(s / 0.62 * 360), look: 0, nod: -2, hands: hands, feet: feet, grip: 0, blink: wink(t), brow: 0, toes: toes };
    };
    /// On the stool before a machine, hands on its controls
    static sit = function(m, t, busy) {
        var px = m.x - 0.02, py = m.y - m.seat, st = m.stick_top, b = m.hand_at;
        return { at: [px + m.stick_now[0] * 0.010, py, 0.752], turn: 0, lean: 11 + 2 * dsin(t * 70) + 2 * busy, roll: m.stick_now[0] * 2.5, look: -m.stick_now[0] * 3, nod: 2 + 1.5 * dsin(t * 130),
            hands: [[st[0], st[1] - 0.040, st[2] + 0.024], [b[0], b[1] - 0.052, b[2] + 0.036]],
            feet: [[px - 0.085, py + 0.13, 0.405], [px + 0.085, py + 0.13, 0.405]], grip: 1, blink: wink(t), brow: 0.004 * busy, toes: [8, 8] };
    };
}

/// A hand: along y from the wrist, its back to z. fist: curled around something
function lr_model_hand(skin, fist, side) {
    var m = new LrMesh(), i;
    m.paint(skin, 0.5, 0.04, 7);
    m.bar([[0, -0.018, 0, 0.020], [0, 0.004, 0, 0.021]], 10);
    m.ball(0, 0.026, 0, 0.0285, 0.030, 0.0165);
    for (i = 0; i < 4; i++) {
        var hx = (i - 1.5) * 0.0145, l = 1 - 0.10 * abs(i - 1.4);
        if (fist) m.bar([[hx, 0.040, 0.003, 0.0088], [hx * 1.02, 0.040 + 0.024 * l, -0.004, 0.0086], [hx, 0.040 + 0.026 * l, -0.022, 0.0082], [hx * 0.95, 0.040 + 0.010 * l, -0.032, 0.0076]], 8);
        else m.bar([[hx, 0.040, 0.003, 0.0086], [hx * 1.25, 0.040 + 0.022 * l, 0.004, 0.0080], [hx * 1.4, 0.040 + 0.040 * l, -0.006, 0.0074], [hx * 1.42, 0.040 + 0.048 * l, -0.016, 0.0070]], 8);
    }
    m.bar([[side * 0.020, 0.006, -0.002, 0.0105], [side * 0.034, 0.026, -0.008, 0.0095], [side * (fist ? 0.022 : 0.036), 0.046, -0.018, 0.0082]], 8);
    return m.done();
}
