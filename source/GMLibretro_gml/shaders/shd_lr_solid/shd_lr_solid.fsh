precision highp float;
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
    else if (kind == 9.0) { own = col * v_stuff.w; }
    else if (kind == 8.0) { col *= 0.6 + 0.8 * cloud(v_uv * 3.0); }
    float dark = 1.0;
    if (kind != 3.0) dark = corner(v_world + n * 0.004, n);
    vec3 c = own;
    if (kind != 3.0) c += lit(v_world, n, v, col, rough, shine, dark, 1.0);
    if (kind == 7.0) c += col * vec3(1.0, 0.3, 0.2) * 0.02;
    gl_FragColor = vec4(c, far);
}
