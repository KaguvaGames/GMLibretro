// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum LibretroError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    FileNotFound = -3,
    LoadFailed = -4,
    NotACore = -5,
    TooManyCores = -6,
    NoContent = -7,
    ContentRefused = -8,
    NeedsContent = -9,
    BufferTooSmall = -10,
    NotSupported = -11,
    NotFound = -12,
    StateFailed = -13,
    FileFailed = -14,
    CoreException = -15
}

enum LibretroEventType
{
    Log = 0,
    Message = 1,
    Shutdown = 2,
    VideoChanged = 3,
    OptionsChanged = 4,
    HardwareRefused = 5
}

enum LibretroLogLevel
{
    Debug = 0,
    Info = 1,
    Warning = 2,
    Error = 3
}

enum LibretroDirectory
{
    System = 0,
    Save = 1,
    Assets = 2,
    Temp = 3
}

enum LibretroPixelOrder
{
    Rgba = 0,
    Bgra = 1
}

enum LibretroPixelFormat
{
    Xrgb1555 = 0,
    Xrgb8888 = 1,
    Rgb565 = 2
}

enum LibretroAudioMode
{
    Off = 0,
    Speaker = 1,
    Buffer = 2
}

enum LibretroJoypad
{
    B = 0,
    Y = 1,
    Select = 2,
    Start = 3,
    Up = 4,
    Down = 5,
    Left = 6,
    Right = 7,
    A = 8,
    X = 9,
    L = 10,
    R = 11,
    L2 = 12,
    R2 = 13,
    L3 = 14,
    R3 = 15
}

enum LibretroStick
{
    Left = 0,
    Right = 1
}

enum LibretroDevice
{
    None = 0,
    Joypad = 1,
    Mouse = 2,
    Keyboard = 3,
    Lightgun = 4,
    Analog = 5,
    Pointer = 6
}

enum LibretroMouseButton
{
    Left = 1,
    Right = 2,
    Middle = 4,
    Button4 = 8,
    Button5 = 16,
    WheelUp = 32,
    WheelDown = 64,
    WheelLeft = 128,
    WheelRight = 256
}

enum LibretroLightgunButton
{
    Trigger = 1,
    Reload = 2,
    AuxA = 4,
    AuxB = 8,
    AuxC = 16,
    Start = 32,
    Select = 64,
    Up = 128,
    Down = 256,
    Left = 512,
    Right = 1024
}

enum LibretroKeyMod
{
    None = 0,
    Shift = 1,
    Ctrl = 2,
    Alt = 4,
    Meta = 8,
    NumLock = 16,
    CapsLock = 32,
    ScrollLock = 64
}

enum LibretroRumble
{
    Strong = 0,
    Weak = 1
}

enum LibretroMemory
{
    SaveRam = 0,
    Rtc = 1,
    SystemRam = 2,
    VideoRam = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.LibretroCoreInfo}
 */
function LibretroCoreInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2822907535;

    self.error = undefined;
    self.name = undefined;
    self.version = undefined;
    self.extensions = undefined;
    self.needs_file = undefined;
    self.reads_archives = undefined;
    self.runs_without_content = undefined;
    self.performance_level = undefined;
    self.path = undefined;

}

/**
 * @returns {Struct.LibretroVideoInfo}
 */
function LibretroVideoInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3566904787;

    self.error = undefined;
    self.width = undefined;
    self.height = undefined;
    self.max_width = undefined;
    self.max_height = undefined;
    self.aspect = undefined;
    self.rotation = undefined;
    self.fps = undefined;
    self.pixel_format = undefined;
    self.frame = undefined;
    self.frames_run = undefined;

}

/**
 * @returns {Struct.LibretroAudioInfo}
 */
function LibretroAudioInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1764990758;

    self.error = undefined;
    self.mode = undefined;
    self.sample_rate = undefined;
    self.device_rate = undefined;
    self.buffered = undefined;
    self.buffered_ms = undefined;
    self.produced = undefined;
    self.consumed = undefined;
    self.dropped = undefined;
    self.underruns = undefined;
    self.peak = undefined;

}

/**
 * @returns {Struct.LibretroOption}
 */
function LibretroOption() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2536604053;

    self.error = undefined;
    self.key = undefined;
    self.name = undefined;
    self.description = undefined;
    self.category = undefined;
    self.value = undefined;
    self.default_value = undefined;
    self.values = undefined;
    self.labels = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.LibretroInputDevice}
 */
function LibretroInputDevice() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3812005706;

    self.device = undefined;
    self.name = undefined;

}

/**
 * @returns {Struct.LibretroInputDescription}
 */
function LibretroInputDescription() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 930500938;

    self.port = undefined;
    self.device = undefined;
    self.index = undefined;
    self.button = undefined;
    self.text = undefined;

}

/**
 * @returns {Struct.LibretroEvent}
 */
function LibretroEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2318338340;

    self.type = undefined;
    self.core = undefined;
    self.level = undefined;
    self.value = undefined;
    self.text = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __LibretroCoreInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroCoreInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroCoreInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: version, type: String
        if (!is_string(self.version)) show_error($"{_where} :: self.version expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.version));
        buffer_write(_buffer, buffer_string, self.version);

        // field: extensions, type: String[]
        if (!is_array(self.extensions)) show_error($"{_where} :: self.extensions expected array", true);
        var __length__ = array_length(self.extensions);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.extensions[_i])) show_error($"{_where} :: self.extensions[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.extensions[_i]));
            buffer_write(_buffer, buffer_string, self.extensions[_i]);
        }

        // field: needs_file, type: Bool
        if (!is_bool(self.needs_file)) show_error($"{_where} :: self.needs_file expected bool", true);
        buffer_write(_buffer, buffer_bool, self.needs_file);

        // field: reads_archives, type: Bool
        if (!is_bool(self.reads_archives)) show_error($"{_where} :: self.reads_archives expected bool", true);
        buffer_write(_buffer, buffer_bool, self.reads_archives);

        // field: runs_without_content, type: Bool
        if (!is_bool(self.runs_without_content)) show_error($"{_where} :: self.runs_without_content expected bool", true);
        buffer_write(_buffer, buffer_bool, self.runs_without_content);

        // field: performance_level, type: Int32
        if (!is_numeric(self.performance_level)) show_error($"{_where} :: self.performance_level expected number", true);
        buffer_write(_buffer, buffer_s32, self.performance_level);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

    }
}

/**
 * @func __LibretroCoreInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroCoreInfo}
 * @ignore
 */
function __LibretroCoreInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroCoreInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: version, type: String
        buffer_read(_buffer, buffer_u32);
        self.version = buffer_read(_buffer, buffer_string);

        // field: extensions, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.extensions = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.extensions[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: needs_file, type: Bool
        self.needs_file = bool(buffer_read(_buffer, buffer_bool));

        // field: reads_archives, type: Bool
        self.reads_archives = bool(buffer_read(_buffer, buffer_bool));

        // field: runs_without_content, type: Bool
        self.runs_without_content = bool(buffer_read(_buffer, buffer_bool));

        // field: performance_level, type: Int32
        self.performance_level = buffer_read(_buffer, buffer_s32);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LibretroVideoInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroVideoInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroVideoInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: max_width, type: Int32
        if (!is_numeric(self.max_width)) show_error($"{_where} :: self.max_width expected number", true);
        buffer_write(_buffer, buffer_s32, self.max_width);

        // field: max_height, type: Int32
        if (!is_numeric(self.max_height)) show_error($"{_where} :: self.max_height expected number", true);
        buffer_write(_buffer, buffer_s32, self.max_height);

        // field: aspect, type: Float64
        if (!is_numeric(self.aspect)) show_error($"{_where} :: self.aspect expected number", true);
        buffer_write(_buffer, buffer_f64, self.aspect);

        // field: rotation, type: Int32
        if (!is_numeric(self.rotation)) show_error($"{_where} :: self.rotation expected number", true);
        buffer_write(_buffer, buffer_s32, self.rotation);

        // field: fps, type: Float64
        if (!is_numeric(self.fps)) show_error($"{_where} :: self.fps expected number", true);
        buffer_write(_buffer, buffer_f64, self.fps);

        // field: pixel_format, type: Int32
        if (!is_numeric(self.pixel_format)) show_error($"{_where} :: self.pixel_format expected number", true);
        buffer_write(_buffer, buffer_s32, self.pixel_format);

        // field: frame, type: Float64
        if (!is_numeric(self.frame)) show_error($"{_where} :: self.frame expected number", true);
        buffer_write(_buffer, buffer_f64, self.frame);

        // field: frames_run, type: Float64
        if (!is_numeric(self.frames_run)) show_error($"{_where} :: self.frames_run expected number", true);
        buffer_write(_buffer, buffer_f64, self.frames_run);

    }
}

/**
 * @func __LibretroVideoInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroVideoInfo}
 * @ignore
 */
function __LibretroVideoInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroVideoInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: max_width, type: Int32
        self.max_width = buffer_read(_buffer, buffer_s32);

        // field: max_height, type: Int32
        self.max_height = buffer_read(_buffer, buffer_s32);

        // field: aspect, type: Float64
        self.aspect = buffer_read(_buffer, buffer_f64);

        // field: rotation, type: Int32
        self.rotation = buffer_read(_buffer, buffer_s32);

        // field: fps, type: Float64
        self.fps = buffer_read(_buffer, buffer_f64);

        // field: pixel_format, type: Int32
        self.pixel_format = buffer_read(_buffer, buffer_s32);

        // field: frame, type: Float64
        self.frame = buffer_read(_buffer, buffer_f64);

        // field: frames_run, type: Float64
        self.frames_run = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LibretroAudioInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroAudioInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroAudioInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: mode, type: Int32
        if (!is_numeric(self.mode)) show_error($"{_where} :: self.mode expected number", true);
        buffer_write(_buffer, buffer_s32, self.mode);

        // field: sample_rate, type: Float64
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_f64, self.sample_rate);

        // field: device_rate, type: Int32
        if (!is_numeric(self.device_rate)) show_error($"{_where} :: self.device_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.device_rate);

        // field: buffered, type: Int32
        if (!is_numeric(self.buffered)) show_error($"{_where} :: self.buffered expected number", true);
        buffer_write(_buffer, buffer_s32, self.buffered);

        // field: buffered_ms, type: Float64
        if (!is_numeric(self.buffered_ms)) show_error($"{_where} :: self.buffered_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.buffered_ms);

        // field: produced, type: Float64
        if (!is_numeric(self.produced)) show_error($"{_where} :: self.produced expected number", true);
        buffer_write(_buffer, buffer_f64, self.produced);

        // field: consumed, type: Float64
        if (!is_numeric(self.consumed)) show_error($"{_where} :: self.consumed expected number", true);
        buffer_write(_buffer, buffer_f64, self.consumed);

        // field: dropped, type: Float64
        if (!is_numeric(self.dropped)) show_error($"{_where} :: self.dropped expected number", true);
        buffer_write(_buffer, buffer_f64, self.dropped);

        // field: underruns, type: Int32
        if (!is_numeric(self.underruns)) show_error($"{_where} :: self.underruns expected number", true);
        buffer_write(_buffer, buffer_s32, self.underruns);

        // field: peak, type: Float64
        if (!is_numeric(self.peak)) show_error($"{_where} :: self.peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.peak);

    }
}

/**
 * @func __LibretroAudioInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroAudioInfo}
 * @ignore
 */
function __LibretroAudioInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroAudioInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: mode, type: Int32
        self.mode = buffer_read(_buffer, buffer_s32);

        // field: sample_rate, type: Float64
        self.sample_rate = buffer_read(_buffer, buffer_f64);

        // field: device_rate, type: Int32
        self.device_rate = buffer_read(_buffer, buffer_s32);

        // field: buffered, type: Int32
        self.buffered = buffer_read(_buffer, buffer_s32);

        // field: buffered_ms, type: Float64
        self.buffered_ms = buffer_read(_buffer, buffer_f64);

        // field: produced, type: Float64
        self.produced = buffer_read(_buffer, buffer_f64);

        // field: consumed, type: Float64
        self.consumed = buffer_read(_buffer, buffer_f64);

        // field: dropped, type: Float64
        self.dropped = buffer_read(_buffer, buffer_f64);

        // field: underruns, type: Int32
        self.underruns = buffer_read(_buffer, buffer_s32);

        // field: peak, type: Float64
        self.peak = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LibretroOption_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroOption} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroOption_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: key, type: String
        if (!is_string(self.key)) show_error($"{_where} :: self.key expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.key));
        buffer_write(_buffer, buffer_string, self.key);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.description));
        buffer_write(_buffer, buffer_string, self.description);

        // field: category, type: String
        if (!is_string(self.category)) show_error($"{_where} :: self.category expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.category));
        buffer_write(_buffer, buffer_string, self.category);

        // field: value, type: String
        if (!is_string(self.value)) show_error($"{_where} :: self.value expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.value));
        buffer_write(_buffer, buffer_string, self.value);

        // field: default_value, type: String
        if (!is_string(self.default_value)) show_error($"{_where} :: self.default_value expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.default_value));
        buffer_write(_buffer, buffer_string, self.default_value);

        // field: values, type: String[]
        if (!is_array(self.values)) show_error($"{_where} :: self.values expected array", true);
        var __length__ = array_length(self.values);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.values[_i])) show_error($"{_where} :: self.values[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.values[_i]));
            buffer_write(_buffer, buffer_string, self.values[_i]);
        }

        // field: labels, type: String[]
        if (!is_array(self.labels)) show_error($"{_where} :: self.labels expected array", true);
        var __length__ = array_length(self.labels);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.labels[_i])) show_error($"{_where} :: self.labels[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.labels[_i]));
            buffer_write(_buffer, buffer_string, self.labels[_i]);
        }

        // field: visible, type: Bool
        if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
        buffer_write(_buffer, buffer_bool, self.visible);

    }
}

/**
 * @func __LibretroOption_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroOption}
 * @ignore
 */
function __LibretroOption_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroOption();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: key, type: String
        buffer_read(_buffer, buffer_u32);
        self.key = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: category, type: String
        buffer_read(_buffer, buffer_u32);
        self.category = buffer_read(_buffer, buffer_string);

        // field: value, type: String
        buffer_read(_buffer, buffer_u32);
        self.value = buffer_read(_buffer, buffer_string);

        // field: default_value, type: String
        buffer_read(_buffer, buffer_u32);
        self.default_value = buffer_read(_buffer, buffer_string);

        // field: values, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.values = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.values[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: labels, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.labels = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.labels[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: visible, type: Bool
        self.visible = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __LibretroInputDevice_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroInputDevice} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroInputDevice_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

    }
}

/**
 * @func __LibretroInputDevice_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroInputDevice}
 * @ignore
 */
function __LibretroInputDevice_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroInputDevice();
    with (_inst)
    {
        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LibretroInputDescription_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroInputDescription} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroInputDescription_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: port, type: Int32
        if (!is_numeric(self.port)) show_error($"{_where} :: self.port expected number", true);
        buffer_write(_buffer, buffer_s32, self.port);

        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: index, type: Int32
        if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
        buffer_write(_buffer, buffer_s32, self.index);

        // field: button, type: Int32
        if (!is_numeric(self.button)) show_error($"{_where} :: self.button expected number", true);
        buffer_write(_buffer, buffer_s32, self.button);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

    }
}

/**
 * @func __LibretroInputDescription_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroInputDescription}
 * @ignore
 */
function __LibretroInputDescription_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroInputDescription();
    with (_inst)
    {
        // field: port, type: Int32
        self.port = buffer_read(_buffer, buffer_s32);

        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: index, type: Int32
        self.index = buffer_read(_buffer, buffer_s32);

        // field: button, type: Int32
        self.button = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LibretroEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LibretroEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LibretroEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: Int32
        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: core, type: Int32
        if (!is_numeric(self.core)) show_error($"{_where} :: self.core expected number", true);
        buffer_write(_buffer, buffer_s32, self.core);

        // field: level, type: Int32
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_s32, self.level);

        // field: value, type: Float64
        if (!is_numeric(self.value)) show_error($"{_where} :: self.value expected number", true);
        buffer_write(_buffer, buffer_f64, self.value);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

    }
}

/**
 * @func __LibretroEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LibretroEvent}
 * @ignore
 */
function __LibretroEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LibretroEvent();
    with (_inst)
    {
        // field: type, type: Int32
        self.type = buffer_read(_buffer, buffer_s32);

        // field: core, type: Int32
        self.core = buffer_read(_buffer, buffer_s32);

        // field: level, type: Int32
        self.level = buffer_read(_buffer, buffer_s32);

        // field: value, type: Float64
        self.value = buffer_read(_buffer, buffer_f64);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function libretro_get_version (no wrapper is required)


// Skipping function libretro_last_error_code (no wrapper is required)


// Skipping function libretro_last_error (no wrapper is required)


// Skipping function libretro_is_valid (no wrapper is required)


// Skipping function libretro_destroy_all (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function libretro_set_event_callback(_callback)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLibretro_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __libretro_set_event_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_clear_event_callback (no wrapper is required)


// Skipping function libretro_set_log_level (no wrapper is required)


// Skipping function libretro_set_save_area (no wrapper is required)


// Skipping function libretro_set_directory (no wrapper is required)


// Skipping function libretro_get_directory (no wrapper is required)


// Skipping function libretro_set_user (no wrapper is required)


/**
 * @param {String} _path
 * @returns {Struct.LibretroCoreInfo}
 */
function libretro_core_probe(_path)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_core_probe(_path, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LibretroCoreInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function libretro_core_load (no wrapper is required)


// Skipping function libretro_core_unload (no wrapper is required)


/**
 * @param {Real} _core
 * @returns {Struct.LibretroCoreInfo}
 */
function libretro_core_get_info(_core)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_core_get_info(_core, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LibretroCoreInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function libretro_core_reset (no wrapper is required)


// Skipping function libretro_content_load (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {String} _name
 * @returns {Real}
 */
function libretro_content_load_buffer(_core, _buffer, _offset, _size, _name)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    var __return_value__ = __libretro_content_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_content_load_none (no wrapper is required)


// Skipping function libretro_content_unload (no wrapper is required)


// Skipping function libretro_content_is_loaded (no wrapper is required)


// Skipping function libretro_update (no wrapper is required)


// Skipping function libretro_run (no wrapper is required)


// Skipping function libretro_set_speed (no wrapper is required)


// Skipping function libretro_get_speed (no wrapper is required)


/**
 * @param {Real} _core
 * @returns {Struct.LibretroVideoInfo}
 */
function libretro_video_get_info(_core)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_video_get_info(_core, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LibretroVideoInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function libretro_video_get_frame (no wrapper is required)


// Skipping function libretro_video_get_width (no wrapper is required)


// Skipping function libretro_video_get_height (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _order
 * @returns {Real}
 */
function libretro_video_read(_core, _buffer, _offset, _order)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _order, type: Int32
    if (!is_numeric(_order)) show_error($"{_GMFUNCTION_} :: _order expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _order);

    var __return_value__ = __libretro_video_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_video_hash (no wrapper is required)


// Skipping function libretro_audio_set_mode (no wrapper is required)


// Skipping function libretro_audio_set_volume (no wrapper is required)


// Skipping function libretro_audio_set_latency (no wrapper is required)


/**
 * @param {Real} _core
 * @returns {Struct.LibretroAudioInfo}
 */
function libretro_audio_get_info(_core)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_audio_get_info(_core, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LibretroAudioInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _core
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _max_samples
 * @param {Real} _channels
 * @param {Real} _sample_rate
 * @returns {Real}
 */
function libretro_audio_read(_core, _buffer, _offset, _max_samples, _channels, _sample_rate)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _max_samples, type: Int32
    if (!is_numeric(_max_samples)) show_error($"{_GMFUNCTION_} :: _max_samples expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_samples);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    var __return_value__ = __libretro_audio_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_audio_suspend (no wrapper is required)


// Skipping function libretro_audio_set_master_volume (no wrapper is required)


// Skipping function libretro_input_set_device (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Real} _port
 * @returns {Array[Struct.LibretroInputDevice]}
 */
function libretro_input_get_devices(_core, _port)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_input_get_devices(_core, _port, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = __LibretroInputDevice_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    return __result__;
}

/**
 * @param {Real} _core
 * @returns {Array[Struct.LibretroInputDescription]}
 */
function libretro_input_get_descriptions(_core)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_input_get_descriptions(_core, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = __LibretroInputDescription_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    return __result__;
}

// Skipping function libretro_input_set_joypad (no wrapper is required)


// Skipping function libretro_input_set_button (no wrapper is required)


// Skipping function libretro_input_set_analog (no wrapper is required)


// Skipping function libretro_input_set_mouse (no wrapper is required)


// Skipping function libretro_input_set_pointer (no wrapper is required)


// Skipping function libretro_input_set_lightgun (no wrapper is required)


// Skipping function libretro_input_set_key (no wrapper is required)


// Skipping function libretro_input_clear (no wrapper is required)


// Skipping function libretro_input_get_rumble (no wrapper is required)


// Skipping function libretro_option_count (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Real} _index
 * @returns {Struct.LibretroOption}
 */
function libretro_option_get(_core, _index)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __libretro_option_get(_core, _index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LibretroOption_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function libretro_option_get_value (no wrapper is required)


// Skipping function libretro_option_set_value (no wrapper is required)


// Skipping function libretro_option_reset (no wrapper is required)


// Skipping function libretro_state_size (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function libretro_state_save(_core, _buffer, _offset)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __libretro_state_save(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _core
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function libretro_state_load(_core, _buffer, _offset, _size)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __libretro_state_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_memory_size (no wrapper is required)


/**
 * @param {Real} _core
 * @param {Real} _memory
 * @param {Real} _address
 * @param {Real} _size
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function libretro_memory_read(_core, _memory, _address, _size, _buffer, _offset)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _memory, type: Int32
    if (!is_numeric(_memory)) show_error($"{_GMFUNCTION_} :: _memory expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _memory);

    // param: _address, type: Int32
    if (!is_numeric(_address)) show_error($"{_GMFUNCTION_} :: _address expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _address);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __libretro_memory_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _core
 * @param {Real} _memory
 * @param {Real} _address
 * @param {Real} _size
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function libretro_memory_write(_core, _memory, _address, _size, _buffer, _offset)
{
    var __available__ = __GMLibretro_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _core, type: Int32
    if (!is_numeric(_core)) show_error($"{_GMFUNCTION_} :: _core expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _core);

    // param: _memory, type: Int32
    if (!is_numeric(_memory)) show_error($"{_GMFUNCTION_} :: _memory expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _memory);

    // param: _address, type: Int32
    if (!is_numeric(_address)) show_error($"{_GMFUNCTION_} :: _address expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _address);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMLibretro_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __libretro_memory_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function libretro_memory_peek (no wrapper is required)


// Skipping function libretro_memory_poke (no wrapper is required)


// Skipping function libretro_cheat_set (no wrapper is required)


// Skipping function libretro_cheat_reset (no wrapper is required)


// Skipping function libretro_disc_count (no wrapper is required)


// Skipping function libretro_disc_get_index (no wrapper is required)


// Skipping function libretro_disc_set_index (no wrapper is required)


// Skipping function libretro_disc_get_label (no wrapper is required)


// Skipping function libretro_disc_add (no wrapper is required)


/// @ignore
function __GMLibretro_get_decoders()
{
    static __decoders__ = [
        __LibretroCoreInfo_decode,
        __LibretroVideoInfo_decode,
        __LibretroAudioInfo_decode,
        __LibretroOption_decode,
        __LibretroInputDevice_decode,
        __LibretroInputDescription_decode,
        __LibretroEvent_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMLibretro_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMLibretro_invocation_handler, __GMLibretro_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMLibretro_is_available()
{
    static __available__ = extension_exists("GMLibretro");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export LibretroError, LibretroEventType, LibretroLogLevel, LibretroDirectory, LibretroPixelOrder, LibretroPixelFormat, LibretroAudioMode, LibretroJoypad, LibretroStick, LibretroDevice, LibretroMouseButton, LibretroLightgunButton, LibretroKeyMod, LibretroRumble, LibretroMemory, LibretroCoreInfo, LibretroVideoInfo, LibretroAudioInfo, LibretroOption, LibretroInputDevice, LibretroInputDescription, LibretroEvent, libretro_set_event_callback, libretro_core_probe, libretro_core_get_info, libretro_content_load_buffer, libretro_video_get_info, libretro_video_read, libretro_audio_get_info, libretro_audio_read, libretro_input_get_devices, libretro_input_get_descriptions, libretro_option_get, libretro_state_save, libretro_state_load, libretro_memory_read, libretro_memory_write
