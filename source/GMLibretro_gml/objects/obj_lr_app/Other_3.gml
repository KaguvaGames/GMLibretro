// Game End: libretro_destroy_all() also runs by itself (the extension's final function); calling it is harmless.
if (global.lr_ok) libretro_destroy_all();
