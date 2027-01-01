precision highp float;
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
