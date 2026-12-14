// the machines' pictures (a copy only when a machine has drawn a new one) and signs
for (var _i = 0; _i < array_length(machines); _i++)
{
    var _m = machines[_i];
    if (_m.core > 0) _m.picture = libretro_video_update_surface(_m.core, _m.picture);
    _m.sign_surface = lr_draw_sign(_m.sign_surface, _m.game);
}

var _old_view = matrix_get(matrix_view), _old_proj = matrix_get(matrix_projection);
draw_clear(c_black);
// A camera and not matrix_set: with matrix_set the picture is upside down on either Direct3D or OpenGL (macOS,
// Android...). The negative angle goes with "up" = -z: without it the room hangs from the ceiling
camera_set_view_mat(camera3d, matrix_build_lookat(cam[0], cam[1], cam[2], cam[3], cam[4], cam[5], 0, 0, -1));
camera_set_proj_mat(camera3d, matrix_build_projection_perspective_fov(-58, display_get_gui_width() / display_get_gui_height(), 0.05, 50));
camera_apply(camera3d);
gpu_set_ztestenable(true);
gpu_set_zwriteenable(true);
gpu_set_cullmode(cull_noculling);
gpu_set_fog(true, make_colour_rgb(10, 8, 18), 3.5, 12);
vertex_submit(room_model, pr_trianglelist, -1);
for (var _i = 0; _i < array_length(machines); _i++)
{
    var _m = machines[_i];
    matrix_set(matrix_world, matrix_build(_m.x, _m.y, 0, 0, 0, 0, 1, 1, 1));
    vertex_submit(_m.body, pr_trianglelist, -1);
}
gpu_set_fog(false, c_black, 0, 1);
gpu_set_texfilter(true);
for (var _i = 0; _i < array_length(machines); _i++)
{
    var _m = machines[_i];
    matrix_set(matrix_world, matrix_build(_m.x, _m.y, 0, 0, 0, 0, 1, 1, 1));
    vertex_submit(sign_model, pr_trianglelist, surface_get_texture(_m.sign_surface));
    if (!surface_exists(_m.picture)) continue;
    shader_set(shd_lr_crt);
    shader_set_uniform_f(shader_get_uniform(shd_lr_crt, "u_size"), surface_get_width(_m.picture), surface_get_height(_m.picture));
    shader_set_uniform_f(shader_get_uniform(shd_lr_crt, "u_lines"), clamp(1.6 - point_distance(cam[0], cam[1], _m.x, _m.y), 0, 1));
    vertex_submit(screen_model, pr_trianglelist, surface_get_texture(_m.picture));
    shader_reset();
}
gpu_set_texfilter(false);
matrix_set(matrix_world, matrix_build_identity());
gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
matrix_set(matrix_view, _old_view);
matrix_set(matrix_projection, _old_proj);
