leave();
for (var _i = 0; _i < array_length(machines); _i++)
{
    var _m = machines[_i];
    if (_m.core > 0 && libretro_is_valid(_m.core)) libretro_core_unload(_m.core);
    if (surface_exists(_m.picture)) surface_free(_m.picture);
    if (surface_exists(_m.sign_surface)) surface_free(_m.sign_surface);
    vertex_delete_buffer(_m.body);
}
camera_destroy(camera3d);
vertex_delete_buffer(room_model);
vertex_delete_buffer(screen_model);
vertex_delete_buffer(sign_model);
