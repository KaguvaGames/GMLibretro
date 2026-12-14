{
  "$GMExtension": "",
  "%Name": "GMLibretro",
  "androidactivityinject": null,
  "androidclassname": "GMLibretro",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMLibretro",
  "copyToTargets": -1,
  "description": "libretro frontend: run emulator cores inside a game",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMLibretro.ext",
      "final": "libretro_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__libretro_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__libretro_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_set_event_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_event_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_set_event_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_clear_event_callback",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_clear_event_callback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_clear_event_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_set_log_level",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_log_level",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_set_log_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_set_save_area",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_save_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_set_save_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_set_directory",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} directory\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_directory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_set_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_get_directory",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} directory\n@returns {String}",
          "externalName": "__EXT_NATIVE__libretro_get_directory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_get_directory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_set_user",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} language\n@param {String} username\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_user",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_set_user",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_core_probe",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} path\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_core_probe",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_core_probe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_core_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_core_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_core_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_core_unload",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_core_unload",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_core_unload",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_core_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_core_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_core_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_core_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_core_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_core_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_content_load",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} core\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_content_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_content_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_content_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_content_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_content_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_content_load_none",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_content_load_none",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_content_load_none",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_content_unload",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_content_unload",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_content_unload",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_content_is_loaded",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_content_is_loaded",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_content_is_loaded",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_run",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} frames\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_run",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_run",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_set_speed",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} speed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_set_speed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_set_speed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_get_speed",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_get_speed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_get_speed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_video_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_video_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_video_get_frame",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_get_frame",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_video_get_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_video_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_video_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_video_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_video_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_video_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_video_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_video_hash",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_video_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_video_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_audio_set_mode",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} mode\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_set_mode",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_audio_set_mode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_audio_set_volume",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} volume\n@param {Real} pan\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_set_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_audio_set_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_audio_set_latency",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_set_latency",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_audio_set_latency",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_audio_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_audio_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_audio_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_audio_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_audio_suspend",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} suspended\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_suspend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_audio_suspend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_audio_set_master_volume",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} volume\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_audio_set_master_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_audio_set_master_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_device",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} device\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_device",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_device",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_input_get_devices",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_get_devices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_input_get_devices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_input_get_descriptions",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_get_descriptions",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_input_get_descriptions",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_joypad",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} buttons\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_joypad",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_joypad",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_button",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} button\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_button",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_button",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_analog",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} stick\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_analog",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_analog",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_mouse",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} dx\n@param {Real} dy\n@param {Real} buttons\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_mouse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_mouse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_pointer",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} index\n@param {Real} x\n@param {Real} y\n@param {Real} pressed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_pointer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_pointer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_lightgun",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} x\n@param {Real} y\n@param {Real} buttons\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_lightgun",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_lightgun",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_set_key",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} key\n@param {Real} pressed\n@param {Real} character\n@param {Real} modifiers\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_set_key",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_set_key",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_input_get_rumble",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} port\n@param {Real} motor\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_input_get_rumble",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_input_get_rumble",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_option_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_option_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_option_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_option_get",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} index\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_option_get",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_option_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_option_get_value",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} core\n@param {String} key\n@returns {String}",
          "externalName": "__EXT_NATIVE__libretro_option_get_value",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_option_get_value",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_option_set_value",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} core\n@param {String} key\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_option_set_value",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_option_set_value",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_option_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_option_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_option_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_state_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_state_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_state_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_state_save",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_state_save",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_state_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_state_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_state_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_state_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_memory_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} memory\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_memory_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_memory_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_memory_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_memory_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_memory_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__libretro_memory_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_memory_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__libretro_memory_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_memory_peek",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} memory\n@param {Real} address\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_memory_peek",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_memory_peek",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_memory_poke",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} memory\n@param {Real} address\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_memory_poke",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_memory_poke",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_cheat_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            1
          ],
          "documentation": "@param {Real} core\n@param {Real} index\n@param {Real} enabled\n@param {String} code\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_cheat_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_cheat_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_cheat_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_cheat_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_cheat_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_disc_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_disc_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_disc_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_disc_get_index",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} core\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_disc_get_index",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_disc_get_index",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_disc_set_index",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_disc_set_index",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_disc_set_index",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_disc_get_label",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} core\n@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__libretro_disc_get_label",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_disc_get_label",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "libretro_disc_add",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} core\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__libretro_disc_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "libretro_disc_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMLibretro_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMLibretro_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMLibretro_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMLibretro_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMLibretro_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMLibretro_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMLibretro.dll",
          "name": "GMLibretro.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMLibretro.dylib",
          "name": "libGMLibretro.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMLibretro.so",
          "name": "libGMLibretro.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMLibretro.xcframework",
      "embed": 0,
      "name": "GMLibretro.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMLibretro",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMLibretro",
    "path": "folders/GMLibretro.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}