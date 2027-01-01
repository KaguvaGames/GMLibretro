precision highp float;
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
