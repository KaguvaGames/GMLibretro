precision highp float;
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
