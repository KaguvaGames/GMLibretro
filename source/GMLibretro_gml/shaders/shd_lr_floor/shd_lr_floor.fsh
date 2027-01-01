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
