// More of the arcade: the door that a score opens, the secret room behind it, and the living room with the small TV.

/// A flat picture tube, w x h around the middle, looking to -y
function lr_model_tube(w, h, out_most = 0.02) {
    var m = new LrMesh(), rings = [], i, j, n = 10;
    for (j = 0; j <= n; j++) {
        var ring = [], v = j / n;
        for (i = 0; i <= n; i++) {
            var u = i / n, a = u * 2 - 1, c = v * 2 - 1;
            ring[i] = [(u - 0.5) * w, -out_most * (1 - a * a) * (1 - c * c), (v - 0.5) * h, 0, -1, 0, u, 1 - v];
        }
        rings[j] = ring;
    }
    m.weave(rings);
    return m.done();
}
/// The magic floor: the picture lies on the ground, its upper edge away from the door
function lr_model_tiles(x1, y1, x2, y2, z) {
    var m = new LrMesh();
    m.quad([x2, y2, z], [x2, y1, z], [x1, y1, z], [x1, y2, z]);
    return m.done();
}
function lr_model_door() {
    var m = new LrMesh(), i;
    m.paint(#3a3c4a, 0.28, 0.45);
    m.box(0, 0, 0, 0.09, 0.66, 2.16, 0.008);
    m.paint(#2a2b36, 0.35, 0.4);
    for (i = 0; i < 4; i++) m.box(-0.018, 0.05, 0.10 + i * 0.52, 0.02, 0.60, 0.52 + i * 0.52, 0.012);
    m.paint(#50525f, 0.22, 0.6);
    for (i = 0; i < 4; i++) { m.ball(-0.018, 0.075, 0.125 + i * 0.52, 0.010); m.ball(-0.018, 0.575, 0.125 + i * 0.52, 0.010); m.ball(-0.018, 0.075, 0.495 + i * 0.52, 0.010); m.ball(-0.018, 0.575, 0.495 + i * 0.52, 0.010); }
    return m.done();
}
/// The secret room: x 6.3 to 10.6, y 1.2 to 6.2
function lr_model_secret(d1, d2, dz) {
    var m = new LrMesh(), x1 = 6.3, x2 = 10.6, y1 = 1.2, y2 = 6.7, h = 3.1, i;
    m.paint(#4a3a78, 0.45, 0.05, 6);
    m.quad([x1, y2, h], [x2, y2, h], [x2, y2, 0], [x1, y2, 0], 0, h, x2 - x1, 0);
    m.quad([x2, y2, h], [x2, y1, h], [x2, y1, 0], [x2, y2, 0], 0, h, y2 - y1, 0);
    m.quad([x2, y1, h], [x1, y1, h], [x1, y1, 0], [x2, y1, 0], 0, h, x2 - x1, 0);
    m.quad([x1, y1, h], [x1, d1, h], [x1, d1, 0], [x1, y1, 0], 0, h, d1 - y1, 0);
    m.quad([x1, d2, h], [x1, y2, h], [x1, y2, 0], [x1, d2, 0], 0, h, y2 - d2, 0);
    m.quad([x1, d1, h], [x1, d2, h], [x1, d2, dz], [x1, d1, dz], 0, h, d2 - d1, dz);
    m.paint(#241c38, 0.6, 0.03, 8);
    m.quad([x1, y1, h], [x2, y1, h], [x2, y2, h], [x1, y2, h], 0, 0, 5, 5);
    // the floor's frame
    m.paint(#c8a040, 0.18, 0.7);
    m.box(6.94, 1.45, 0, 7.04, 6.45, 0.07, 0.012); m.box(9.76, 1.45, 0, 9.86, 6.45, 0.07, 0.012); m.box(6.94, 1.45, 0, 9.86, 1.55, 0.07, 0.012); m.box(6.94, 6.35, 0, 9.86, 6.45, 0.07, 0.012);
    // a ball of mirrors
    var cx = 8.4, cy = 3.95, cz = 2.45, r = 0.27, j, k, n = 24;
    m.paint(#a0a0b0, 0.3, 0.6);
    m.bar([[cx, cy, cz + r, 0.006], [cx, cy, h, 0.006]], 6);
    for (j = 0; j < 14; j++) for (k = 0; k < n; k++) {
        var a1 = -90 + j * 180 / 14 + 0.9, a2 = -90 + (j + 1) * 180 / 14 - 0.9, b1 = k * 360 / n + 1, b2 = (k + 1) * 360 / n - 1;
        m.paint(merge_colour(#c8c8dc, #9090b0, frac(j * 0.37 + k * 0.61)), 0.10 + 0.1 * frac(j * 0.71 + k * 0.23), 0.85);
        m.quad([cx + dcos(a2) * dcos(b1) * r, cy + dcos(a2) * dsin(b1) * r, cz + dsin(a2) * r], [cx + dcos(a2) * dcos(b2) * r, cy + dcos(a2) * dsin(b2) * r, cz + dsin(a2) * r],
            [cx + dcos(a1) * dcos(b2) * r, cy + dcos(a1) * dsin(b2) * r, cz + dsin(a1) * r], [cx + dcos(a1) * dcos(b1) * r, cy + dcos(a1) * dsin(b1) * r, cz + dsin(a1) * r]);
    }
    return m.done();
}

/// The number over the door: "12 / 20", in glass tubes
function LrNumber(S, px, py, pz, k) constructor {
    digits = [];
    var place, n, m;
    static at = [0, 1, 3, 4];
    for (place = 0; place < 4; place++) {
        digits[place] = [];
        for (n = 0; n < 10; n++) {
            m = new LrMesh();
            m.paint((place < 2) ? #fff0a0 : #70e8ff, 0.3, 0.04, 3, 11);
            lr_neon_word(m, string(n), px, py - at[place] * 5.8 * k, pz, 0, -1, k, 0.012);
            digits[place][n] = S.add(m.done());
            digits[place][n].hidden = true;
        }
    }
    m = new LrMesh();
    m.paint(#70e8ff, 0.3, 0.04, 3, 9);
    lr_neon(m, [[[0.4, 0], [3.2, 6]]], px, py - 2 * 5.8 * k, pz, 0, -1, k, 0.012);
    S.add(m.done());
    static set = function(a, b) {
        var v = [(a div 10) mod 10, a mod 10, (b div 10) mod 10, b mod 10], i, n;
        for (i = 0; i < 4; i++) for (n = 0; n < 10; n++) digits[i][n].hidden = (n != v[i]);
    };
}

/// A small old TV standing on z = 0, its tube looking to -y. Returns the model; lr_tv_glass says where the tube is
function lr_model_tv(body, wood) {
    var m = new LrMesh(), i;
    m.paint(body, 0.32, 0.05);
    m.box(-0.36, 0.02, 0.03, 0.36, 0.42, 0.56, 0.035);
    m.box(-0.28, 0.40, 0.08, 0.28, 0.58, 0.46, 0.05);
    // the front: a frame around the tube, a panel with knobs
    m.box(-0.375, -0.02, 0.02, -0.335, 0.05, 0.57, 0.012); m.box(0.335, -0.02, 0.02, 0.375, 0.05, 0.57, 0.012); m.box(-0.375, -0.02, 0.535, 0.375, 0.05, 0.575, 0.012); m.box(-0.375, -0.02, 0.02, 0.375, 0.05, 0.06, 0.012);
    m.paint(wood, 0.35, 0.05);
    m.box(0.205, -0.012, 0.05, 0.345, 0.05, 0.545, 0.006);
    m.paint(#101014, 0.35, 0.04);
    m.quad([-0.34, 0.012, 0.54], [0.21, 0.012, 0.54], [0.21, 0.012, 0.055], [-0.34, 0.012, 0.055]);
    m.box(-0.34, -0.008, 0.05, -0.318, 0.03, 0.545, 0.006); m.box(0.188, -0.008, 0.05, 0.21, 0.03, 0.545, 0.006); m.box(-0.34, -0.008, 0.523, 0.21, 0.03, 0.545, 0.006); m.box(-0.34, -0.008, 0.05, 0.21, 0.03, 0.082, 0.006);
    for (i = 0; i < 2; i++) {
        var kz = 0.455 - i * 0.125, ring = [], k;
        m.paint(#d8d8e0, 0.2, 0.6);
        m.bar([[0.275, -0.010, kz, 0.046], [0.275, -0.022, kz, 0.044]], 24);
        m.paint(#202026, 0.3, 0.05);
        m.bar([[0.275, -0.022, kz, 0.030], [0.275, -0.048, kz, 0.026]], 20);
        m.paint(#f0f0f0, 0.3);
        m.box(0.272, -0.052, kz + 0.002, 0.278, -0.046, kz + 0.024, 0.001);
    }
    m.paint(#18181c, 0.5);
    for (i = 0; i < 9; i++) m.box(0.225, -0.017, 0.085 + i * 0.020, 0.325, -0.010, 0.094 + i * 0.020, 0.002);
    m.paint(#ff4030, 0.3, 0.04, 3, 5);
    m.ball(0.275, -0.014, 0.275, 0.005);
    // legs and aerial
    m.paint(#18181c, 0.4);
    for (i = -1; i <= 1; i += 2) { m.box(i * 0.28 - 0.02, 0.05, 0, i * 0.28 + 0.02, 0.10, 0.035, 0.005); m.box(i * 0.28 - 0.02, 0.34, 0, i * 0.28 + 0.02, 0.39, 0.035, 0.005); }
    m.turned(0, 0.24, [[0.07, 0.555], [0.065, 0.585], [0.03, 0.605], [0, 0.61]], 20);
    m.paint(#c8c8d4, 0.2, 0.75);
    m.bar([[0.01, 0.24, 0.60, 0.004], [0.30, 0.26, 0.98, 0.0028]], 8); m.bar([[-0.01, 0.24, 0.60, 0.004], [-0.25, 0.23, 1.02, 0.0028]], 8);
    m.ball(0.30, 0.26, 0.98, 0.008); m.ball(-0.25, 0.23, 1.02, 0.008);
    return m.done();
}
function lr_tv_glass() { return { x: -0.065, y: 0.006, z: 0.3025, w: 0.508, h: 0.445 }; }

/// The living room at night. show: what its TV shows, { picture, part, ... }
function lr_living_room(show, wide = false) {
    var R = new LrStage(), m = new LrMesh(), i, k, g = lr_tv_glass(), up = 0.52;
    R.wet = -9; R.thick = 0.012; R.ambient = [0.045, 0.050, 0.085]; R.mirror = false;
    // walls, floor, skirting
    m.paint(#3c5c70, 0.7, 0.03);
    m.quad([-3, 1, 2.8], [3, 1, 2.8], [3, 1, 0], [-3, 1, 0]);
    m.quad([-3, -4, 2.8], [-3, 1, 2.8], [-3, 1, 0], [-3, -4, 0]); m.quad([3, 1, 2.8], [3, -4, 2.8], [3, -4, 0], [3, 1, 0]);
    m.quad([3, -4, 2.8], [-3, -4, 2.8], [-3, -4, 0], [3, -4, 0]);
    m.paint(#b0b0b8, 0.8, 0.02, 8);
    m.quad([-3, -4, 2.8], [3, -4, 2.8], [3, 1, 2.8], [-3, 1, 2.8], 0, 0, 6, 5);
    m.paint(#8a5030, 0.35, 0.05, 6);
    m.quad([-3, 1, 0], [-3, -4, 0], [3, -4, 0], [3, 1, 0], 0, 0, 5, 6);
    m.paint(#d0d0d0, 0.4, 0.04);
    m.box(-3, 0.975, 0, 3, 1.1, 0.12, 0.008);
    // a rug
    m.paint(#803048, 0.9, 0.02, 5);
    m.box(-1.25, -2.3, 0, 1.25, -0.25, 0.018, 0.008);
    m.paint(#d8a860, 0.9, 0.02, 5);
    m.box(-1.12, -2.17, 0.004, 1.12, -0.38, 0.020, 0.002); m.paint(#803048, 0.9, 0.02, 5); m.box(-1.06, -2.11, 0.006, 1.06, -0.44, 0.022, 0.002);
    // the board under the TV
    m.paint(#a06838, 0.3, 0.05, 6);
    m.box(-0.95, 0.20, up - 0.045, 0.95, 0.86, up, 0.008); m.box(-0.95, 0.20, 0.10, 0.95, 0.86, 0.145, 0.008);
    m.box(-0.95, 0.20, 0.10, -0.905, 0.86, up, 0.008); m.box(0.905, 0.20, 0.10, 0.95, 0.86, up, 0.008); m.box(-0.34, 0.22, 0.12, -0.31, 0.86, up - 0.02, 0.006); m.box(0.31, 0.22, 0.12, 0.34, 0.86, up - 0.02, 0.006);
    m.paint(#603818, 0.45, 0.04, 6);
    m.quad([-0.93, 0.84, up], [0.93, 0.84, up], [0.93, 0.84, 0.12], [-0.93, 0.84, 0.12], 0, 0, 2, 0.4);
    m.box(-0.90, 0.205, 0.15, -0.345, 0.235, up - 0.05, 0.008);
    m.paint(#d0b060, 0.2, 0.7);
    m.ball(-0.40, 0.195, 0.31, 0.014);
    m.paint(#402410, 0.4);
    for (i = -1; i <= 1; i += 2) { m.bar([[i * 0.86, 0.28, 0.12, 0.022], [i * 0.90, 0.25, 0, 0.012]], 10); m.bar([[i * 0.86, 0.78, 0.12, 0.022], [i * 0.90, 0.81, 0, 0.012]], 10); }
    // books and game cases
    static spines = [ #c84038, #3870b0, #e0b040, #50905c, #d8d0c0, #704890, #d07030, #306068];
    var bx = 0.37;
    for (i = 0; i < 14; i++) {
        var w = 0.022 + 0.017 * frac(i * 0.618), h = 0.20 + 0.08 * frac(i * 0.377);
        m.paint(spines[i mod 8], 0.45, 0.04);
        m.box(bx, 0.30, 0.147, bx + w - 0.002, 0.52, 0.147 + h, 0.004);
        m.paint(merge_colour(spines[i mod 8], c_white, 0.6), 0.45);
        m.box(bx + w * 0.25, 0.297, 0.147 + h * 0.62, bx + w * 0.7, 0.31, 0.147 + h * 0.86, 0.001);
        bx += w;
    }
    // a plant
    m.paint(#d8d0c4, 0.4, 0.04);
    m.turned(0.74, 0.55, [[0.055, up], [0.075, up + 0.02], [0.088, up + 0.13], [0.080, up + 0.135], [0.074, up + 0.115], [0, up + 0.11]], 24);
    for (i = 0; i < 13; i++) {
        var a = i * 137.5, l = 0.16 + 0.10 * frac(i * 0.618), path = [];
        m.paint(merge_colour(#2f7a3c, #7ac050, frac(i * 0.37)), 0.4, 0.05);
        for (k = 0; k <= 6; k++) { var q = k / 6; path[k] = [0.74 + dcos(a) * l * q * (0.35 + 0.65 * q), 0.55 + dsin(a) * l * q * (0.35 + 0.65 * q), up + 0.11 + dsin(q * 115) * (0.30 - 0.10 * frac(i * 0.7)), 0.004 + 0.016 * dsin(q * 170 + 5)]; }
        m.bar(path, 6);
    }
    // a lamp
    m.paint(#c89040, 0.22, 0.6);
    m.turned(-0.72, 0.56, [[0.075, up], [0.078, up + 0.012], [0.02, up + 0.03], [0.034, up + 0.09], [0.046, up + 0.13], [0.03, up + 0.19], [0.008, up + 0.23], [0.008, up + 0.30]], 24);
    m.paint(#ffb060, 0.6, 0.03, 3, 1.7);
    m.turned(-0.72, 0.56, [[0.145, up + 0.25], [0.085, up + 0.45]], 28);
    // the window with the town
    m.paint(#e0e0e0, 0.4, 0.04);
    m.box(1.35, 0.95, 1.05, 2.55, 1.05, 1.11, 0.01); m.box(1.35, 0.95, 2.24, 2.55, 1.05, 2.30, 0.01); m.box(1.35, 0.95, 1.05, 1.41, 1.05, 2.30, 0.01); m.box(2.49, 0.95, 1.05, 2.55, 1.05, 2.30, 0.01); m.box(1.93, 0.96, 1.05, 1.97, 1.04, 2.30, 0.008);
    m.box(1.30, 0.88, 1.02, 2.60, 1.05, 1.06, 0.01);
    m.paint(#101c40, 0.3, 0.04, 3, 0.55);
    m.quad([1.40, 0.985, 2.26], [2.50, 0.985, 2.26], [2.50, 0.985, 1.10], [1.40, 0.985, 1.10]);
    m.paint(#fff0c8, 0.3, 0.04, 3, 2.4);
    m.ball(2.26, 0.985, 2.02, 0.062, 0.002, 0.062, 24);
    for (i = 0; i < 9; i++) {
        var hx = 1.42 + i * 0.119, hh = 0.16 + 0.32 * frac(i * 0.618 + 0.2);
        m.paint(#080c1c, 0.8, 0.0, 3, 0.4);
        m.box(hx, 0.978, 1.10, hx + 0.112, 0.984, 1.10 + hh, 0.001);
        for (k = 0; k < 18; k++) if (frac(k * 0.618 + i * 0.27) > 0.52 && (k div 3) * 0.052 + 0.05 < hh) {
            m.paint(frac(k * 0.31 + i * 0.7) > 0.3 ? #ffc070 : #90c8ff, 0.5, 0, 3, 1.3);
            m.quad([hx + 0.018 + (k mod 3) * 0.030, 0.976, 1.125 + (k div 3) * 0.052 + 0.022], [hx + 0.034 + (k mod 3) * 0.030, 0.976, 1.125 + (k div 3) * 0.052 + 0.022], [hx + 0.034 + (k mod 3) * 0.030, 0.976, 1.125 + (k div 3) * 0.052], [hx + 0.018 + (k mod 3) * 0.030, 0.976, 1.125 + (k div 3) * 0.052]);
        }
    }
    // curtains
    for (i = 0; i < 2; i++) {
        m.paint(#b06848, 0.85, 0.02, 5);
        var rows = [[], []], c0 = i ? 2.44 : 1.08;
        for (k = 0; k <= 40; k++) { var u = c0 + k * 0.0095, a = k * 47, v = 0.925 + dsin(a) * 0.018, nx = -dcos(a) * 0.8, d = sqrt(nx * nx + 1); rows[0][k] = [u, v, 0.55, nx / d, -1 / d, 0, k * 0.02, 0]; rows[1][k] = [u, v, 2.42, nx / d, -1 / d, 0, k * 0.02, 1.9]; }
        m.weave(rows);
    }
    m.paint(#c89040, 0.25, 0.6);
    m.bar([[1.0, 0.925, 2.43, 0.012], [2.9, 0.925, 2.43, 0.012]], 10); m.ball(1.0, 0.925, 2.43, 0.022); m.ball(2.9, 0.925, 2.43, 0.022);
    // pictures on the wall
    for (i = 0; i < 3; i++) {
        var fx = [-1.55, -1.02, -1.30][i], fz = [1.62, 1.70, 1.18][i], fw = [0.20, 0.16, 0.22][i], fh = [0.26, 0.20, 0.13][i];
        m.paint(#e8e4d8, 0.4, 0.04);
        m.box(fx - fw, 0.97, fz - fh, fx + fw, 1.0, fz + fh, 0.008);
        m.paint([ #e08050, #4080b0, #60a070][i], 0.5, 0.03);
        m.box(fx - fw + 0.03, 0.965, fz - fh + 0.03, fx + fw - 0.03, 0.98, fz + fh - 0.03, 0.002);
        m.paint([ #ffd880, #d0e8f0, #f0e0a0][i], 0.5, 0.03);
        m.ball(fx + fw * 0.2, 0.964, fz + fh * 0.2, fw * 0.32, 0.003, fw * 0.32, 24);
    }
    // the sofa's back, near the viewer, and a cat on it
    m.paint(#2c6068, 0.9, 0.03, 5);
    m.box(-1.25, -2.62, 0.12, 1.25, -2.36, 0.80, 0.09);
    m.box(-1.25, -2.5, 0.12, 1.25, -1.72, 0.44, 0.06);
    m.box(-1.42, -2.60, 0.10, -1.16, -1.70, 0.62, 0.09); m.box(1.16, -2.60, 0.10, 1.42, -1.70, 0.62, 0.09);
    m.paint(#e0a050, 0.9, 0.03, 5);
    m.box(-1.10, -2.38, 0.45, -0.72, -2.20, 0.82, 0.08);
    var cat = #1c1a20, cx = 0.70, cy = -0.95, cz = 0.022;
    m.paint(cat, 0.7, 0.04, 5);
    m.ball(cx, cy, cz + 0.075, 0.165, 0.10, 0.085, 22); m.ball(cx + 0.09, cy, cz + 0.085, 0.10, 0.095, 0.090, 20);
    m.ball(cx - 0.175, cy + 0.01, cz + 0.105, 0.068, 0.060, 0.058, 20);
    m.bar([[cx - 0.215, cy + 0.01, cz + 0.135, 0.020], [cx - 0.228, cy + 0.01, cz + 0.180, 0.003]], 8); m.bar([[cx - 0.145, cy + 0.01, cz + 0.140, 0.020], [cx - 0.134, cy + 0.01, cz + 0.184, 0.003]], 8);
    m.bar([[cx + 0.17, cy - 0.02, cz + 0.05, 0.018], [cx + 0.23, cy - 0.10, cz + 0.024, 0.017], [cx + 0.18, cy - 0.17, cz + 0.02, 0.016], [cx + 0.06, cy - 0.19, cz + 0.02, 0.015], [cx - 0.04, cy - 0.175, cz + 0.018, 0.010]], 10);
    R.add(m.done());
    if (wide) {
        // a wide flat TV for a wide picture
        var tv = new LrMesh();
        tv.paint(#14141a, 0.2, 0.06);
        tv.box(-0.70, 0.36, up + 0.07, 0.70, 0.42, up + 0.89, 0.010); tv.box(-0.22, 0.34, up, 0.22, 0.52, up + 0.018, 0.006); tv.box(-0.05, 0.40, up, 0.05, 0.44, up + 0.12, 0.006);
        R.add(tv.done());
        g = { x: 0, y: 0, z: 0.485, w: 1.36, h: 0.765 };
        R.tube = R.add(lr_model_tube(g.w, g.h, 0), 0, 0.356, up + g.z, 0, { glass: true, show: show });
        R.middle = [0, 0.356, up + g.z];
        R.screen = { x: 0, y: 0.33, z: up + g.z, w: g.w / 2, h: g.h / 2, nx: 0, ny: -1, nz: 0, light: [0, 0, 0] };
        R.screens = [R.screen];
    }
    else {
        var big = 1.30;
        R.tv = R.add(lr_model_tv(#b83828, #d0b088), 0, 0.30, up);
        R.tv.matrix = matrix_build(0, 0.26, up, 0, 0, 0, big, big, big);
        g.x *= big; g.y *= big; g.z *= big; g.w *= big; g.h *= big;
        R.tube = R.add(lr_model_tube(g.w, g.h), g.x, 0.26 + g.y, up + g.z, 0, { glass: true, show: show });
        R.middle = [g.x, 0.26 + g.y, up + g.z];
        R.screen = { x: g.x, y: 0.22, z: up + g.z, w: g.w / 2, h: g.h / 2, nx: 0, ny: -1, nz: 0, light: [0, 0, 0] };
        R.screens = [R.screen];
    }
    R.lines = [{ a: [-0.72, 0.56, up + 0.29], b: [-0.72, 0.56, up + 0.41], radius: 0.06, light: lr_light(#ffa050, 0.9), on: 1 }, { a: [1.5, 0.93, 1.8], b: [2.4, 0.93, 1.8], radius: 0.3, light: lr_light(#6090ff, 0.10), on: 1 }];
    R.boxes = [{ x: 0, y: 0.53, z: 0.31, turn: 0, w: 0.95, d: 0.33, h: 0.21 }, { x: 0, y: 0.52, z: up + 0.38, turn: 0, w: 0.47, d: 0.24, h: 0.35 }, { x: 0, y: -2.2, z: 0.30, turn: 0, w: 1.38, d: 0.42, h: 0.30 }];
    // someone watches
    R.person = new LrPerson(R);
    return R;
}

/// A game's memory as a landscape: every painted tile of Paint Duel stands on a table as a block. The board is read from
/// the core's memory in each step (libretro_memory_read); the deeper inside its own colour, the higher a block grows
#macro LR_BLOCKS_WIDE 24
#macro LR_BLOCKS_HIGH 13
function LrBlocks(_stage, _machine, _x, _y, _z) constructor {
    stage = _stage; machine = _machine; x = _x; y = _y; z = _z; size = 0.112;
    var w = LR_BLOCKS_WIDE * size / 2 + 0.05, d = LR_BLOCKS_HIGH * size / 2 + 0.05, m = new LrMesh(), i, k;
    m.paint(#101018, 0.25, 0.05);
    m.box(x - w, y - d, z - 0.07, x + w, y + d, z, 0.012);
    m.box(x - w * 0.62, y - d * 0.55, 0, x + w * 0.62, y + d * 0.55, z - 0.06, 0.02);
    m.paint(#1c1c2c, 0.3, 0.05);
    for (k = 0; k < LR_BLOCKS_HIGH; k++) for (i = 0; i < LR_BLOCKS_WIDE; i++) if ((i + k) & 1) { var q = place(i, k), h = size * 0.48; m.quad([q[0] - h, q[1] + h, z + 0.001], [q[0] + h, q[1] + h, z + 0.001], [q[0] + h, q[1] - h, z + 0.001], [q[0] - h, q[1] - h, z + 0.001]); }
    // a lit edge: one half for each player
    for (i = 0; i < 2; i++) { var s = i ? 1 : -1; m.paint(i ? #30b0ff : #ff3a50, 0.3, 0.04, 3, 4); m.bar([[x, y - d - 0.004, z - 0.035, 0.006], [x + s * (w + 0.004), y - d - 0.004, z - 0.035, 0.006], [x + s * (w + 0.004), y + d + 0.004, z - 0.035, 0.006], [x, y + d + 0.004, z - 0.035, 0.006]], 8); }
    table = stage.add(m.done());
    array_push(stage.boxes, { x: x, y: y, z: z / 2, turn: 0, w: w * 0.9, d: d * 0.85, h: z / 2 - 0.02 });
    static model = function(colour) {
        var m = new LrMesh();
        m.paint(colour, 0.24, 0.05, 9, 0.26);
        m.box(-0.48, -0.48, 0, 0.48, 0.48, 1, 0.07);
        return m.done();
    };
    static red = model(#ff3448), blue = model(#189cff);
    static ball = function(colour) { var m = new LrMesh(); m.paint(colour, 0.10, 0.10, 9, 0.5); m.ball(0, 0, 0, 1, 1, 1, 28); return m.done(); };
    static ball_red = ball(#ff8a90), ball_blue = ball(#90e0ff);
    things = []; owner = []; high = [];
    for (i = 0; i < LR_BLOCKS_WIDE * LR_BLOCKS_HIGH; i++) { owner[i] = 0; high[i] = 0; things[i] = stage.add(red, 0, 0, 0, 0, { hidden: true, mirrored: false }); }
    rollers = [{ thing: stage.add(ball_red, 0, 0, 0, 0, { hidden: true }), at: undefined }, { thing: stage.add(ball_blue, 0, 0, 0, 0, { hidden: true }), at: undefined }];
    memory = buffer_create(240 * LR_BLOCKS_HIGH, buffer_fixed, 1);

    static place = function(i, k) { return [x + (i + 0.5 - LR_BLOCKS_WIDE / 2) * size, y - (k + 0.5 - LR_BLOCKS_HIGH / 2) * size]; };
    /// takes the whole table out of the picture
    static show = function(on) {
        table.hidden = !on;
        if (!on) { for (var i = 0; i < array_length(things); i++) things[i].hidden = true; rollers[0].thing.hidden = true; rollers[1].thing.hidden = true; }
    };
    static step = function(dt) {
        if (table.hidden || machine.core <= 0) return;
        if (libretro_memory_read(machine.core, LibretroMemory.SystemRam, LR_PAINT_FLOOR, 240 * LR_BLOCKS_HIGH, memory, 0) <= 0) return;
        var i, k, n, o, deep = array_create(LR_BLOCKS_WIDE * LR_BLOCKS_HIGH, 0), now = array_create(LR_BLOCKS_WIDE * LR_BLOCKS_HIGH, 0), W = LR_BLOCKS_WIDE, H = LR_BLOCKS_HIGH, round_;
        for (k = 0; k < H; k++) for (i = 0; i < W; i++) { n = k * W + i; now[n] = buffer_peek(memory, k * 240 + i, buffer_u8); deep[n] = (now[n] > 0) ? 1 : 0; }
        // how many steps it is to another colour, up to 4
        for (round_ = 1; round_ < 4; round_++) for (k = 1; k < H - 1; k++) for (i = 1; i < W - 1; i++) {
            n = k * W + i; o = now[n];
            if (o > 0 && deep[n] == round_ && now[n - 1] == o && now[n + 1] == o && now[n - W] == o && now[n + W] == o && deep[n - 1] >= round_ && deep[n + 1] >= round_ && deep[n - W] >= round_ && deep[n + W] >= round_) deep[n] = round_ + 1;
        }
        var fast = 1 - exp(-dt * 9), t, to, q;
        for (n = 0; n < W * H; n++) {
            t = things[n];
            if (owner[n] != now[n]) { owner[n] = now[n]; high[n] = min(high[n], 0.012); t.model = (now[n] == 2) ? blue : red; }
            to = (now[n] > 0) ? 0.030 + deep[n] * 0.070 : 0;
            high[n] = lerp(high[n], to, fast);
            t.hidden = high[n] < 0.003;
            if (t.hidden) continue;
            q = place(n mod W, n div W);
            t.matrix = matrix_build(q[0], q[1], z, 0, 0, 0, size, size, high[n]);
        }
        for (i = 0; i < 2; i++) {
            var gx = libretro_memory_peek(machine.core, LibretroMemory.SaveRam, LR_PAINT_PLACES + i * 8), gy = libretro_memory_peek(machine.core, LibretroMemory.SaveRam, LR_PAINT_PLACES + 4 + i * 8), r = rollers[i];
            q = place(gx, gy); n = clamp(gy, 0, H - 1) * W + clamp(gx, 0, W - 1);
            to = [q[0], q[1], z + high[n] + 0.062];
            r.at = (r.at == undefined || point_distance(r.at[0], r.at[1], to[0], to[1]) > 0.6) ? to : lr_v_mix(r.at, to, 1 - exp(-dt * 16));
            r.thing.hidden = false;
            r.thing.matrix = matrix_build(r.at[0], r.at[1], r.at[2], 0, 0, 0, 0.062, 0.062, 0.062);
        }
    };
    static clean = function() { buffer_delete(memory); };
}

/// A game as a prize: machine number i waits in a present. Three gold coins lie in the arcade; with the third the present
/// opens and the machine is there to play. take(x, y): who walks there takes what lies there
function LrPrize(_A, i) constructor {
    A = _A; stage = A.stage; machine = A.machines[i]; index = i; open = 0; got = 0; unlocked = false; coins = []; time = 0;
    var m = new LrMesh(), k, a, s, w = 0.42, d = 0.47, h = 2.12, paper = #6a28d8, gold = #ffc040;
    // one side: a wall that stands on its lower edge, middle at 0, looking to -y
    static side_model = function(w, h, paper, gold) {
        var m = new LrMesh(), k, i;
        m.paint(paper, 0.22, 0.10, 9, 0.05); m.box(-w, 0, 0, w, 0.018, h, 0.004);
        m.paint(merge_colour(paper, c_white, 0.35), 0.3, 0.06, 9, 0.05);
        for (k = 0; k < 9; k++) for (i = 0; i < 4; i++) { var px = -w + w * 2 * (i + 0.25 + 0.5 * (k & 1)) / 4; if (abs(px) > 0.09 && abs(px) < w - 0.03) m.ball(px, 0, 0.12 + k * 0.235, 0.030, 0.003, 0.030, 14); }
        m.paint(gold, 0.18, 0.5, 9, 0.10); m.box(-0.055, -0.008, 0, 0.055, 0.02, h, 0.004);
        return m.done();
    };
    sides = [];
    var long = side_model(w, h, paper, gold), short = side_model(d, h, paper, gold);
    for (k = 0; k < 4; k++) sides[k] = stage.add((k & 1) ? short : long);
    m.paint(paper, 0.22, 0.10, 9, 0.05); m.box(-w - 0.02, -d - 0.02, 0, w + 0.02, d + 0.02, 0.05, 0.01);
    m.paint(gold, 0.18, 0.5, 9, 0.12); m.box(-0.055, -d - 0.03, -0.002, 0.055, d + 0.03, 0.056, 0.006); m.box(-w - 0.03, -0.055, -0.002, w + 0.03, 0.055, 0.056, 0.006);
    for (s = -1; s <= 1; s += 2) { var loop = []; for (a = 0; a <= 16; a++) { var q = a * 22.5; loop[a] = [s * (0.015 + 0.13 * (1 - dcos(q)) * 0.9), 0.02 * dsin(q), 0.075 + 0.085 * dsin(q) + 0.055 * (1 - dcos(q)) * 0.5, 0.024]; } m.bar(loop, 10, false); }
    m.ball(0, 0, 0.09, 0.045, 0.045, 0.040, 18);
    lid = stage.add(m.done());
    var c = new LrMesh();
    c.paint(#ffb820, 0.16, 0.75, 9, 0.30); for (a = 0; a < 12; a++) for (k = -1; k <= 1; k += 2) { var r0 = a * 30, r1 = r0 + 15 * k; r0 -= 15 * k; c.quad([0, k * 0.010, 0], [dcos(r1 + 15 * k) * 0.082, k * 0.010, dsin(r1 + 15 * k) * 0.082], [dcos(r1) * 0.082, k * 0.010, dsin(r1) * 0.082], [dcos(r0) * 0.082, k * 0.010, dsin(r0) * 0.082]); }
    c.paint(#ffe080, 0.2, 0.6, 9, 0.45); var rim = []; for (a = 0; a <= 32; a++) rim[a] = [dcos(a * 11.25) * 0.082, 0, dsin(a * 11.25) * 0.082, 0.013]; c.bar(rim, 8, false);
    c.box(-0.012, -0.017, -0.042, 0.012, 0.017, 0.042, 0.005);
    var coin = c.done(), at = [[0.62, 4.18], [1.20, 4.22], [1.78, 4.16]];
    for (k = 0; k < 3; k++) coins[k] = { thing: stage.add(coin), x: at[k][0], y: at[k][1], taken: -1 };
    var b = new LrMesh(); b.paint(#fff0a0, 0.3, 0.04, 3, 6); b.ball(0, 0, 0, 1, 1, 1, 6);
    var bit = b.done(); bits = [];
    for (k = 0; k < 40; k++) bits[k] = { thing: stage.add(bit, 0, 0, 0, 0, { hidden: true }), at: [0, 0, 0], v: [0, 0, 0], left: 0, size: 0.008 };
    next = 0;

    static burst = function(px, py, pz, n, fast) {
        for (var k = 0; k < n; k++) {
            var b = bits[next], a = k * 137.5, e = 20 + 60 * frac(k * 0.618); next = (next + 1) mod array_length(bits);
            b.at = [px, py, pz]; b.v = [dcos(a) * dcos(e) * fast, dsin(a) * dcos(e) * fast, dsin(e) * fast]; b.left = 0.5 + 0.5 * frac(k * 0.37); b.size = 0.006 + 0.008 * frac(k * 0.71);
        }
    };
    static take = function(px, py) {
        for (var k = 0; k < array_length(coins); k++) if (coins[k].taken < 0 && point_distance(px, py, coins[k].x, coins[k].y) < 0.22) { coins[k].taken = 0; got++; burst(coins[k].x, coins[k].y, 0.55, 12, 1.3); if (got == array_length(coins)) unlocked = true; }
    };
    /// without the present: the machine is simply there
    static away = function(on) {
        var k; unlocked = on; open = on ? 1 : 0; got = on ? array_length(coins) : 0;
        for (k = 0; k < array_length(coins); k++) { coins[k].taken = on ? 9 : -1; }
        for (k = 0; k < 4; k++) sides[k].hidden = on;
        lid.hidden = on; hide = on;
        step(0);
    };
    hide = false;
    static step = function(dt) {
        var k, c, b, mx = machine.x, my = machine.y - 0.03, was = open;
        time += dt;
        for (k = 0; k < array_length(coins); k++) {
            c = coins[k];
            c.thing.hidden = c.taken > 0.55;
            if (c.thing.hidden) continue;
            var up = 0.42 + 0.02 * dsin(time * 160 + k * 90), big = 1;
            if (c.taken >= 0) { c.taken += dt; up += 1.1 * lr_smooth(0, 0.5, c.taken); big = 1 - lr_smooth(0.3, 0.55, c.taken); }
            c.thing.matrix = matrix_build(c.x, c.y, up, 0, 0, time * ((c.taken >= 0) ? 900 : 170) + k * 40, 1.35 * big, 1.35 * big, 1.35 * big);
        }
        open = clamp(open + (unlocked ? dt / 1.5 : 0), 0, 1);
        if (was == 0 && open > 0) burst(mx, my - 0.5, 1.6, 28, 2.6);
        machine.halted = open < 0.12;
        machine.faded = lr_smooth(0.10, 0.45, open);
        machine.stool.hidden = open < 0.05;
        // the sides fall open like a flower, the lid flies up and away
        var fall = lr_smooth(0.05, 0.75, open), a = 90 * fall * fall * 1.0 + ((fall > 0.98) ? 0 : 0), w = 0.42, d = 0.47;
        if (!hide) for (k = 0; k < 4; k++) {
            var tc = dcos(k * 90), ts = dsin(k * 90), dist = (k & 1) ? w : d;
            // away from the middle: k 0 to the viewer, 1 right, 2 the wall, 3 left
            var n = [ts, -tc, 0], r = [tc, ts, 0], lean = (k == 0) ? a : ((k == 2) ? 0 : a * 0.98), up = [n[0] * dsin(lean), n[1] * dsin(lean), dcos(lean)], deep = lr_v_cross(up, r);
            sides[k].matrix = lr_basis([mx + n[0] * dist, my + n[1] * dist, 0.004 + 0.004 * k], r, deep, up, 1, 1, (k == 2 || k == 0) ? 1 : 1 - 0.62 * fall);
            if (k == 2) sides[k].hidden = open > 0.02;
        }
        if (!hide) { lid.matrix = matrix_build(mx + 0.2 * fall, my - 1.0 * fall, 2.12 + 2.2 * fall, 60 * fall, 25 * fall, 40 * fall, 1, 1, 1); lid.hidden = open > 0.7; }
        for (k = 0; k < array_length(bits); k++) {
            b = bits[k]; b.left -= dt; b.thing.hidden = b.left <= 0;
            if (b.left <= 0) continue;
            b.v[2] -= 3.2 * dt; b.at = lr_v_add(b.at, b.v, dt); if (b.at[2] < 0.01) { b.at[2] = 0.01; b.v[2] *= -0.4; }
            var z = b.size * min(1, b.left * 3); b.thing.matrix = matrix_build(b.at[0], b.at[1], b.at[2], 0, 0, 0, z, z, z);
        }
    };
}

/// Rings of light on the floor before each machine: as bright and wide as the machine sounds to a listener at (x, y).
/// They show what libretro_audio_set_position does with the distance
function LrRings(_A, _near, _far) constructor {
    A = _A; near = _near; far = _far; things = []; loud = []; way = []; time = 0;
    static ring = function(colour, own) {
        var m = new LrMesh(), q = [], a;
        m.paint(colour, 0.3, 0.04, 3, own);
        for (a = 0; a <= 24; a++) q[a] = [dcos(180 + a * 7.5), dsin(180 + a * 7.5), 0, 0.013];
        m.bar(q, 5, false);
        return m.done();
    };
    var i, k, own = [0.15, 0.6, 1.8, 3.6, 6.5];
    models = [];
    for (i = 0; i < 8; i++) { models[i] = []; for (k = 0; k < 5; k++) models[i][k] = ring(A.machines[i].game.trim, own[k]); loud[i] = 0; way[i] = 0; for (k = 0; k < 3; k++) things[i * 3 + k] = A.stage.add(models[i][0], 0, 0, 0, 0, { mirrored: false }); }
    static heard = function(i, px, py) { return sqr(1 - clamp((point_distance(px, py, A.machines[i].x, A.machines[i].y - 0.4) - near) / (far - near), 0, 1)); };
    static step = function(px, py, dt) {
        for (var i = 0; i < 8; i++) {
            var g = heard(i, px, py), m = A.machines[i];
            loud[i] = lerp(loud[i], g, 1 - exp(-dt * 10)); way[i] = frac(way[i] + dt * 0.9);
            for (var k = 0; k < 3; k++) {
                var u = frac(way[i] + k / 3), r = 0.32 + u * (0.20 + 1.15 * loud[i]), t = things[i * 3 + k], b = loud[i] * dsin(u * 180);
                t.hidden = b < 0.03;
                t.model = models[i][clamp(floor(b * 5.5), 0, 4)];
                t.matrix = matrix_build(m.x, m.y - 0.42, 0.012, 0, 0, 0, r, r, 1);
            }
        }
    };
    static show = function(on) { if (!on) for (var i = 0; i < array_length(things); i++) things[i].hidden = true; };
}
