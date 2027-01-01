leave();
for (var _i = 0; _i < array_length(A.machines); _i++) A.machines[_i].clean();
if (test_core > 0) libretro_core_unload(test_core);
A.stage.clean();
if (surface_exists(A.stage.paper)) surface_free(A.stage.paper);
