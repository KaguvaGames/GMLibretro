precision highp float;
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
