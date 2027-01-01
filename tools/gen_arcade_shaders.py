# Writes the shaders of the demo's arcade: they share one lighting part.   python tools/gen_arcade_shaders.py source/GMLibretro_gml
import os, sys
G = sys.argv[1]

VERTEX = '''// Every model of the arcade. in_TextureCoord1: what it is made of (kind, roughness, shine, light of its own)
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord0;
attribute vec4 in_TextureCoord1;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;
varying vec4 v_stuff;
varying vec3 v_clip;
uniform float u_mirror;     // 1: seen in the wet floor
void main()
{
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_world = w.xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_colour = in_Colour;
    v_uv = in_TextureCoord0;
    v_stuff = in_TextureCoord1;
    if (u_mirror > 0.5) w.z = -w.z;
    vec4 p = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * w);
    v_clip = p.xyw;
    gl_Position = p;
}
'''

HEAD = '''precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;
varying vec4 v_stuff;
varying vec3 v_clip;
#define SCREENS 10
#define LINES 10
#define BOXES 12
#define BALLS 6
uniform vec3 u_eye;                 // where the light goes: the eye, or its mirror image
uniform float u_time;
uniform vec3 u_ambient;
uniform vec4 u_screen_at[SCREENS];  // middle, half width
uniform vec4 u_screen_way[SCREENS]; // where it looks, half height
uniform vec4 u_screen_col[SCREENS]; // its picture's colour, which side of a wall it lights: x > w, or x < -w
uniform vec4 u_line_a[LINES];       // a tube's end, its radius
uniform vec4 u_line_b[LINES];       // the other end, which side of a wall it lights
uniform vec4 u_line_col[LINES];
uniform vec4 u_box_at[BOXES];       // what stands in the way: middle, turn
uniform vec4 u_box_size[BOXES];     // half sizes
uniform vec4 u_ball[BALLS];         // the same, round

bool walled(float px, float w) { return (w > 0.0 && px < w) || (w < 0.0 && px > -w); }
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = p - i;
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloud(vec2 p) { return soft(p) * 0.5 + soft(p * 2.03 + 7.1) * 0.27 + soft(p * 4.01 + 3.7) * 0.15 + soft(p * 8.1) * 0.08; }

// how far to the nearest thing that keeps light away
float room_near(vec3 p)
{
    float d = 9.0;
    for (int i = 0; i < BOXES; i++)
    {
        vec3 q = p - u_box_at[i].xyz;
        float c = u_box_at[i].w;
        float s = u_box_size[i].w;
        q.xy = vec2(q.x * c + q.y * s, q.y * c - q.x * s);
        vec3 b = abs(q) - u_box_size[i].xyz;
        d = min(d, length(max(b, 0.0)) + min(max(b.x, max(b.y, b.z)), 0.0));
    }
    for (int i = 0; i < BALLS; i++) d = min(d, length(p - u_ball[i].xyz) - u_ball[i].w);
    return d;
}
float corner(vec3 p, vec3 n)
{
    // the widest look first: when it finds nothing, the nearer ones can't either
    float o = clamp(0.42 - room_near(p + n * 0.42), 0.0, 0.42) * 0.75;
    if (o <= 0.0) return 1.0;
    o += clamp(0.05 - room_near(p + n * 0.05), 0.0, 0.05) * 7.0;
    o += clamp(0.16 - room_near(p + n * 0.16), 0.0, 0.16) * 2.4;
    return clamp(1.0 - o, 0.08, 1.0);
}

float gloss(float nh, float rough)
{
    float a = rough * rough;
    float k = nh * nh * (a - 1.0) + 1.0;
    return a / (3.1416 * k * k);
}

// All the lights on one point. rough 0..1, shine: how much it mirrors straight on, metal colours what it mirrors
vec3 lit(vec3 p, vec3 n, vec3 v, vec3 albedo, float rough, float shine, float dark, float glint)
{
    vec3 r = reflect(-v, n);
    vec3 even = u_ambient * (0.7 + 0.3 * n.z) * dark;
    vec3 spark = vec3(0.0);
    float nv = max(dot(n, v), 0.0);
    float edge = shine + (1.0 - shine) * pow(1.0 - nv, 5.0) * (1.0 - rough * 0.7);
    float a = rough * rough;
    for (int i = 0; i < SCREENS; i++)
    {
        vec3 c = u_screen_at[i].xyz - p;
        vec3 w = u_screen_way[i].xyz;
        float front = -dot(c, w);
        if (front < 0.0 || walled(p.x, u_screen_col[i].w)) continue;
        float d2 = dot(c, c);
        vec3 l = c / sqrt(d2 + 0.0001);
        float big = u_screen_at[i].w * u_screen_way[i].w * 4.0;
        float e = clamp(dot(n, l) * 0.85 + 0.15, 0.0, 1.0) * clamp(-dot(l, w), 0.0, 1.0) * big / (d2 + big * 0.5);
        even += u_screen_col[i].rgb * e;
        // the shine: where the mirrored look meets the glass
        vec3 side = normalize(vec3(-w.y, w.x, 0.0001));
        vec3 up = cross(w, side);
        float t = -dot(r, w);
        vec3 hit = c;
        if (t > 0.02)
        {
            vec3 o = r * (front / t) - c;
            hit = c + side * clamp(dot(o, side), -u_screen_at[i].w, u_screen_at[i].w) + up * clamp(dot(o, up), -u_screen_way[i].w, u_screen_way[i].w);
        }
        float hd = length(hit);
        vec3 h = normalize(hit / hd + v);
        float wide = clamp(a + 0.18 / hd, 0.0, 1.0);
        spark += u_screen_col[i].rgb * gloss(max(dot(n, h), 0.0), max(a, 0.003)) * (a * a) / (wide * wide) / (1.0 + 2.5 * hd * hd) * max(dot(n, hit) / hd, 0.0) * clamp(-dot(hit, w) / hd * 2.0, 0.0, 1.0) * clamp(t * 6.0, 0.0, 1.0) * 1.1;
    }
    for (int i = 0; i < LINES; i++)
    {
        if (walled(p.x, u_line_b[i].w)) continue;
        vec3 l0 = u_line_a[i].xyz - p;
        vec3 l1 = u_line_b[i].xyz - p;
        float d0 = length(l0) + 0.0001;
        float d1 = length(l1);
        float e = 2.0 * clamp((dot(n, l0) / d0 + dot(n, l1) / d1) * 0.5 * 0.9 + 0.1, 0.0, 1.0) / (d0 * d1 + dot(l0, l1) + 2.0 * 0.05);
        even += u_line_col[i].rgb * e * u_line_col[i].w;
        vec3 ld = l1 - l0;
        float rl = dot(r, ld);
        float k = clamp((dot(r, l0) * rl - dot(l0, ld)) / (dot(ld, ld) - rl * rl + 0.0001), 0.0, 1.0);
        vec3 c = l0 + ld * k;
        vec3 off = dot(c, r) * r - c;
        c += off * clamp(u_line_a[i].w / (length(off) + 0.0001), 0.0, 1.0);
        float cd = length(c);
        vec3 h = normalize(c / cd + v);
        float wide = clamp(a + 0.03 / cd, 0.0, 1.0);
        spark += u_line_col[i].rgb * gloss(max(dot(n, h), 0.0), max(a, 0.002)) * a / wide * max(dot(n, c) / cd, 0.0) * 0.12 / (0.12 + cd * 0.35);
    }
    return albedo * even * mix(1.0, dark, 0.75) + spark * edge * mix(1.0, dark, 0.8) * glint;
}
'''

SOLID = HEAD + '''
uniform sampler2D u_paper;          // pictures: the cabinets' sides, panels, posters
uniform vec4 u_paper_at;            // this model's place in it
// 0 plain, 1 with a picture, 2 brick, 3 a light, 4 a lit sign with a picture, 5 cloth, 6 panelling, 7 skin, 8 ceiling
void main()
{
    if (v_world.z < -0.001) discard;
    vec3 n = normalize(v_normal);
    vec3 v = normalize(u_eye - v_world);
    if (dot(n, v) < 0.0) n = -n;
    float kind = floor(v_stuff.x + 0.5);
    float rough = v_stuff.y;
    float shine = v_stuff.z;
    vec3 col = v_colour.rgb * v_colour.rgb;
    vec3 own = vec3(0.0);
    float far = length(u_eye - v_world);
    if (kind == 1.0 || kind == 4.0)
    {
        vec3 t = texture2D(u_paper, u_paper_at.xy + v_uv * u_paper_at.zw).rgb;
        t *= t;
        col *= t;
        if (kind == 4.0) { own = col * v_stuff.w; col *= 0.15; }
    }
    else if (kind == 2.0)
    {
        vec2 q = v_uv * vec2(4.0, 12.0);
        float row = floor(q.y);
        q.x += 0.5 * mod(row, 2.0);
        vec2 f = fract(q);
        vec2 id = floor(q);
        vec2 b = min(f, 1.0 - f) * vec2(0.25, 0.0833);
        float m = smoothstep(0.003, 0.009, min(b.x, b.y) + (soft(v_uv * 90.0) - 0.5) * 0.004);
        float tone = dice(id);
        float grain = cloud(v_uv * 38.0);
        col *= mix(0.42, 0.72 + 0.5 * tone, m) * (0.72 + 0.5 * grain);
        col *= 0.75 + 0.35 * cloud(v_uv * 1.3 + 4.0);
        vec3 along = normalize(vec3(-n.y, n.x, 0.0));
        float e = 0.012;
        vec2 slope = vec2(0.0);
        slope.x = (smoothstep(0.0, 0.05, f.x) - smoothstep(0.95, 1.0, f.x) - 1.0 + step(0.05, f.x) * step(f.x, 0.95));
        slope.y = (step(f.y, 0.13) - step(0.87, f.y)) * 0.8;
        slope.x = (step(f.x, 0.04) - step(0.96, f.x)) * 0.8;
        slope += (vec2(cloud((v_uv + vec2(e, 0.0)) * 38.0), cloud((v_uv + vec2(0.0, e)) * 38.0)) - grain) * 1.5;
        float near = (1.0 - smoothstep(2.0, 7.0, far)) * smoothstep(0.12, 0.6, dot(n, v)) * 0.6;
        n = normalize(n - along * slope.x * 0.55 * near - vec3(0.0, 0.0, slope.y * 0.55 * near));
        rough = mix(0.9, 0.62 + 0.25 * grain, m);
        shine = 0.025;
    }
    else if (kind == 3.0) { own = col * v_stuff.w; col = vec3(0.0); }
    else if (kind == 5.0)
    {
        vec2 q = v_uv;
        float knit = sin(q.x * 240.0) * sin(q.y * 240.0);
        col *= 0.92 + 0.08 * knit * (1.0 - smoothstep(0.8, 2.5, far));
        col += col * pow(1.0 - max(dot(n, v), 0.0), 3.0) * 0.8;
    }
    else if (kind == 6.0)
    {
        float board = fract(v_uv.x * 5.0);
        float line = smoothstep(0.0, 0.02, board) * smoothstep(1.0, 0.98, board);
        float grain = cloud(vec2(v_uv.x * 60.0 + floor(v_uv.x * 5.0) * 9.0, v_uv.y * 3.0));
        col *= (0.35 + 0.65 * line) * (0.6 + 0.7 * grain);
        rough = 0.35 + 0.3 * grain;
    }
    else if (kind == 8.0) { col *= 0.6 + 0.8 * cloud(v_uv * 3.0); }
    float dark = 1.0;
    if (kind != 3.0) dark = corner(v_world + n * 0.004, n);
    vec3 c = own;
    if (kind != 3.0) c += lit(v_world, n, v, col, rough, shine, dark, 1.0);
    if (kind == 7.0) c += col * vec3(1.0, 0.3, 0.2) * 0.02;
    gl_FragColor = vec4(c, far);
}
'''

FLOOR = HEAD + '''
uniform sampler2D u_picture;        // the room upside down
uniform sampler2D u_blurred;        // the same, soft
uniform float u_mirrors;            // 0: there is no such picture
uniform vec4 u_view;                // its size, which way up, how wet
void main()
{
    vec3 p = v_world;
    float far = length(u_eye - p);
    vec3 v = (u_eye - p) / far;
    // big dark tiles with thin joints, a few of them lighter
    vec2 q = p.xy / 0.6;
    vec2 id = floor(q);
    vec2 f = fract(q);
    vec2 b = min(f, 1.0 - f);
    float fine = 1.0 - smoothstep(4.0, 14.0, far);
    float joint = 1.0 - smoothstep(0.004, 0.014, min(b.x, b.y));
    float tone = dice(id + 3.0);
    float chess = mod(id.x + id.y, 2.0);
    float dirt = cloud(p.xy * 1.7);
    float grain = cloud(p.xy * 26.0);
    vec3 col = mix(vec3(0.030, 0.030, 0.036), vec3(0.075, 0.070, 0.080), chess) * (0.75 + 0.5 * tone);
    col *= 0.8 + 0.4 * grain;
    col = mix(col, vec3(0.012), joint * 0.8);
    // where water stands
    float pool = cloud(p.xy * 0.62 + 11.3) + 0.10 * (cloud(p.xy * 3.0) - 0.5) - joint * 0.02;
    float wet = smoothstep(0.62 - u_view.w * 0.3, 0.68 - u_view.w * 0.3, pool);
    float damp = smoothstep(0.35 - u_view.w * 0.3, 0.62 - u_view.w * 0.3, pool);
    float rough = mix(mix(0.42, 0.24, damp) + 0.16 * (grain - 0.4) + 0.10 * (dirt - 0.5), 0.02, wet);
    rough = clamp(rough + joint * 0.25 * (1.0 - wet), 0.015, 0.9);
    vec2 bump = vec2(soft(p.xy * 31.0) - 0.5, soft(p.yx * 29.0 + 9.0) - 0.5) * (1.0 - wet) * 0.05 * fine;
    bump += (vec2(tone, dice(id + 9.0)) - 0.5) * 0.012 * (1.0 - wet);
    bump += vec2(sin(p.x * 21.0 + u_time * 1.1 + 3.0 * soft(p.yx * 4.0)), sin(p.y * 19.0 - u_time * 0.9 + 3.0 * soft(p.xy * 4.0))) * 0.0016 * wet;
    vec3 n = normalize(vec3(bump, 1.0));
    float dark = corner(p + vec3(0.0, 0.0, 0.004), vec3(0.0, 0.0, 1.0));
    vec3 c = lit(p, n, v, col * mix(1.0, 0.45, wet), max(rough, 0.12), 0.0, dark, mix(1.0, smoothstep(0.10, 0.45, rough) * 0.5, u_mirrors));
    // the room in it, drawn out towards the eye where it is rough
    vec2 at = v_clip.xy / v_clip.z * 0.5;
    at = vec2(0.5 + at.x, 0.5 + at.y * u_view.z);
    at += vec2(bump.x, bump.y * 2.0) * mix(0.10, 0.9, wet);
    float reach = rough * 0.26 * clamp(1.4 / (0.4 + far * 0.35), 0.3, 1.6);
    vec3 m = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < 9; i++)
    {
        float k = float(i) / 4.0 - 1.0;
        float g = exp(-k * k * 2.0);
        m += min(texture2D(u_blurred, clamp(at + vec2(0.0, k * reach), vec2(0.002), vec2(0.998))).rgb, vec3(3.0)) * g;
        total += g;
    }
    m /= total;
    vec3 clear = min(texture2D(u_picture, clamp(at, vec2(0.002), vec2(0.998))).rgb, vec3(3.0));
    m = mix(clear, m, smoothstep(0.02, 0.10, rough));
    float nv = max(v.z, 0.0);
    float edge = mix(0.05, 0.035, wet) + (1.0 - 0.05) * pow(1.0 - nv, 5.0) * (1.0 - rough * 0.55);
    edge = max(edge, mix(0.10, 0.22, wet) * (1.0 - nv * 0.6));
    c += m * edge * mix(1.0, dark, 0.5);
    gl_FragColor = vec4(c, far);
}
'''

GLASS_V = VERTEX
GLASS = '''precision highp float;
// A picture tube that is on: big soft pixels, lines, the glass over them
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;
varying vec4 v_stuff;
varying vec3 v_clip;
uniform vec3 u_eye;
uniform vec4 u_size;        // the picture's size in pixels, how strong its lines are, how bright it is
uniform vec4 u_part;        // the part of the picture that shows: x, y, width, height
uniform vec4 u_tint_low;    // colour of its darkest point, how much of the tint
uniform vec4 u_tint_mid;
uniform vec4 u_tint_high;
vec3 tint(vec3 c)
{
    float g = sqrt(dot(c, vec3(0.3, 0.6, 0.1))) * 2.0;
    return mix(c, (g < 1.0) ? mix(u_tint_low.rgb, u_tint_mid.rgb, g) : mix(u_tint_mid.rgb, u_tint_high.rgb, g - 1.0), u_tint_low.w);
}
uniform vec2 u_fine;        // points of the picture for each point of the screen, one metre away
uniform vec4 u_glass;       // how flat (1: no tube at all), warming up, time, noise
bool walled(float px, float w) { return (w > 0.0 && px < w) || (w < 0.0 && px > -w); }
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void main()
{
    if (v_world.z < -0.001) discard;
    vec2 c = v_uv * 2.0 - 1.0;
    c += c * c.yx * c.yx * 0.035 * (1.0 - u_glass.x);
    vec2 a = abs(c);
    float on = mix((1.0 - smoothstep(0.975, 0.992, a.x)) * (1.0 - smoothstep(0.972, 0.990, a.y)), 1.0, u_glass.x);
    vec2 uv = c * 0.5 + 0.5;
    // warming up: first a line, then the whole picture
    float open = clamp(u_glass.y * 1.6 - 0.2, 0.004, 1.0);
    uv.y = (uv.y - 0.5) / open + 0.5;
    if (uv.y < 0.0 || uv.y > 1.0) on = 0.0;
    uv = u_part.xy + clamp(uv, 0.0, 1.0) * u_part.zw;
    vec2 p = uv * u_size.xy;
    if (u_glass.x > 1.5)
    {
        // a dance floor: every pixel of the picture is a lit tile
        vec2 q = (u_part.xy + v_uv * u_part.zw) * u_size.xy;
        vec3 t = texture2D(gm_BaseTexture, (floor(q) + 0.5) / u_size.xy).rgb;
        t *= t;
        t = tint(t);
        vec2 e = abs(fract(q) - 0.5);
        float edge = max(e.x, e.y);
        float tile = 1.0 - smoothstep(0.43, 0.47, edge);
        float middle = 1.0 - 0.45 * dot(e, e) * 4.0;
        vec3 look_at = normalize(u_eye - v_world);
        float slick = pow(1.0 - max(look_at.z, 0.0), 4.0) * 0.10;
        gl_FragColor = vec4((t * middle * u_size.w + 0.012) * mix(0.02, 1.0, tile) + slick * vec3(0.5, 0.3, 0.6), length(u_eye - v_world));
        return;
    }
    float away = length(u_eye - v_world);
    vec3 v = normalize(u_eye - v_world);
    vec2 w = max(u_fine * away * vec2(1.0 / max(abs(dot(v_normal, v)), 0.15), 1.0), vec2(0.0001));
    vec2 cell = floor(p) + 0.5;
    vec2 f = p - cell;
    f = clamp(f / max(w, vec2(0.22)), -0.5, 0.5);
    f = mix(f, p - cell, clamp(w - 0.6, 0.0, 1.0));
    vec3 col = texture2D(gm_BaseTexture, (cell + f) / u_size.xy).rgb;
    col *= col;
    col = tint(col);
    float line = 0.5 + 0.5 * cos((p.y - 0.5) * 6.2831853);
    float seen = u_size.z * (1.0 - smoothstep(0.25, 0.6, w.y));
    col *= 1.0 - seen * 0.55 * (1.0 - line);
    float strip = mod(p.x * 3.0, 3.0);
    vec3 dots = vec3(1.0 - step(1.0, strip), step(1.0, strip) * (1.0 - step(2.0, strip)), step(2.0, strip));
    float dense = u_size.z * (1.0 - smoothstep(0.06, 0.17, w.x));
    col *= mix(vec3(1.0), 0.70 + dots * 0.9, dense * 0.55);
    col *= 1.0 - 0.28 * dot(c, c) * (1.0 - u_glass.x);
    col += dice(p + u_glass.z * 61.0) * u_glass.w;
    vec3 n = normalize(v_normal + vec3(1.0, 0.0, 0.0) * c.x * 0.22 * (1.0 - u_glass.x));
    float look = max(dot(n, v), 0.0);
    col = col * u_size.w * on * mix(0.55, 1.0, look) * (0.4 + 0.6 * u_glass.y);
    // the glass itself: a little light on it
    float rim = pow(1.0 - look, 4.0) * (1.0 - u_glass.x);
    col += vec3(0.006, 0.007, 0.010) + rim * vec3(0.05, 0.03, 0.07);
    gl_FragColor = vec4(col, length(u_eye - v_world));
}
'''

FLAT_V = '''attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec2 v_at;
varying vec4 v_colour;
void main() { v_at = in_TextureCoord; v_colour = in_Colour; gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0); }
'''

HAZE = '''precision highp float;
// Smoke in the room: what the lights leave in it between the eye and what it sees
varying vec2 v_at;
#define SCREENS 10
#define LINES 10
#define STEPS 14
uniform vec3 u_eye;
uniform vec3 u_left;                // the picture's corners, seen from the eye
uniform vec3 u_right;
uniform vec3 u_down;
uniform float u_time;
uniform float u_thick;
uniform vec4 u_screen_at[SCREENS];
uniform vec4 u_screen_way[SCREENS];
uniform vec4 u_screen_col[SCREENS];
uniform vec4 u_line_a[LINES];
uniform vec4 u_line_b[LINES];
uniform vec4 u_line_col[LINES];
bool walled(float px, float w) { return (w > 0.0 && px < w) || (w < 0.0 && px > -w); }
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = p - i;
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}
void main()
{
    float far = min(texture2D(gm_BaseTexture, v_at).a, 14.0);
    vec3 way = normalize(u_left + u_right * v_at.x + u_down * v_at.y);
    float start = fract(52.9829 * fract(dot(gl_FragCoord.xy, vec2(0.06711, 0.00584))));
    float step_long = far / float(STEPS);
    vec3 sum = vec3(0.0);
    for (int s = 0; s < STEPS; s++)
    {
        vec3 p = u_eye + way * step_long * (float(s) + start);
        float thick = soft(p.xy * 1.1 + vec2(p.z * 0.9 - u_time * 0.10, u_time * 0.05)) * 0.65 + soft(p.yx * 2.7 + vec2(u_time * 0.08, p.z * 2.1 - u_time * 0.12)) * 0.35;
        thick = (0.25 + 1.5 * thick * thick) * (0.55 + 0.35 * p.z);
        vec3 l = vec3(0.0);
        for (int i = 0; i < SCREENS; i++)
        {
            if (walled(p.x, u_screen_col[i].w)) continue;
            vec3 c = p - u_screen_at[i].xyz;
            float d2 = dot(c, c);
            float front = dot(c, u_screen_way[i].xyz) / sqrt(d2 + 0.0001);
            l += u_screen_col[i].rgb * pow(max(front, 0.0), 3.0) * 0.16 / (d2 + 0.10);
        }
        for (int i = 0; i < LINES; i++)
        {
            if (walled(p.x, u_line_b[i].w)) continue;
            vec3 a = u_line_a[i].xyz - p;
            vec3 b = u_line_b[i].xyz - p;
            float da = length(a);
            float db = length(b);
            l += u_line_col[i].rgb * u_line_col[i].w * 0.5 / (da * db + dot(a, b) + 0.12);
        }
        sum += l * thick * step_long;
    }
    gl_FragColor = vec4(sum * u_thick, 1.0);
}
'''

SOFTEN = '''precision highp float;
// Smaller and softer: 13 looks around each point. What isn't bright can be left out
varying vec2 v_at;
uniform vec4 u_way;     // one step across and down, how bright it must be, how strong
void main()
{
    vec3 c = texture2D(gm_BaseTexture, v_at).rgb * 0.16;
    for (int i = 0; i < 12; i++)
    {
        float a = float(i) * 2.39996;
        float r = sqrt((float(i) + 0.8) / 12.0) * 2.2;
        c += texture2D(gm_BaseTexture, v_at + vec2(cos(a), sin(a)) * r * u_way.xy).rgb * 0.07;
    }
    float m = max(c.r, max(c.g, c.b));
    c *= clamp((m - u_way.z) / (m + 0.0001), 0.0, 1.0);
    gl_FragColor = vec4(min(c, vec3(40.0)) * u_way.w, 1.0);
}
'''

SMOOTH = '''precision highp float;
// Smooth edges, before anything is blurred. Bright points count less, or an edge of light would stay a staircase
varying vec2 v_at;
uniform vec3 u_pixel;       // one point of the picture that comes in; 1: it is twice as large as the one that goes out
float level(vec3 c) { c /= 1.0 + max(c.r, max(c.g, c.b)); return dot(c, vec3(0.35, 0.5, 0.15)); }
vec4 tamed(vec2 at) { vec4 t = texture2D(gm_BaseTexture, at); t.rgb /= 1.0 + max(t.r, max(t.g, t.b)); return t; }
vec3 wild(vec3 c) { return c / max(1.0 - max(c.r, max(c.g, c.b)), 0.004); }
void main()
{
    vec4 mid = texture2D(gm_BaseTexture, v_at);
    vec3 c;
    if (u_pixel.z > 0.5)
    {
        vec3 sum = vec3(0.0);
        float total = 0.0;
        for (int i = 0; i < 16; i++)
        {
            vec2 o = vec2(mod(float(i), 4.0), floor(float(i) / 4.0)) - 1.5;
            vec2 k = 2.1 - abs(o);
            sum += tamed(v_at + o * u_pixel.xy).rgb * k.x * k.y;
            total += k.x * k.y;
        }
        c = sum / total;
    }
    else
    {
        // along an edge, not across
        float a = level(texture2D(gm_BaseTexture, v_at + vec2(-1.0, -1.0) * u_pixel.xy).rgb);
        float b = level(texture2D(gm_BaseTexture, v_at + vec2(1.0, -1.0) * u_pixel.xy).rgb);
        float d = level(texture2D(gm_BaseTexture, v_at + vec2(-1.0, 1.0) * u_pixel.xy).rgb);
        float e = level(texture2D(gm_BaseTexture, v_at + vec2(1.0, 1.0) * u_pixel.xy).rgb);
        float m = level(mid.rgb);
        vec2 way = vec2(-((a + b) - (d + e)), (a + d) - (b + e));
        float small = max((a + b + d + e) * 0.03, 0.008);
        way = clamp(way / (min(abs(way.x), abs(way.y)) + small), -8.0, 8.0) * u_pixel.xy;
        vec3 one = 0.5 * (tamed(v_at - way / 6.0).rgb + tamed(v_at + way / 6.0).rgb);
        vec3 two = one * 0.5 + 0.25 * (tamed(v_at - way * 0.5).rgb + tamed(v_at + way * 0.5).rgb);
        float t = dot(two, vec3(0.35, 0.5, 0.15));
        float low = min(m, min(min(a, b), min(d, e)));
        float high = max(m, max(max(a, b), max(d, e)));
        c = (t < low || t > high) ? one : two;
    }
    gl_FragColor = vec4(wild(c), mid.a);
}
'''

POST = '''precision highp float;
// The last touch: smoke and glow over the room, blur of what is near or far, then a camera's film
varying vec2 v_at;
uniform sampler2D u_haze;
uniform sampler2D u_glow_a;
uniform sampler2D u_glow_b;
uniform sampler2D u_glow_c;
uniform vec4 u_pixel;       // one point, time
uniform vec4 u_lens;        // sharp at, how much blur, light, glow
uniform vec4 u_grade;       // darker corners, grain, black, colour
bool walled(float px, float w) { return (w > 0.0 && px < w) || (w < 0.0 && px > -w); }
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float blur_of(float far) { return clamp(abs(1.0 / max(far, 0.05) - 1.0 / u_lens.x) * u_lens.y, 0.0, 14.0); }
vec3 film(vec3 x) { return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0); }
void main()
{
    vec4 mid = texture2D(gm_BaseTexture, v_at);
    vec3 c = mid.rgb;
    if (u_lens.y > 0.0)
    {
        float own = blur_of(mid.a);
        float turn = dice(gl_FragCoord.xy) * 6.283;
        c = min(c, vec3(8.0));
        float total = 1.0 / (1.0 + max(c.r, max(c.g, c.b)) * 0.5);
        vec3 sum = c * total;
        // only as wide as the blur around here: spread wider, few of the looks would count and small lights would break into dots
        float most = own;
        for (int i = 0; i < 6; i++)
        {
            float a = float(i) * 1.0472 + turn;
            most = max(most, blur_of(texture2D(gm_BaseTexture, v_at + vec2(cos(a), sin(a)) * 9.0 * u_pixel.xy).a));
        }
        most = min(most + 1.0, 14.0);
        for (int i = 0; i < 22; i++)
        {
            float a = float(i) * 2.39996 + turn;
            float r = sqrt((float(i) + 0.5) / 22.0) * most;
            vec4 t = texture2D(gm_BaseTexture, v_at + vec2(cos(a), sin(a)) * r * u_pixel.xy);
            float b = blur_of(t.a);
            if (t.a > mid.a) b = min(b, own * 1.5);
            float k = smoothstep(r - 1.5, r + 1.5, b + 0.4);
            t.rgb = min(t.rgb, vec3(8.0));
            k /= 1.0 + max(t.r, max(t.g, t.b)) * 0.5;
            sum += t.rgb * k;
            total += k;
        }
        c = sum / total;
    }
    c += texture2D(u_haze, v_at).rgb;
    vec3 g = texture2D(u_glow_a, v_at).rgb * 0.45 + texture2D(u_glow_b, v_at).rgb * 0.35 + texture2D(u_glow_c, v_at).rgb * 0.30;
    c += g * u_lens.w;
    c *= u_lens.z;
    vec2 q = v_at - 0.5;
    c *= 1.0 - dot(q, q) * u_grade.x;
    c = film(c);
    float grey = dot(c, vec3(0.3, 0.55, 0.15));
    c = mix(vec3(grey), c, u_grade.w);
    c = pow(c, vec3(0.4545));
    c = max(c - u_grade.z, 0.0) / (1.0 - u_grade.z);
    c += (dice(gl_FragCoord.xy + fract(u_pixel.z) * 517.0) - 0.5) * u_grade.y;
    gl_FragColor = vec4(c, 1.0);
}
'''

SHADERS = {"shd_lr_solid": (VERTEX, SOLID), "shd_lr_floor": (VERTEX, FLOOR), "shd_lr_glass": (VERTEX, GLASS),
           "shd_lr_haze": (FLAT_V, HAZE), "shd_lr_soften": (FLAT_V, SOFTEN), "shd_lr_smooth": (FLAT_V, SMOOTH), "shd_lr_post": (FLAT_V, POST)}
for name, (v, f) in SHADERS.items():
    d = os.path.join(G, "shaders", name); os.makedirs(d, exist_ok=True)
    for ext, t in (("vsh", v), ("fsh", f)): open(os.path.join(d, name + "." + ext), "w", newline="\n").write(t)
    open(os.path.join(d, name + ".yy"), "w", newline="\n").write('''{
  "$GMShader":"",
  "%%Name":"%s",
  "name":"%s",
  "parent":{"name":"Shaders","path":"folders/Demo/Shaders.yy",},
  "resourceType":"GMShader",
  "resourceVersion":"2.0",
  "type":1,
}''' % (name, name))
print("ok", len(SHADERS), "shaders")
