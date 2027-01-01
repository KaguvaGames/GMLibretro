// The arcade's light and camera: screens and neon tubes light the room, the wet floor mirrors it, smoke and glow lie over it.

#macro LR_SCREENS 10
#macro LR_LINES 10
#macro LR_BOXES 12
#macro LR_BALLS 6

/// GameMaker's colour as light, [red, green, blue] times k
function lr_light(colour, k = 1) {
    var r = colour_get_red(colour) / 255, g = colour_get_green(colour) / 255, b = colour_get_blue(colour) / 255;
    return [r * r * k, g * g * k, b * b * k];
}
function lr_smooth(a, b, x) { x = clamp((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); }

function LrStage() constructor {
    things = [];            // { model, glass, x, y, z, turn, paper, size, hidden, ... } see add()
    floor_model = -1;
    paper = -1;             // the surface with every picture: sides, signs, panels, posters
    screens = [];           // up to 10: { x, y, z, w, h, nx, ny, nz, light: [r, g, b] }, half sizes
    lines = [];             // up to 10: { a: [x, y, z], b: [x, y, z], radius, light, on }
    boxes = [];             // up to 12: { x, y, z, turn, w, d, h }, half sizes
    balls = [];             // up to 6: [x, y, z, radius]
    ambient = [0.010, 0.010, 0.016];
    wet = 0.5; thick = 0.030; time = 0;
    eye = [0, 0, 1.5]; target = [0, 1, 1.5]; fov = 50; lean = 0;
    sharp = 3; blur = 0; light = 1.0; glow = 0.5; corners = 0.9; grain = 0.02; black = 0.012; colour = 1.08; smoke = true; mirror = true;
    wide = surface_format_is_supported(surface_rgba16float);
    own = {};               // surfaces
    empty = -1;
    us = undefined;

    static names = ["u_eye", "u_time", "u_ambient", "u_screen_at", "u_screen_way", "u_screen_col", "u_line_a", "u_line_b", "u_line_col", "u_box_at", "u_box_size", "u_ball", "u_mirrors", "u_mirror", "u_paper_at",
        "u_view", "u_size", "u_part", "u_tint_low", "u_tint_mid", "u_tint_high", "u_fine", "u_glass", "u_left", "u_right", "u_down", "u_thick", "u_way", "u_pixel", "u_lens", "u_grade"];
    static uniforms = function(sh) {
        var u = {}, i;
        for (i = 0; i < array_length(names); i++) u[$ names[i]] = shader_get_uniform(sh, names[i]);
        return u;
    };

    static add = function(model, px = 0, py = 0, pz = 0, turn = 0, more = {}) {
        var t = { model: model, at: [px, py, pz], turn: turn, matrix: matrix_build(px, py, pz, 0, 0, turn, 1, 1, 1), paper: [0, 0, 1, 1], glass: false, hidden: false, mirrored: true };
        struct_foreach(more, method(t, function(k, v) { self[$ k] = v; }));
        array_push(things, t);
        return t;
    };
    static surface = function(name, w, h, is_wide) {
        w = max(1, floor(w)); h = max(1, floor(h));
        var s = own[$ name];
        if (s != undefined && surface_exists(s) && surface_get_width(s) == w && surface_get_height(s) == h) return s;
        if (s != undefined && surface_exists(s)) surface_free(s);
        s = (is_wide && wide) ? surface_create(w, h, surface_rgba16float) : surface_create(w, h);
        own[$ name] = s;
        return s;
    };
    static send_lights = function(u) {
        shader_set_uniform_f_array(u.u_screen_at, data.at); shader_set_uniform_f_array(u.u_screen_way, data.way); shader_set_uniform_f_array(u.u_screen_col, data.col);
        shader_set_uniform_f_array(u.u_line_a, data.la); shader_set_uniform_f_array(u.u_line_b, data.lb); shader_set_uniform_f_array(u.u_line_col, data.lc);
    };
    static gather = function() {
        var i, k, s;
        data = { at: array_create(LR_SCREENS * 4, 0), way: array_create(LR_SCREENS * 4, 0), col: array_create(LR_SCREENS * 4, 0), la: array_create(LR_LINES * 4, 0), lb: array_create(LR_LINES * 4, 0), lc: array_create(LR_LINES * 4, 0),
            ba: array_create(LR_BOXES * 4, 0), bs: array_create(LR_BOXES * 4, 0.001), bb: array_create(LR_BALLS * 4, 0) };
        for (i = 0; i < LR_SCREENS; i++) {
            k = i * 4;
            if (i < array_length(screens)) {
                s = screens[i];
                data.at[k] = s.x; data.at[k + 1] = s.y; data.at[k + 2] = s.z; data.at[k + 3] = s.w;
                data.way[k] = s.nx; data.way[k + 1] = s.ny; data.way[k + 2] = s.nz; data.way[k + 3] = s.h;
                data.col[k] = s.light[0]; data.col[k + 1] = s.light[1]; data.col[k + 2] = s.light[2]; data.col[k + 3] = s[$ "side"] ?? 0;
            }
            else { data.at[k + 2] = -99; data.at[k + 3] = 0.001; data.way[k + 1] = 1; data.way[k + 2] = -0.01; data.way[k + 3] = 0.001; }
        }
        for (i = 0; i < LR_LINES; i++) {
            k = i * 4;
            if (i < array_length(lines)) {
                s = lines[i];
                data.la[k] = s.a[0]; data.la[k + 1] = s.a[1]; data.la[k + 2] = s.a[2]; data.la[k + 3] = s.radius;
                data.lb[k] = s.b[0]; data.lb[k + 1] = s.b[1]; data.lb[k + 2] = s.b[2]; data.lb[k + 3] = s[$ "side"] ?? 0;
                data.lc[k] = s.light[0]; data.lc[k + 1] = s.light[1]; data.lc[k + 2] = s.light[2]; data.lc[k + 3] = s.on;
            }
            else { data.la[k + 2] = -99; data.lb[k] = 1; data.lb[k + 2] = -99; }
        }
        for (i = 0; i < LR_BOXES; i++) {
            k = i * 4;
            if (i < array_length(boxes)) {
                s = boxes[i];
                data.ba[k] = s.x; data.ba[k + 1] = s.y; data.ba[k + 2] = s.z; data.ba[k + 3] = dcos(-s.turn);
                data.bs[k] = s.w; data.bs[k + 1] = s.d; data.bs[k + 2] = s.h; data.bs[k + 3] = dsin(-s.turn);
            }
            else data.ba[k + 2] = -99;
        }
        for (i = 0; i < LR_BALLS; i++) {
            k = i * 4;
            if (i < array_length(balls)) { s = balls[i]; data.bb[k] = s[0]; data.bb[k + 1] = s[1]; data.bb[k + 2] = s[2]; data.bb[k + 3] = s[3]; }
            else data.bb[k + 2] = -99;
        }
    };
    static models = function(mirrored, view, projection, h) {
        var i, t, u, pass, ez = mirrored ? -eye[2] : eye[2];
        matrix_set(matrix_view, view); matrix_set(matrix_projection, projection);
        for (pass = 0; pass < 2; pass++) {
            var sh = pass ? shd_lr_glass : shd_lr_solid;
            u = pass ? us.glass : us.solid;
            shader_set(sh);
            shader_set_uniform_f(u.u_eye, eye[0], eye[1], ez);
            shader_set_uniform_f(u.u_mirror, mirrored ? 1 : 0);
            if (pass) gpu_set_tex_filter(true);
            else {
                send_lights(u);
                shader_set_uniform_f(u.u_time, time);
                shader_set_uniform_f_array(u.u_ambient, ambient);
                shader_set_uniform_f_array(u.u_box_at, data.ba); shader_set_uniform_f_array(u.u_box_size, data.bs); shader_set_uniform_f_array(u.u_ball, data.bb);
                texture_set_stage(us.s_paper, surface_exists(paper) ? surface_get_texture(paper) : -1);
                gpu_set_tex_filter_ext(us.s_paper, true);
            }
            for (i = 0; i < array_length(things); i++) {
                t = things[i];
                if (t.hidden || t.glass != (pass == 1) || (mirrored && !t.mirrored)) continue;
                matrix_set(matrix_world, t.matrix);
                if (pass) {
                    var m = t.show;
                    if (!surface_exists(m.picture)) continue;
                    var sw = surface_get_width(m.picture), sh2 = surface_get_height(m.picture), g = 2 * dtan(fov / 2) / h;
                    shader_set_uniform_f(u.u_size, sw, sh2, m.dots, m.bright * (m[$ "faded"] ?? 1));
                    shader_set_uniform_f_array(u.u_part, m.part);
                    shader_set_uniform_f_array(u.u_tint_low, m.tint_low); shader_set_uniform_f_array(u.u_tint_mid, m.tint_mid); shader_set_uniform_f_array(u.u_tint_high, m.tint_high);
                    shader_set_uniform_f(u.u_fine, g * sw * m.part[2] / m.metres[0], g * sh2 * m.part[3] / m.metres[1]);
                    shader_set_uniform_f(u.u_glass, m.flat, m.warm, frac(time), m.noise);
                    vertex_submit(t.model, pr_trianglelist, surface_get_texture(m.picture));
                }
                else {
                    shader_set_uniform_f_array(u.u_paper_at, t.paper);
                    vertex_submit(t.model, pr_trianglelist, -1);
                }
            }
            shader_reset();
        }
        matrix_set(matrix_world, matrix_build_identity());
    };
    /// Draws the room into a surface of its own and returns it
    static draw = function(w, h, big = 1) {
        if (us == undefined) {
            us = { solid: uniforms(shd_lr_solid), glass: uniforms(shd_lr_glass), floor: uniforms(shd_lr_floor), haze: uniforms(shd_lr_haze), smooth: uniforms(shd_lr_smooth), soften: uniforms(shd_lr_soften), post: uniforms(shd_lr_post),
                s_paper: shader_get_sampler_index(shd_lr_solid, "u_paper"), s_picture: shader_get_sampler_index(shd_lr_floor, "u_picture"), s_blurred: shader_get_sampler_index(shd_lr_floor, "u_blurred"),
                s_haze: shader_get_sampler_index(shd_lr_post, "u_haze"), s_a: shader_get_sampler_index(shd_lr_post, "u_glow_a"), s_b: shader_get_sampler_index(shd_lr_post, "u_glow_b"), s_c: shader_get_sampler_index(shd_lr_post, "u_glow_c") };
        }
        var old_view = matrix_get(matrix_view), old_projection = matrix_get(matrix_projection), old_world = matrix_get(matrix_world), W = floor(w * big), H = floor(h * big), i;
        // Direct3D and OpenGL draw into pictures the other way round
        var up = (os_type == os_windows && os_browser == browser_not_a_browser) ? 1 : -1;
        var fx = target[0] - eye[0], fy = target[1] - eye[1], fz = target[2] - eye[2], d = sqrt(fx * fx + fy * fy + fz * fz);
        fx /= d; fy /= d; fz /= d;
        var flat = max(0.0001, sqrt(fx * fx + fy * fy)), rx = fy / flat, ry = -fx / flat, ux = -fz * fx / flat, uy = -fz * fy / flat, uz = flat;
        var lc = dcos(lean), ls = dsin(lean), sx = rx * lc + ux * ls, sy = ry * lc + uy * ls, sz = uz * ls, tx = ux * lc - rx * ls, ty = uy * lc - ry * ls, tz = uz * lc;
        var view = matrix_build_lookat(eye[0], eye[1], eye[2], target[0], target[1], target[2], tx, ty, tz), projection = matrix_build_projection_perspective_fov(up * fov, -up * W / H, 0.03, 60);
        gather();
        gpu_push_state();
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true); gpu_set_cullmode(cull_noculling); gpu_set_blendenable(false); gpu_set_tex_repeat(false); gpu_set_tex_filter(true);
        var room_picture = surface("room_picture", W, H, true), low = surface("low", W div 2, H div 2, true);
        if (mirror && floor_model != -1) {
            surface_set_target(low);
            draw_clear_alpha(c_black, 1);
            models(true, view, projection, H div 2);
            surface_reset_target();
        }
        else if (floor_model != -1) { surface_set_target(low); draw_clear_alpha(c_black, 1); surface_reset_target(); }
        var low2 = surface("low2", w div 4, h div 4, true), low3 = surface("low3", w div 8, h div 8, true);
        if (floor_model != -1) { gpu_set_ztestenable(false); soften(low, low2, 0, 1); soften(low2, low3, 0, 1); gpu_set_ztestenable(true); }
        surface_set_target(room_picture);
        draw_clear_alpha(c_black, 1);
        models(false, view, projection, H);
        if (floor_model != -1) {
            matrix_set(matrix_view, view); matrix_set(matrix_projection, projection);
            shader_set(shd_lr_floor);
            var u = us.floor;
            send_lights(u);
            shader_set_uniform_f(u.u_eye, eye[0], eye[1], eye[2]);
            shader_set_uniform_f(u.u_mirror, 0);
            shader_set_uniform_f(u.u_time, time);
            shader_set_uniform_f_array(u.u_ambient, ambient);
            shader_set_uniform_f_array(u.u_box_at, data.ba); shader_set_uniform_f_array(u.u_box_size, data.bs); shader_set_uniform_f_array(u.u_ball, data.bb);
            shader_set_uniform_f(u.u_view, W div 2, H div 2, -up, wet);
            shader_set_uniform_f(u.u_mirrors, mirror ? 1 : 0);
            texture_set_stage(us.s_picture, surface_get_texture(low)); texture_set_stage(us.s_blurred, surface_get_texture(low3));
            gpu_set_tex_filter_ext(us.s_picture, true); gpu_set_tex_filter_ext(us.s_blurred, true);
            vertex_submit(floor_model, pr_trianglelist, -1);
            shader_reset();
        }
        surface_reset_target();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
        if (big > 1.3) room_picture = smoothed(room_picture, surface("smooth1", w, h, true), 1);
        room_picture = smoothed(room_picture, surface("smooth2", w, h, true), 0);
        // what glows, in three sizes
        var g1 = surface("g1", w div 2, h div 2, true), g2 = surface("g2", w div 4, h div 4, true), g3 = surface("g3", w div 8, h div 8, true), g4 = surface("g4", w div 16, h div 16, true), g5 = surface("g5", w div 32, h div 32, true);
        var a = soften(room_picture, g1, 0.7, 1);
        soften(g1, g2, 0, 1); soften(g2, g3, 0, 1); soften(g3, g4, 0, 1); soften(g4, g5, 0, 1);
        var b2 = surface("b2", w div 4, h div 4, true), b4 = surface("b4", w div 16, h div 16, true), b5 = surface("b5", w div 32, h div 32, true);
        soften(g2, b2, 0, 1); soften(g4, b4, 0, 1); soften(g5, b5, 0, 1);
        var haze = surface("haze", w div 3, h div 3, true), hazy = surface("hazy", w div 3, h div 3, true);
        surface_set_target(haze);
        draw_clear_alpha(c_black, 1);
        if (smoke && thick > 0) {
            shader_set(shd_lr_haze);
            var v = us.haze, th = dtan(fov / 2), tw = th * W / H;
            send_lights(v);
            shader_set_uniform_f(v.u_eye, eye[0], eye[1], eye[2]);
            shader_set_uniform_f(v.u_left, fx - sx * tw + tx * th, fy - sy * tw + ty * th, fz - sz * tw + tz * th);
            shader_set_uniform_f(v.u_right, 2 * sx * tw, 2 * sy * tw, 2 * sz * tw);
            shader_set_uniform_f(v.u_down, -2 * tx * th, -2 * ty * th, -2 * tz * th);
            shader_set_uniform_f(v.u_time, time);
            shader_set_uniform_f(v.u_thick, thick);
            gpu_set_tex_filter(false);
            draw_surface_stretched(room_picture, 0, 0, w div 3, h div 3);
            gpu_set_tex_filter(true);
            shader_reset();
        }
        surface_reset_target();
        soften(haze, hazy, 0, 1); soften(hazy, haze, 0, 1);
        var out = surface("out", w, h, false), p = us.post;
        surface_set_target(out);
        shader_set(shd_lr_post);
        texture_set_stage(us.s_haze, surface_get_texture(haze)); texture_set_stage(us.s_a, surface_get_texture(b2)); texture_set_stage(us.s_b, surface_get_texture(b4)); texture_set_stage(us.s_c, surface_get_texture(b5));
        shader_set_uniform_f(p.u_pixel, 1 / w, 1 / h, frac(time * 7.13), 0);
        shader_set_uniform_f(p.u_lens, sharp, blur * h / 720, light, glow);
        shader_set_uniform_f(p.u_grade, corners, grain, black, colour);
        draw_surface_stretched(room_picture, 0, 0, w, h);
        shader_reset();
        surface_reset_target();
        gpu_pop_state();
        matrix_set(matrix_view, old_view); matrix_set(matrix_projection, old_projection); matrix_set(matrix_world, old_world);
        return out;
    };
    static soften = function(from, to, least, k) {
        surface_set_target(to);
        shader_set(shd_lr_soften);
        shader_set_uniform_f(us.soften.u_way, 1 / surface_get_width(to), 1 / surface_get_height(to), least, k);
        draw_surface_stretched(from, 0, 0, surface_get_width(to), surface_get_height(to));
        shader_reset();
        surface_reset_target();
    };
    static smoothed = function(from, to, half) {
        surface_set_target(to);
        shader_set(shd_lr_smooth);
        shader_set_uniform_f(us.smooth.u_pixel, 1 / surface_get_width(from), 1 / surface_get_height(from), half);
        draw_surface_stretched(from, 0, 0, surface_get_width(to), surface_get_height(to));
        shader_reset();
        surface_reset_target();
        return to;
    };
    static clean = function() {
        struct_foreach(own, function(k, s) { if (surface_exists(s)) surface_free(s); });
        own = {};
    };
}

/// A line in a file, for whoever makes pictures of a page (GMLIBRETRO_SHOW, GMLIBRETRO_STILLS)
function lr_note(text) {
    if (global.lr_show == "") return;
    var f = file_text_open_append("gmlibretro_show/notes.txt");
    file_text_write_string(f, $"{current_time} {text}");
    file_text_writeln(f);
    file_text_close(f);
}
