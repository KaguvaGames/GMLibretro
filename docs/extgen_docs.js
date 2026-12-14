/**
 * @function_partial libretro_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial libretro_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial libretro_is_valid
 * @param {Real} core
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial libretro_destroy_all
 * @function_end
 */

/**
 * @function_partial libretro_set_event_callback
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_clear_event_callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_set_log_level
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_set_save_area
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_set_directory
 * @param {Real} directory
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_get_directory
 * @param {Real} directory
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial libretro_set_user
 * @param {String} language
 * @param {String} username
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_core_probe
 * @param {String} path
 * @returns {Struct.LibretroCoreInfo}
 * @function_end
 */

/**
 * @function_partial libretro_core_load
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_core_unload
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_core_get_info
 * @param {Real} core
 * @returns {Struct.LibretroCoreInfo}
 * @function_end
 */

/**
 * @function_partial libretro_core_reset
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_content_load
 * @param {Real} core
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_content_load_buffer
 * @param {Real} core
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_content_load_none
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_content_unload
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_content_is_loaded
 * @param {Real} core
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial libretro_update
 * @param {Real} core
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_run
 * @param {Real} core
 * @param {Real} frames
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_set_speed
 * @param {Real} core
 * @param {Real} speed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_get_speed
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_video_get_info
 * @param {Real} core
 * @returns {Struct.LibretroVideoInfo}
 * @function_end
 */

/**
 * @function_partial libretro_video_get_frame
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_video_get_width
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_video_get_height
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_video_read
 * @param {Real} core
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} order
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_video_hash
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_set_mode
 * @param {Real} core
 * @param {Real} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_set_volume
 * @param {Real} core
 * @param {Real} volume
 * @param {Real} pan
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_set_latency
 * @param {Real} core
 * @param {Real} milliseconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_get_info
 * @param {Real} core
 * @returns {Struct.LibretroAudioInfo}
 * @function_end
 */

/**
 * @function_partial libretro_audio_read
 * @param {Real} core
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} max_samples
 * @param {Real} channels
 * @param {Real} sample_rate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_suspend
 * @param {Bool} suspended
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_audio_set_master_volume
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_device
 * @param {Real} core
 * @param {Real} port
 * @param {Real} device
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_get_devices
 * @param {Real} core
 * @param {Real} port
 * @returns {Array[Struct.LibretroInputDevice]}
 * @function_end
 */

/**
 * @function_partial libretro_input_get_descriptions
 * @param {Real} core
 * @returns {Array[Struct.LibretroInputDescription]}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_joypad
 * @param {Real} core
 * @param {Real} port
 * @param {Real} buttons
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_button
 * @param {Real} core
 * @param {Real} port
 * @param {Real} button
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_analog
 * @param {Real} core
 * @param {Real} port
 * @param {Real} stick
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_mouse
 * @param {Real} core
 * @param {Real} port
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} buttons
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_pointer
 * @param {Real} core
 * @param {Real} port
 * @param {Real} index
 * @param {Real} x
 * @param {Real} y
 * @param {Bool} pressed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_lightgun
 * @param {Real} core
 * @param {Real} port
 * @param {Real} x
 * @param {Real} y
 * @param {Real} buttons
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_set_key
 * @param {Real} core
 * @param {Real} key
 * @param {Bool} pressed
 * @param {Real} character
 * @param {Real} modifiers
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_clear
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_input_get_rumble
 * @param {Real} core
 * @param {Real} port
 * @param {Real} motor
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_option_count
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_option_get
 * @param {Real} core
 * @param {Real} index
 * @returns {Struct.LibretroOption}
 * @function_end
 */

/**
 * @function_partial libretro_option_get_value
 * @param {Real} core
 * @param {String} key
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial libretro_option_set_value
 * @param {Real} core
 * @param {String} key
 * @param {String} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_option_reset
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_state_size
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_state_save
 * @param {Real} core
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_state_load
 * @param {Real} core
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_memory_size
 * @param {Real} core
 * @param {Real} memory
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_memory_read
 * @param {Real} core
 * @param {Real} memory
 * @param {Real} address
 * @param {Real} size
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_memory_write
 * @param {Real} core
 * @param {Real} memory
 * @param {Real} address
 * @param {Real} size
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_memory_peek
 * @param {Real} core
 * @param {Real} memory
 * @param {Real} address
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_memory_poke
 * @param {Real} core
 * @param {Real} memory
 * @param {Real} address
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_cheat_set
 * @param {Real} core
 * @param {Real} index
 * @param {Bool} enabled
 * @param {String} code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_cheat_reset
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_disc_count
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_disc_get_index
 * @param {Real} core
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_disc_set_index
 * @param {Real} core
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial libretro_disc_get_label
 * @param {Real} core
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial libretro_disc_add
 * @param {Real} core
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial LibretroCoreInfo
 * @member {Real} error
 * @member {String} name
 * @member {String} version
 * @member {Array[String]} extensions
 * @member {Bool} needs_file
 * @member {Bool} reads_archives
 * @member {Bool} runs_without_content
 * @member {Real} performance_level
 * @member {String} path
 * @struct_end
 */

/**
 * @struct_partial LibretroVideoInfo
 * @member {Real} error
 * @member {Real} width
 * @member {Real} height
 * @member {Real} max_width
 * @member {Real} max_height
 * @member {Real} aspect
 * @member {Real} rotation
 * @member {Real} fps
 * @member {Real} pixel_format
 * @member {Real} frame
 * @member {Real} frames_run
 * @struct_end
 */

/**
 * @struct_partial LibretroAudioInfo
 * @member {Real} error
 * @member {Real} mode
 * @member {Real} sample_rate
 * @member {Real} device_rate
 * @member {Real} buffered
 * @member {Real} buffered_ms
 * @member {Real} produced
 * @member {Real} consumed
 * @member {Real} dropped
 * @member {Real} underruns
 * @member {Real} peak
 * @struct_end
 */

/**
 * @struct_partial LibretroOption
 * @member {Real} error
 * @member {String} key
 * @member {String} name
 * @member {String} description
 * @member {String} category
 * @member {String} value
 * @member {String} default_value
 * @member {Array[String]} values
 * @member {Array[String]} labels
 * @member {Bool} visible
 * @struct_end
 */

/**
 * @struct_partial LibretroInputDevice
 * @member {Real} device
 * @member {String} name
 * @struct_end
 */

/**
 * @struct_partial LibretroInputDescription
 * @member {Real} port
 * @member {Real} device
 * @member {Real} index
 * @member {Real} button
 * @member {String} text
 * @struct_end
 */

/**
 * @struct_partial LibretroEvent
 * @member {Real} type
 * @member {Real} core
 * @member {Real} level
 * @member {Real} value
 * @member {String} text
 * @struct_end
 */

/**
 * @enum_partial LibretroError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member FileNotFound
 * @member LoadFailed
 * @member NotACore
 * @member TooManyCores
 * @member NoContent
 * @member ContentRefused
 * @member NeedsContent
 * @member BufferTooSmall
 * @member NotSupported
 * @member NotFound
 * @member StateFailed
 * @member FileFailed
 * @member CoreException
 * @enum_end
 */

/**
 * @enum_partial LibretroEventType
 * @member Log
 * @member Message
 * @member Shutdown
 * @member VideoChanged
 * @member OptionsChanged
 * @member HardwareRefused
 * @enum_end
 */

/**
 * @enum_partial LibretroLogLevel
 * @member Debug
 * @member Info
 * @member Warning
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial LibretroDirectory
 * @member System
 * @member Save
 * @member Assets
 * @member Temp
 * @enum_end
 */

/**
 * @enum_partial LibretroPixelOrder
 * @member Rgba
 * @member Bgra
 * @enum_end
 */

/**
 * @enum_partial LibretroPixelFormat
 * @member Xrgb1555
 * @member Xrgb8888
 * @member Rgb565
 * @enum_end
 */

/**
 * @enum_partial LibretroAudioMode
 * @member Off
 * @member Speaker
 * @member Buffer
 * @enum_end
 */

/**
 * @enum_partial LibretroJoypad
 * @member B
 * @member Y
 * @member Select
 * @member Start
 * @member Up
 * @member Down
 * @member Left
 * @member Right
 * @member A
 * @member X
 * @member L
 * @member R
 * @member L2
 * @member R2
 * @member L3
 * @member R3
 * @enum_end
 */

/**
 * @enum_partial LibretroStick
 * @member Left
 * @member Right
 * @enum_end
 */

/**
 * @enum_partial LibretroDevice
 * @member None
 * @member Joypad
 * @member Mouse
 * @member Keyboard
 * @member Lightgun
 * @member Analog
 * @member Pointer
 * @enum_end
 */

/**
 * @enum_partial LibretroMouseButton
 * @member Left
 * @member Right
 * @member Middle
 * @member Button4
 * @member Button5
 * @member WheelUp
 * @member WheelDown
 * @member WheelLeft
 * @member WheelRight
 * @enum_end
 */

/**
 * @enum_partial LibretroLightgunButton
 * @member Trigger
 * @member Reload
 * @member AuxA
 * @member AuxB
 * @member AuxC
 * @member Start
 * @member Select
 * @member Up
 * @member Down
 * @member Left
 * @member Right
 * @enum_end
 */

/**
 * @enum_partial LibretroKeyMod
 * @member None
 * @member Shift
 * @member Ctrl
 * @member Alt
 * @member Meta
 * @member NumLock
 * @member CapsLock
 * @member ScrollLock
 * @enum_end
 */

/**
 * @enum_partial LibretroRumble
 * @member Strong
 * @member Weak
 * @enum_end
 */

/**
 * @enum_partial LibretroMemory
 * @member SaveRam
 * @member Rtc
 * @member SystemRam
 * @member VideoRam
 * @enum_end
 */

