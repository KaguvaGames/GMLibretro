// Models of the arcade, made with code. Metres: x to the right, y away from the viewer, z up.

/// What the shaders of the arcade read: place, way, colour, place in the picture, stuff (kind, roughness, shine, light of its own)
function lr_model_format() {
    static f = undefined;
    if (f == undefined) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
        f = vertex_format_end();
    }
    return f;
}

function LrMesh() constructor {
    b = vertex_create_buffer();
    vertex_begin(b, lr_model_format());
    colour = c_white; kind = 0; rough = 0.5; shine = 0.04; own = 0;

    static paint = function(_colour, _rough = 0.5, _shine = 0.04, _kind = 0, _own = 0) {
        colour = _colour; rough = _rough; shine = _shine; kind = _kind; own = _own;
        return self;
    };
    static point = function(px, py, pz, nx, ny, nz, u = 0, v = 0) {
        vertex_position_3d(b, px, py, pz);
        vertex_normal(b, nx, ny, nz);
        vertex_colour(b, colour, 1);
        vertex_texcoord(b, u, v);
        vertex_float4(b, kind, rough, shine, own);
    };
    /// four corners around, the picture's corners (u1, v1) at p, (u2, v1) at q, (u2, v2) at r, (u1, v2) at s
    static quad = function(p, q, r, s, u1 = 0, v1 = 0, u2 = 1, v2 = 1) {
        var ax = q[0] - p[0], ay = q[1] - p[1], az = q[2] - p[2], bx = s[0] - p[0], by = s[1] - p[1], bz = s[2] - p[2];
        var nx = ay * bz - az * by, ny = az * bx - ax * bz, nz = ax * by - ay * bx, d = max(0.0000001, sqrt(nx * nx + ny * ny + nz * nz));
        nx /= d; ny /= d; nz /= d;
        point(p[0], p[1], p[2], nx, ny, nz, u1, v1); point(q[0], q[1], q[2], nx, ny, nz, u2, v1); point(r[0], r[1], r[2], nx, ny, nz, u2, v2);
        point(p[0], p[1], p[2], nx, ny, nz, u1, v1); point(r[0], r[1], r[2], nx, ny, nz, u2, v2); point(s[0], s[1], s[2], nx, ny, nz, u1, v2);
    };
    /// a box with soft edges
    static box = function(x1, y1, z1, x2, y2, z2, soft = 0.01) {
        static way = [[0, 1, 2, 1], [0, 1, 2, -1], [1, 2, 0, 1], [1, 2, 0, -1], [2, 0, 1, 1], [2, 0, 1, -1]];
        var lo = [min(x1, x2), min(y1, y2), min(z1, z2)], hi = [max(x1, x2), max(y1, y2), max(z1, z2)];
        soft = min(soft, (hi[0] - lo[0]) * 0.49, (hi[1] - lo[1]) * 0.49, (hi[2] - lo[2]) * 0.49);
        var g = array_create(16), i, j, k, w, t, c;
        for (k = 0; k < 6; k++) {
            w = way[k];
            for (j = 0; j < 4; j++) for (i = 0; i < 4; i++) {
                var n = [0, 0, 0], q = [0, 0, 0];
                n[w[2]] = w[3];
                n[w[0]] = (i == 0) ? -1 : ((i == 3) ? 1 : 0);
                n[w[1]] = (j == 0) ? -1 : ((j == 3) ? 1 : 0);
                var d = sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]);
                for (c = 0; c < 3; c++) n[c] /= d;
                q[w[2]] = (w[3] > 0) ? hi[w[2]] - soft : lo[w[2]] + soft;
                q[w[0]] = (i < 2) ? lo[w[0]] + soft : hi[w[0]] - soft;
                q[w[1]] = (j < 2) ? lo[w[1]] + soft : hi[w[1]] - soft;
                g[j * 4 + i] = [q[0] + n[0] * soft, q[1] + n[1] * soft, q[2] + n[2] * soft, n[0], n[1], n[2], (q[w[0]] + n[w[0]] * soft - lo[w[0]]) , (q[w[1]] + n[w[1]] * soft - lo[w[1]])];
            }
            for (j = 0; j < 3; j++) for (i = 0; i < 3; i++) {
                t = [g[j * 4 + i], g[j * 4 + i + 1], g[j * 4 + i + 5], g[j * 4 + i], g[j * 4 + i + 5], g[j * 4 + i + 4]];
                for (c = 0; c < 6; c++) point(t[c][0], t[c][1], t[c][2], t[c][3], t[c][4], t[c][5], t[c][6], t[c][7]);
            }
        }
    };
    /// a round bar along points [[x, y, z, radius], ...], its ends closed with half balls
    static bar = function(points, sides = 10, ends = true) {
        var n = array_length(points), rings = [], i, k, p, a, q;
        var list = [];
        if (ends) {
            // half balls at the ends, as more rings
            var f = points[0], g = points[1], d = max(0.0001, point_distance_3d(f[0], f[1], f[2], g[0], g[1], g[2]));
            for (k = 0; k < 3; k++) { a = 90 - k * 30; list[k] = [f[0] - (g[0] - f[0]) / d * f[3] * dsin(a), f[1] - (g[1] - f[1]) / d * f[3] * dsin(a), f[2] - (g[2] - f[2]) / d * f[3] * dsin(a), max(0.0001, f[3] * dcos(a)), dsin(a) * -1]; }
        }
        for (i = 0; i < n; i++) array_push(list, [points[i][0], points[i][1], points[i][2], points[i][3], 0]);
        if (ends) {
            var f = points[n - 1], g = points[n - 2], d = max(0.0001, point_distance_3d(f[0], f[1], f[2], g[0], g[1], g[2]));
            for (k = 1; k <= 3; k++) { a = k * 30; array_push(list, [f[0] - (g[0] - f[0]) / d * f[3] * dsin(a), f[1] - (g[1] - f[1]) / d * f[3] * dsin(a), f[2] - (g[2] - f[2]) / d * f[3] * dsin(a), max(0.0001, f[3] * dcos(a)), dsin(a)]); }
        }
        n = array_length(list);
        var ux = 0, uy = 0, uz = 1, long = 0;
        for (i = 0; i < n; i++) {
            p = list[max(0, i - 1)]; q = list[min(n - 1, i + 1)];
            var tx = q[0] - p[0], ty = q[1] - p[1], tz = q[2] - p[2], d = max(0.000001, sqrt(tx * tx + ty * ty + tz * tz));
            tx /= d; ty /= d; tz /= d;
            // the last ring's "up", made straight to this way: no twist
            var k0 = ux * tx + uy * ty + uz * tz;
            if (i == 0 && abs(k0) > 0.95) { ux = 1; uy = 0; uz = 0; k0 = tx; }
            ux -= tx * k0; uy -= ty * k0; uz -= tz * k0;
            d = max(0.000001, sqrt(ux * ux + uy * uy + uz * uz)); ux /= d; uy /= d; uz /= d;
            var sx = ty * uz - tz * uy, sy = tz * ux - tx * uz, sz = tx * uy - ty * ux, ring = array_create(sides + 1), e = list[i][4], c0 = sqrt(max(0, 1 - e * e));
            if (i > 0) long += point_distance_3d(list[i][0], list[i][1], list[i][2], list[i - 1][0], list[i - 1][1], list[i - 1][2]);
            for (k = 0; k <= sides; k++) {
                a = k * 360 / sides;
                var c = dcos(a), s = dsin(a), nx = ux * c + sx * s, ny = uy * c + sy * s, nz = uz * c + sz * s, r = list[i][3];
                ring[k] = [list[i][0] + nx * r, list[i][1] + ny * r, list[i][2] + nz * r, nx * c0 + tx * e, ny * c0 + ty * e, nz * c0 + tz * e, k / sides, long];
            }
            rings[i] = ring;
        }
        weave(rings);
    };
    /// joins rings of points [x, y, z, nx, ny, nz, u, v]
    static weave = function(rings) {
        var i, k, m, p, q, r, s;
        for (i = 0; i < array_length(rings) - 1; i++) {
            m = min(array_length(rings[i]), array_length(rings[i + 1])) - 1;
            for (k = 0; k < m; k++) {
                p = rings[i][k]; q = rings[i][k + 1]; r = rings[i + 1][k + 1]; s = rings[i + 1][k];
                point(p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7]); point(q[0], q[1], q[2], q[3], q[4], q[5], q[6], q[7]); point(r[0], r[1], r[2], r[3], r[4], r[5], r[6], r[7]);
                point(p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7]); point(r[0], r[1], r[2], r[3], r[4], r[5], r[6], r[7]); point(s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7]);
            }
        }
    };
    /// turned on a lathe around (cx, cy): profile [[radius, z], ...] from below to above
    static turned = function(cx, cy, profile, sides = 20) {
        var n = array_length(profile), rings = [], i, k, p, q, a;
        for (i = 0; i < n - 1; i++) {
            // each part has its own ways: edges stay sharp unless they are flat ones
            p = profile[i]; q = profile[i + 1];
            var dr = q[0] - p[0], dz = q[1] - p[1], d = max(0.000001, sqrt(dr * dr + dz * dz)), nr = dz / d, nz = -dr / d, r1 = [], r2 = [];
            for (k = 0; k <= sides; k++) {
                a = k * 360 / sides;
                r1[k] = [cx + dcos(a) * p[0], cy + dsin(a) * p[0], p[1], dcos(a) * nr, dsin(a) * nr, nz, k / sides, p[1]];
                r2[k] = [cx + dcos(a) * q[0], cy + dsin(a) * q[0], q[1], dcos(a) * nr, dsin(a) * nr, nz, k / sides, q[1]];
            }
            weave([r1, r2]);
        }
    };
    static ball = function(cx, cy, cz, rx, ry = undefined, rz = undefined, sides = 14) {
        ry ??= rx; rz ??= rx;
        var rings = [], i, k, m = sides div 2;
        for (i = 0; i <= m; i++) {
            var a = -90 + 180 * i / m, ring = [];
            for (k = 0; k <= sides; k++) {
                var c = dcos(k * 360 / sides) * dcos(a), s = dsin(k * 360 / sides) * dcos(a), t = dsin(a), nx = c / rx, ny = s / ry, nz = t / rz, d = sqrt(nx * nx + ny * ny + nz * nz);
                ring[k] = [cx + c * rx, cy + s * ry, cz + t * rz, nx / d, ny / d, nz / d, k / sides, i / m];
            }
            rings[i] = ring;
        }
        weave(rings);
    };
    static done = function() {
        vertex_end(b);
        vertex_freeze(b);
        return b;
    };
}

/// The front of a cabinet from the side: [how far to the front, height] from below to above. Two shapes
function lr_cabinet_side(shape) {
    shape = shape mod 2;
    if (shape == 1) return [[0.26, 0.00], [0.27, 0.12], [0.24, 0.80], [0.40, 0.90], [0.44, 0.94], [0.43, 0.99], [0.20, 1.05], [0.17, 1.10], [0.05, 1.62], [0.15, 1.68], [0.24, 1.76], [0.26, 1.86], [0.22, 1.95], [0.12, 1.99]];
    return [[0.30, 0.00], [0.31, 0.10], [0.30, 0.82], [0.43, 0.92], [0.45, 0.955], [0.44, 0.99], [0.19, 1.05], [0.165, 1.08], [0.045, 1.62], [0.27, 1.69], [0.285, 1.71], [0.285, 1.93], [0.26, 1.96]];
}

/// A cabinet around (0, 0), its front to -y. paint: { body, trim, dark } colours. The glass, the stick and the buttons are models of their own
function lr_model_cabinet(shape, body, trim, edge_light) {
    var wide = (shape >= 2), glass_shape = shape;
    shape = shape mod 2;
    var m = new LrMesh(), side = lr_cabinet_side(shape), n = array_length(side), i, s, p, q, top = side[n - 1][1], black = #0c0c10;
    var paint_rough = 0.22, shine = 0.05;
    for (s = -1; s <= 1; s += 2) {
        var xo = 0.335 * s, xi = 0.31 * s;
        for (i = 0; i < n - 1; i++) {
            p = side[i]; q = side[i + 1];
            // outside with its picture (u: from the back to the front), inside black
            m.paint(c_white, paint_rough, shine, 1);
            var u1 = 0.02, u2 = 0.459, h = 2.0;
            var up = lerp(u1, u2, (p[0] + 0.40) / 0.86), uq = lerp(u1, u2, (q[0] + 0.40) / 0.86), vp = 0.988 - 0.718 * p[1] / h, vq = 0.988 - 0.718 * q[1] / h;
            var a = [xo, 0.40, p[1]], b2 = [xo, -p[0], p[1]], c = [xo, -q[0], q[1]], d = [xo, 0.40, q[1]];
            m.point(a[0], a[1], a[2], s, 0, 0, u1, vp); m.point(b2[0], b2[1], b2[2], s, 0, 0, up, vp); m.point(c[0], c[1], c[2], s, 0, 0, uq, vq);
            m.point(a[0], a[1], a[2], s, 0, 0, u1, vp); m.point(c[0], c[1], c[2], s, 0, 0, uq, vq); m.point(d[0], d[1], d[2], s, 0, 0, u1, vq);
            m.paint(black, 0.35, 0.04);
            m.point(xi, 0.38, p[1], -s, 0, 0); m.point(xi, -p[0], p[1], -s, 0, 0); m.point(xi, -q[0], q[1], -s, 0, 0);
            m.point(xi, 0.38, p[1], -s, 0, 0); m.point(xi, -q[0], q[1], -s, 0, 0); m.point(xi, 0.38, q[1], -s, 0, 0);
        }
        // the edge: a strip of light or of rubber
        var path = [];
        for (i = 0; i < n; i++) path[i] = [(xo + xi) / 2, -side[i][0], side[i][1], 0.0135];
        array_push(path, [(xo + xi) / 2, 0.40, top, 0.0135]);
        m.paint(trim, 0.3, 0.05, edge_light > 0 ? 3 : 0, edge_light);
        m.bar(path, 8, false);
    }
    // between the sides
    var hx = 0.31, foot = side[2], lip = side[3], rim = side[5], desk = side[6], low = side[7], high = side[8], sign_low = side[9];
    m.paint(black, 0.5);
    m.quad([-hx, -side[0][0] + 0.05, 0.09], [hx, -side[0][0] + 0.05, 0.09], [hx, -side[0][0] + 0.05, 0], [-hx, -side[0][0] + 0.05, 0]);
    m.paint(c_white, paint_rough + 0.06, shine, 1);
    m.quad([-hx, -foot[0] + 0.012, foot[1]], [hx, -foot[0] + 0.012, foot[1]], [hx, -side[1][0] + 0.012, 0.09], [-hx, -side[1][0] + 0.012, 0.09], 0.52, 0.403, 0.98, 0.988);
    m.paint(black, 0.4);
    m.quad([-hx, -lip[0] + 0.01, lip[1]], [hx, -lip[0] + 0.01, lip[1]], [hx, -foot[0] + 0.012, foot[1]], [-hx, -foot[0] + 0.012, foot[1]]);
    m.paint(merge_colour(body, c_black, 0.4), 0.3);
    m.quad([-hx, -rim[0] + 0.004, rim[1]], [hx, -rim[0] + 0.004, rim[1]], [hx, -lip[0] + 0.004, lip[1]], [-hx, -lip[0] + 0.004, lip[1]]);
    m.paint(c_white, 0.28, 0.05, 1);
    m.quad([-hx, -desk[0], desk[1] - 0.004], [hx, -desk[0], desk[1] - 0.004], [hx, -rim[0] + 0.004, rim[1]], [-hx, -rim[0] + 0.004, rim[1]], 0.52, 0.27, 0.98, 0.388);
    m.paint(black, 0.32, 0.05);
    m.quad([-hx, -low[0] + 0.004, low[1]], [hx, -low[0] + 0.004, low[1]], [hx, -desk[0], desk[1] - 0.004], [-hx, -desk[0], desk[1] - 0.004]);
    // the frame of the picture leads down to the glass
    var g = lr_cabinet_glass(glass_shape), gx = g.w / 2 + 0.004, cy = -low[0] + 0.004, cz = low[1], hy = -high[0] + 0.004, hz = high[1];
    var c1 = [-gx, g.y1, g.z1], c2 = [gx, g.y1, g.z1], c3 = [gx, g.y2, g.z2], c4 = [-gx, g.y2, g.z2];
    m.paint(#131318, 0.30, 0.05);
    m.quad([-hx, cy, cz], [hx, cy, cz], c2, c1);
    m.quad(c4, c3, [hx, hy, hz], [-hx, hy, hz]);
    m.quad([-hx, cy, cz], c1, c4, [-hx, hy, hz]);
    m.quad(c2, [hx, cy, cz], [hx, hy, hz], c3);
    if (wide) {
        // a wide picture leaves room: a lit line around it, and two bands in the machine's colours
        var ox = g.w / 2 + 0.010, uy = (g.y2 - g.y1) / g.h, uz = (g.z2 - g.z1) / g.h, e = 0.012, f1 = 0.004;
        var y1 = g.y1 - uy * e + g.ny * f1, z1 = g.z1 - uz * e + g.nz * f1, y2 = g.y2 + uy * e + g.ny * f1, z2 = g.z2 + uz * e + g.nz * f1;
        m.paint(trim, 0.3, 0.05, 3, 1.5);
        m.bar([[-ox, y1, z1, 0.0035], [ox, y1, z1, 0.0035], [ox, y2, z2, 0.0035], [-ox, y2, z2, 0.0035], [-ox, y1, z1, 0.0035]], 6, false);
        for (i = 0; i < 2; i++) {
            m.paint(merge_colour(i ? body : trim, c_black, 0.25), 0.3, 0.05);
            var k1 = 0.045 + i * 0.022, k2 = k1 + 0.012;
            m.quad([-hx, g.y2 + uy * k2 + 0.006, g.z2 + uz * k2], [hx, g.y2 + uy * k2 + 0.006, g.z2 + uz * k2], [hx, g.y2 + uy * k1 + 0.004, g.z2 + uz * k1], [-hx, g.y2 + uy * k1 + 0.004, g.z2 + uz * k1]);
        }
    }
    // speakers under the sign
    m.paint(#0a0a0d, 0.6);
    m.quad([-hx, -sign_low[0] + 0.01, sign_low[1]], [hx, -sign_low[0] + 0.01, sign_low[1]], [hx, hy, hz], [-hx, hy, hz]);
    m.paint(#26262e, 0.4, 0.2);
    for (s = -1; s <= 1; s += 2) for (i = 0; i < 4; i++) {
        var t = 0.22 + i * 0.17;
        m.bar([[s * 0.09, lerp(hy, -sign_low[0] + 0.01, t) - 0.001, lerp(hz, sign_low[1], t) - 0.003, 0.004], [s * 0.22, lerp(hy, -sign_low[0] + 0.01, t) - 0.001, lerp(hz, sign_low[1], t) - 0.003, 0.004]], 6);
    }
    // the sign: lit from inside
    m.paint(c_white, 0.25, 0.04, 4, 3.2);
    var su = sign_low, so = side[n - 2];
    if (shape == 1) {
        // a round one: two parts of the same picture
        su = side[10];
        var sm = side[11];
        m.quad([-hx, -so[0] + 0.012, so[1]], [hx, -so[0] + 0.012, so[1]], [hx, -sm[0] + 0.012, sm[1]], [-hx, -sm[0] + 0.012, sm[1]], 0.01, 0.006, 0.99, 0.122);
        m.quad([-hx, -sm[0] + 0.012, sm[1]], [hx, -sm[0] + 0.012, sm[1]], [hx, -su[0] + 0.012, su[1] + 0.012], [-hx, -su[0] + 0.012, su[1] + 0.012], 0.01, 0.122, 0.99, 0.236);
    }
    else m.quad([-hx, -so[0] + 0.012, so[1] - 0.012], [hx, -so[0] + 0.012, so[1] - 0.012], [hx, -su[0] + 0.012, su[1] + 0.012], [-hx, -su[0] + 0.012, su[1] + 0.012], 0.01, 0.006, 0.99, 0.236);
    if (shape == 1) {
        m.paint(body, 0.25);
        m.quad([-hx, -su[0] + 0.01, su[1] + 0.012], [hx, -su[0] + 0.01, su[1] + 0.012], [hx, -sign_low[0] + 0.01, sign_low[1]], [-hx, -sign_low[0] + 0.01, sign_low[1]]);
    }
    // its top and back
    m.paint(body, 0.3);
    m.quad([-hx, 0.40, top - 0.004], [hx, 0.40, top - 0.004], [hx, -side[n - 1][0], top - 0.004], [-hx, -side[n - 1][0], top - 0.004]);
    if (shape == 1) m.quad([-hx, -side[n - 1][0], top - 0.004], [hx, -side[n - 1][0], top - 0.004], [hx, -so[0] + 0.012, so[1]], [-hx, -so[0] + 0.012, so[1]]);
    else m.quad([-hx, -side[n - 1][0], top - 0.004], [hx, -side[n - 1][0], top - 0.004], [hx, -so[0] + 0.012, so[1] - 0.012], [-hx, -so[0] + 0.012, so[1] - 0.012]);
    m.paint(black, 0.6);
    m.quad([-hx, 0.395, top], [hx, 0.395, top], [hx, 0.395, 0], [-hx, 0.395, 0]);
    // the coin door
    var f = -foot[0];
    m.paint(#23232a, 0.35, 0.3);
    m.box(-0.135, f + 0.03, 0.26, 0.135, f - 0.008, 0.62, 0.006);
    m.paint(#3a3a44, 0.3, 0.5);
    for (s = -1; s <= 1; s += 2) {
        m.box(s * 0.065 - 0.045, f, 0.44, s * 0.065 + 0.045, f - 0.018, 0.58, 0.006);
        m.box(s * 0.065 - 0.04, f, 0.30, s * 0.065 + 0.04, f - 0.012, 0.39, 0.004);
    }
    m.paint(#ff5030, 0.3, 0.04, 3, 3.0);
    for (s = -1; s <= 1; s += 2) m.box(s * 0.065 - 0.016, f - 0.01, 0.485, s * 0.065 + 0.016, f - 0.0225, 0.535, 0.003);
    m.paint(#0a0a0c, 0.4);
    for (s = -1; s <= 1; s += 2) m.box(s * 0.065 - 0.002, f - 0.01, 0.492, s * 0.065 + 0.002, f - 0.0235, 0.528, 0.001);
    return m.done();
}

/// Where a cabinet's picture tube is: its lower edge (y1, z1), its upper edge (y2, z2), width, height
function lr_cabinet_glass(shape) {
    var side = lr_cabinet_side(shape), low = side[7], high = side[8], ly = -low[0], hy = -high[0];
    var dy = hy - ly, dz = high[1] - low[1], long = sqrt(dy * dy + dz * dz), wy = dy / long, wz = dz / long, ny = -wz, nz = wy; // n: to the player
    var h = (shape >= 2) ? 0.329 : 0.450, at = (long - h) / 2, deep = 0.035;
    return { w: (shape >= 2) ? 0.58 : 0.50, h: h, y1: ly + wy * at - ny * deep, z1: low[1] + wz * at - nz * deep, y2: ly + wy * (at + h) - ny * deep, z2: low[1] + wz * (at + h) - nz * deep, ny: ny, nz: nz };
}
/// The tube: bulges a little to the front
function lr_model_glass(shape) {
    var g = lr_cabinet_glass(shape), m = new LrMesh(), rings = [], i, j, n = 8;
    for (j = 0; j <= n; j++) {
        var ring = [], v = j / n;
        for (i = 0; i <= n; i++) {
            var u = i / n, a = u * 2 - 1, c = v * 2 - 1, out = 0.012 * (1 - a * a) * (1 - c * c);
            ring[i] = [(u - 0.5) * g.w, lerp(g.y1, g.y2, v) + g.ny * out, lerp(g.z1, g.z2, v) + g.nz * out, 0, g.ny, g.nz, u, 1 - v];
        }
        rings[j] = ring;
    }
    m.weave(rings);
    return m.done();
}
function lr_model_stick() {
    var m = new LrMesh();
    m.paint(#c8c8d4, 0.18, 0.7);
    m.bar([[0, 0, 0, 0.0065], [0, 0, 0.062, 0.006]], 8);
    m.paint(#d01830, 0.12, 0.06);
    m.ball(0, 0, 0.075, 0.0195, undefined, undefined, 16);
    return m.done();
}
function lr_model_button(colour, light) {
    var m = new LrMesh();
    m.paint(merge_colour(colour, c_black, 0.35), 0.25);
    m.turned(0, 0, [[0.0195, 0], [0.0195, 0.006], [0.015, 0.008], [0.0145, 0.004]], 18);
    m.paint(colour, 0.2, 0.05, light > 0 ? 3 : 0, light);
    m.turned(0, 0, [[0.0138, 0.002], [0.0138, 0.012], [0.0125, 0.0145], [0.0, 0.0138]], 18);
    return m.done();
}
function lr_model_stool() {
    var m = new LrMesh();
    m.paint(#b0b0bc, 0.2, 0.6);
    m.turned(0, 0, [[0.0, 0.012], [0.19, 0.010], [0.20, 0.018], [0.19, 0.028], [0.05, 0.045], [0.028, 0.07], [0.024, 0.60], [0.05, 0.62]], 28);
    var ring = [], i;
    for (i = 0; i <= 20; i++) ring[i] = [dcos(i * 18) * 0.15, dsin(i * 18) * 0.15, 0.345, 0.009];
    m.bar(ring, 8, false);
    for (i = 0; i < 3; i++) m.bar([[dcos(i * 120) * 0.02, dsin(i * 120) * 0.02, 0.345, 0.007], [dcos(i * 120) * 0.15, dsin(i * 120) * 0.15, 0.345, 0.007]], 6, false);
    m.paint(#a01838, 0.35, 0.05);
    m.turned(0, 0, [[0.05, 0.625], [0.165, 0.630], [0.180, 0.640], [0.185, 0.655], [0.183, 0.675], [0.170, 0.690], [0.12, 0.698], [0, 0.701]], 28);
    m.paint(#c0c0cc, 0.2, 0.7);
    m.turned(0, 0, [[0.184, 0.643], [0.188, 0.645], [0.188, 0.655], [0.184, 0.657]], 28);
    return m.done();
}

/// Letters of bent glass tube, on a grid 4 wide and 6 high
function lr_neon_letter(c) {
    static all_letters = {
        A: [[[0, 0], [0, 4], [1, 6], [3, 6], [4, 4], [4, 0]], [[0, 2.6], [4, 2.6]]], B: [[[0, 0], [0, 6], [3, 6], [4, 5], [4, 4], [3, 3.2], [0, 3.2]], [[3, 3.2], [4, 2.3], [4, 1], [3, 0], [0, 0]]],
        C: [[[4, 5], [3, 6], [1, 6], [0, 5], [0, 1], [1, 0], [3, 0], [4, 1]]], D: [[[0, 0], [0, 6], [2.6, 6], [4, 4.6], [4, 1.4], [2.6, 0], [0, 0]]],
        E: [[[4, 6], [0, 6], [0, 0], [4, 0]], [[0, 3.1], [3.2, 3.1]]], G: [[[4, 5], [3, 6], [1, 6], [0, 5], [0, 1], [1, 0], [3, 0], [4, 1], [4, 2.8], [2.4, 2.8]]],
        H: [[[0, 0], [0, 6]], [[4, 0], [4, 6]], [[0, 3], [4, 3]]], I: [[[2, 0], [2, 6]]], L: [[[0, 6], [0, 0], [3.8, 0]]], M: [[[0, 0], [0, 6], [2, 2.6], [4, 6], [4, 0]]],
        N: [[[0, 0], [0, 6], [4, 0], [4, 6]]], O: [[[1, 0], [0, 1], [0, 5], [1, 6], [3, 6], [4, 5], [4, 1], [3, 0], [1, 0]]], P: [[[0, 0], [0, 6], [3, 6], [4, 5], [4, 3.8], [3, 2.8], [0, 2.8]]],
        R: [[[0, 0], [0, 6], [3, 6], [4, 5], [4, 3.9], [3, 3], [0, 3]], [[2, 3], [4, 0]]], S: [[[4, 5], [3, 6], [1, 6], [0, 5], [0, 4], [1, 3.2], [3, 2.8], [4, 2], [4, 1], [3, 0], [1, 0], [0, 1]]],
F: [[[4, 6], [0, 6], [0, 0]], [[0, 3.1], [3.2, 3.1]]], J: [[[4, 6], [4, 1], [3, 0], [1, 0], [0, 1]]], K: [[[0, 0], [0, 6]], [[4, 6], [0, 2.4]], [[1.6, 3.6], [4, 0]]],
        Q: [[[1, 0], [0, 1], [0, 5], [1, 6], [3, 6], [4, 5], [4, 1], [3, 0], [1, 0]], [[2.6, 1.6], [4.2, -0.2]]], W: [[[0, 6], [1, 0], [2, 3.4], [3, 0], [4, 6]]], X: [[[0, 0], [4, 6]], [[0, 6], [4, 0]]], Z: [[[0, 6], [4, 6], [0, 0], [4, 0]]],
        n0: [[[1, 0], [0, 1], [0, 5], [1, 6], [3, 6], [4, 5], [4, 1], [3, 0], [1, 0]]], n1: [[[1, 5], [2.2, 6], [2.2, 0]]], n2: [[[0, 5], [1, 6], [3, 6], [4, 5], [4, 4], [0, 0], [4, 0]]], n3: [[[0, 5], [1, 6], [3, 6], [4, 5], [4, 4], [3, 3.1], [4, 2.2], [4, 1], [3, 0], [1, 0], [0, 1]]],
        n4: [[[3, 0], [3, 6], [0, 2], [4, 2]]], n5: [[[4, 6], [0, 6], [0, 3.4], [3, 3.4], [4, 2.4], [4, 1], [3, 0], [0, 0]]], n6: [[[3.6, 6], [1, 6], [0, 4.6], [0, 1], [1, 0], [3, 0], [4, 1], [4, 2.4], [3, 3.4], [0, 3.4]]], n7: [[[0, 6], [4, 6], [1.4, 0]]],
        n8: [[[1, 3.2], [0, 4.2], [0, 5], [1, 6], [3, 6], [4, 5], [4, 4.2], [3, 3.2], [1, 3.2], [0, 2.2], [0, 1], [1, 0], [3, 0], [4, 1], [4, 2.2], [3, 3.2]]], n9: [[[0.4, 0], [3, 0], [4, 1.4], [4, 5], [3, 6], [1, 6], [0, 5], [0, 3.6], [1, 2.6], [4, 2.6]]],
        T: [[[0, 6], [4, 6]], [[2, 6], [2, 0]]], U: [[[0, 6], [0, 1], [1, 0], [3, 0], [4, 1], [4, 6]]], V: [[[0, 6], [2, 0], [4, 6]]], Y: [[[0, 6], [2, 3], [4, 6]], [[2, 3], [2, 0]]]
    };
    return all_letters[$ (ord(c) >= 48 && ord(c) <= 57) ? "n" + c : c];
}
/// Adds bent tubes: lines of points [across, up] placed at (px, py, pz), across along (ax, ay), k: size of one step
function lr_neon(m, lines, px, py, pz, ax, ay, k, radius = 0.011) {
    for (var i = 0; i < array_length(lines); i++) {
        var l = lines[i], n = array_length(l), path = [], j;
        for (j = 0; j < n; j++) {
            // corners are bent, not broken
            var p = l[j];
            if (j > 0 && j < n - 1) {
                var a = l[j - 1], c = l[j + 1], da = point_distance(p[0], p[1], a[0], a[1]), dc = point_distance(p[0], p[1], c[0], c[1]), r = min(0.45, da * 0.4, dc * 0.4);
                var x1 = lerp(p[0], a[0], r / da), y1 = lerp(p[1], a[1], r / da), x2 = lerp(p[0], c[0], r / dc), y2 = lerp(p[1], c[1], r / dc);
                for (var t = 0; t <= 1; t += 0.25) {
                    var qx = lerp(lerp(x1, p[0], t), lerp(p[0], x2, t), t), qy = lerp(lerp(y1, p[1], t), lerp(p[1], y2, t), t);
                    array_push(path, [px + ax * qx * k, py + ay * qx * k, pz + qy * k, radius]);
                }
            }
            else array_push(path, [px + ax * p[0] * k, py + ay * p[0] * k, pz + p[1] * k, radius]);
        }
        m.bar(path, 8);
    }
}
function lr_neon_word(m, word, px, py, pz, ax, ay, k, radius = 0.011) {
    for (var i = 1; i <= string_length(word); i++) {
        var l = lr_neon_letter(string_char_at(word, i));
        if (l != undefined) lr_neon(m, l, px + ax * (i - 1) * 5.6 * k, py + ay * (i - 1) * 5.6 * k, pz, ax, ay, k, radius);
    }
}
