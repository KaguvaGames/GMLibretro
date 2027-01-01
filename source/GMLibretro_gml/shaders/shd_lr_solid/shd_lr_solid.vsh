// Every model of the arcade. in_TextureCoord1: what it is made of (kind, roughness, shine, light of its own)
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
