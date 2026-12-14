// A picture tube: the glass bulges, its edges are darker, and from nearby you see the lines
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2 u_size;    // the picture's size in pixels
uniform float u_lines;  // how strong the lines are: 0 from far (they would flicker), 1 from nearby

void main()
{
    vec2 c = v_vTexcoord * 2.0 - 1.0;
    c += c * c.yx * c.yx * 0.045;
    vec2 edge = 1.0 - smoothstep(0.985, 1.0, abs(c));
    vec2 uv = c * 0.5 + 0.5;

    // sharp pixels with soft borders
    vec2 p = uv * u_size;
    vec2 cell = floor(p) + 0.5;
    vec2 f = p - cell;
    f = clamp(f * 3.0, -0.5, 0.5);
    vec3 col = texture2D(gm_BaseTexture, (cell + f) / u_size).rgb;

    float line = 0.5 + 0.5 * cos((p.y - 0.5) * 6.2831853);
    col *= 1.0 - u_lines * 0.28 * (1.0 - line);
    col *= 1.08 - 0.22 * dot(c, c) * 0.6;
    col = col * 0.94 + vec3(0.02, 0.02, 0.03);
    gl_FragColor = vec4(col * edge.x * edge.y, 1.0) * v_vColour;
}
