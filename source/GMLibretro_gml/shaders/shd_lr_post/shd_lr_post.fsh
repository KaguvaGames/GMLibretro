precision highp float;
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
