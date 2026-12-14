// GMLibretro: the GML API (generated declarations in code_gen/native/GMLibretroInternal_native.h) on lr::Core.
// It checks every argument, so that Core only sees good ones. Everything here runs on the game's thread, except
// send_event / wants_log, which cores may call from threads of their own.
#include "GMLibretro_native.h"

#include "core/GMExtUtils.h"
#include "lr_core.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <map>
#include <mutex>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <mach-o/dyld.h>
#endif

using namespace gm::wire;
using namespace gm_structs;
using namespace lr;

namespace
{
    constexpr const char* kVersion = "1.0.0";

    std::map<std::int32_t, std::unique_ptr<Core>> g_cores;
    std::int32_t g_next_id = 1;

    std::mutex g_event_mutex;
    GMFunction g_event_callback;
    std::atomic<int> g_log_level{2};

    Core* find(std::int32_t handle)
    {
        const auto it = g_cores.find(handle);
        if (it != g_cores.end()) return it->second.get();
        fail(kInvalidHandle, std::to_string(handle) + " is not a loaded core");
        return nullptr;
    }

    // A running game is needed
    Core* find_running(std::int32_t handle)
    {
        Core* c = find(handle);
        if (c && !c->content_loaded())
        {
            fail(kNoContent, "no game is running in this core");
            return nullptr;
        }
        return c;
    }

    bool good(double v) { return std::isfinite(v); }

    bool check_port(std::int32_t port)
    {
        if (port >= 0 && port < static_cast<std::int32_t>(kPorts)) return true;
        fail(kInvalidArgument, "port must be 0-7");
        return false;
    }

    // The part of a GML buffer from offset on: at least size bytes, or null
    std::uint8_t* span(const GMBuffer& b, std::int32_t offset, std::uint64_t size)
    {
        if (!b.data() || offset < 0)
        {
            fail(kInvalidArgument, "bad buffer or offset");
            return nullptr;
        }
        if (static_cast<std::uint64_t>(offset) + size > b.length())
        {
            fail(kBufferTooSmall, "the buffer needs " + std::to_string(static_cast<std::uint64_t>(offset) + size) + " bytes and has " +
                                      std::to_string(b.length()));
            return nullptr;
        }
        return static_cast<std::uint8_t*>(b.data()) + offset;
    }

    bool is_full_path(const std::string& p)
    {
        if (p.empty()) return false;
        if (p[0] == '/' || p[0] == '\\') return true;
        return p.size() > 2 && p[1] == ':';
    }

    // game_save_id (libretro_set_save_area), for runners that have no file lookup for extensions (Android, iOS)
    std::string g_save_area;

    // Where GML writes a file of this name. Not a full path when nobody told us where the save area is
    std::string save_path(const std::string& name)
    {
        if (gm::files::HasFileLookup()) return gm::files::SaveFileName(name.c_str());
        return g_save_area.empty() ? name : g_save_area + "/" + name;
    }

    const char* save_area_hint()
    {
        return (gm::files::HasFileLookup() || !g_save_area.empty()) ? "" : " (the save area is not known: call libretro_set_save_area(game_save_id) first)";
    }

#if defined(__APPLE__) && TARGET_OS_IPHONE
    // An included file in the app: GameMaker puts them in "games", with lower-case names
    std::string included_path(const std::string& name)
    {
        char exe[4096];
        std::uint32_t size = sizeof(exe);
        if (_NSGetExecutablePath(exe, &size) != 0) return {};
        std::string p = exe;
        p.resize(p.rfind('/') + 1);
        p += "games/";
        for (const char c : name) p += c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c;
        return p;
    }
#endif

    // A name as GML's file functions look it up: save area, then included files. "" when there is no such file
    std::string resolve_file(const std::string& name)
    {
        if (name.empty()) return {};
        if (is_full_path(name)) return file_exists(name) ? name : std::string();
        const std::string p = gm::files::HasFileLookup() ? gm::files::ResolveReadPath(name.c_str()) : save_path(name);
        if (is_full_path(p) && file_exists(p)) return p;
#if defined(__APPLE__) && TARGET_OS_IPHONE
        const std::string included = included_path(name);
        if (!included.empty() && file_exists(included)) return included;
#endif
        return file_exists(name) ? absolute_path(name) : std::string();
    }

    // Default folders, made on first use
    bool g_dirs_ready = false;
    void prepare_dirs()
    {
        if (g_dirs_ready) return;
        g_dirs_ready = true;
        static const char* const names[kDirCount] = {"system", "saves", "assets", "temp"};
        std::string base = save_path("libretro");
        if (!is_full_path(base))
        {
            std::error_code ec;
            base = (std::filesystem::temp_directory_path(ec) / "GMLibretro").u8string();
        }
        for (int i = 0; i < kDirCount; ++i)
        {
            std::string& dir = settings().dirs[static_cast<std::size_t>(i)];
            if (!dir.empty()) continue;
            dir = base + "/" + names[i];
            make_dir(dir);
            if (i != kDirTemp) continue;
            // What a crashed run left behind (a running one keeps its files: they are younger than a day)
            std::error_code ec;
            const auto now = std::filesystem::file_time_type::clock::now();
            for (const auto& e : std::filesystem::directory_iterator(std::filesystem::u8path(dir), ec))
            {
                std::error_code ignored;
                if (now - std::filesystem::last_write_time(e.path(), ignored) > std::chrono::hours(24)) std::filesystem::remove_all(e.path(), ignored);
            }
        }
    }

    LibretroCoreInfo to_info(const SystemInfo& s, const std::string& path)
    {
        LibretroCoreInfo o{};
        o.error = kOk;
        o.name = s.name;
        o.version = s.version;
        o.extensions = s.extensions;
        o.needs_file = s.need_fullpath;
        o.reads_archives = s.block_extract;
        o.path = path;
        return o;
    }

    std::int16_t axis(double v) { return static_cast<std::int16_t>(std::lround(std::clamp(v, -1.0, 1.0) * 32767)); }
}

namespace lr
{
    void send_event(EventType type, std::int32_t core, std::int32_t level, double value, const std::string& text)
    {
        GMFunction cb;
        {
            const std::lock_guard<std::mutex> lock(g_event_mutex);
            cb = g_event_callback;
        }
        if (!cb) return;
        LibretroEvent e{};
        e.type = static_cast<std::int32_t>(type);
        e.core = core;
        e.level = level;
        e.value = value;
        e.text = text;
        cb.call(e); // queued: GML gets it on the next step
    }

    bool wants_log(std::int32_t level) { return level >= g_log_level.load(std::memory_order_relaxed); }
}

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------
std::string libretro_get_version() { return std::string("GMLibretro ") + kVersion + " (libretro API " + std::to_string(RETRO_API_VERSION) + ")"; }
std::int32_t libretro_last_error_code() { return last_code(); }
std::string libretro_last_error() { return last_message(); }
bool libretro_is_valid(std::int32_t core) { return g_cores.count(core) != 0; }

void libretro_destroy_all()
{
    g_cores.clear();
    mixer::shutdown();
    {
        const std::lock_guard<std::mutex> lock(g_event_mutex);
        g_event_callback = nullptr;
    }
    ok();
}

std::int32_t libretro_set_event_callback(const GMFunction& callback)
{
    if (!callback) return fail(kInvalidArgument, "callback must be a function");
    const std::lock_guard<std::mutex> lock(g_event_mutex);
    g_event_callback = callback;
    return ok();
}

std::int32_t libretro_clear_event_callback()
{
    const std::lock_guard<std::mutex> lock(g_event_mutex);
    g_event_callback = nullptr;
    return ok();
}

std::int32_t libretro_set_log_level(std::int32_t level)
{
    if (level < 0 || level > 3) return fail(kInvalidArgument, "level must be a LibretroLogLevel (0-3)");
    g_log_level = level;
    return ok();
}

std::int32_t libretro_set_save_area(std::string_view path)
{
    std::string p(path);
    while (p.size() > 1 && (p.back() == '/' || p.back() == '\\')) p.pop_back();
    if (!is_full_path(p)) return fail(kInvalidArgument, "path must be a full path: pass game_save_id");
    if (p == g_save_area || gm::files::HasFileLookup()) return ok();
    if (!g_cores.empty()) return fail(kInvalidArgument, "set the save area before loading cores");
    g_save_area = p;
    // Folders made before this are in the wrong place
    if (g_dirs_ready) settings().dirs = {};
    g_dirs_ready = false;
    return ok();
}

std::int32_t libretro_set_directory(std::int32_t directory, std::string_view path)
{
    if (directory < 0 || directory >= kDirCount) return fail(kInvalidArgument, "directory must be a LibretroDirectory (0-3)");
    if (path.empty()) return fail(kInvalidArgument, "path is empty");
    // Loaded cores may keep a pointer to the old text
    if (!g_cores.empty()) return fail(kInvalidArgument, "set folders before loading cores");
    prepare_dirs();
    std::string p(path);
    if (!is_full_path(p)) p = save_path(p);
    while (p.size() > 1 && (p.back() == '/' || p.back() == '\\')) p.pop_back();
    if (!is_full_path(p) || !make_dir(p)) return fail(kFileFailed, "could not make the folder " + p + save_area_hint());
    settings().dirs[static_cast<std::size_t>(directory)] = p;
    return ok();
}

std::string libretro_get_directory(std::int32_t directory)
{
    if (directory < 0 || directory >= kDirCount)
    {
        fail(kInvalidArgument, "directory must be a LibretroDirectory (0-3)");
        return {};
    }
    prepare_dirs();
    ok();
    return settings().dirs[static_cast<std::size_t>(directory)];
}

std::int32_t libretro_set_user(std::string_view language, std::string_view username)
{
    if (!g_cores.empty()) return fail(kInvalidArgument, "set the user before loading cores");
    static const std::pair<const char*, unsigned> codes[] = {
        {"en", RETRO_LANGUAGE_ENGLISH}, {"ja", RETRO_LANGUAGE_JAPANESE}, {"fr", RETRO_LANGUAGE_FRENCH},
        {"es", RETRO_LANGUAGE_SPANISH}, {"de", RETRO_LANGUAGE_GERMAN}, {"it", RETRO_LANGUAGE_ITALIAN},
        {"nl", RETRO_LANGUAGE_DUTCH}, {"pt-br", RETRO_LANGUAGE_PORTUGUESE_BRAZIL}, {"pt", RETRO_LANGUAGE_PORTUGUESE_PORTUGAL},
        {"ru", RETRO_LANGUAGE_RUSSIAN}, {"ko", RETRO_LANGUAGE_KOREAN}, {"zh-tw", RETRO_LANGUAGE_CHINESE_TRADITIONAL},
        {"zh", RETRO_LANGUAGE_CHINESE_SIMPLIFIED}, {"pl", RETRO_LANGUAGE_POLISH}, {"vi", RETRO_LANGUAGE_VIETNAMESE},
        {"ar", RETRO_LANGUAGE_ARABIC}, {"el", RETRO_LANGUAGE_GREEK}, {"tr", RETRO_LANGUAGE_TURKISH},
        {"fa", RETRO_LANGUAGE_PERSIAN}, {"he", RETRO_LANGUAGE_HEBREW}, {"fi", RETRO_LANGUAGE_FINNISH},
        {"id", RETRO_LANGUAGE_INDONESIAN}, {"sv", RETRO_LANGUAGE_SWEDISH}, {"uk", RETRO_LANGUAGE_UKRAINIAN},
        {"cs", RETRO_LANGUAGE_CZECH}, {"ca", RETRO_LANGUAGE_CATALAN}, {"hu", RETRO_LANGUAGE_HUNGARIAN},
        {"no", RETRO_LANGUAGE_NORWEGIAN}, {"th", RETRO_LANGUAGE_THAI}};
    std::string code(language);
    for (char& c : code) c = c == '_' ? '-' : c >= 'A' && c <= 'Z' ? static_cast<char>(c - 'A' + 'a') : c;
    unsigned lang = RETRO_LANGUAGE_ENGLISH;
    bool found = false;
    for (int pass = 0; pass < 2 && !found; ++pass, code = code.substr(0, code.find('-'))) // "es-mx", then "es"
        for (const auto& c : codes)
            if (code == c.first)
            {
                lang = c.second;
                found = true;
                break;
            }
    settings().language = lang;
    settings().username = std::string(username);
    return ok();
}

// ---------------------------------------------------------------------------------------------------------------------
// Cores
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    // The library to load: a file we can see, or a bare name for the system's loader
    std::string resolve_library(std::string_view path)
    {
        const std::string name(path);
        const std::string file = resolve_file(name);
        if (!file.empty()) return file;
        if (name.empty() || name.find_first_of("/\\") != std::string::npos)
        {
            fail(kFileNotFound, "file not found: " + name);
            return {};
        }
#if defined(_WIN32)
        fail(kFileNotFound, "file not found: " + name); // never from the system's folders
        return {};
#else
        return name;
#endif
    }
}

LibretroCoreInfo libretro_core_probe(std::string_view path)
{
    LibretroCoreInfo out{};
    prepare_dirs();
    const std::string file = resolve_library(path);
    SystemInfo info;
    std::string real;
    if (!file.empty() && Core::probe(file, info, real) == kOk) return to_info(info, real);
    out.error = last_code();
    return out;
}

std::int32_t libretro_core_load(std::string_view path)
{
    prepare_dirs();
    const std::string file = resolve_library(path);
    if (file.empty()) return last_code();
    int slot = -1;
    bool separate = false;
    for (int i = 0; i < kMaxCores; ++i)
    {
        bool taken = false;
        for (const auto& c : g_cores) taken = taken || c.second->slot() == i;
        if (!taken && slot < 0) slot = i;
    }
    if (slot < 0) return fail(kTooManyCores, "16 cores are loaded already");

    const std::int32_t id = g_next_id;
    auto core = std::make_unique<Core>(id, slot);
    const auto same = [](const std::string& a, const std::string& b) {
        std::error_code ec;
        return a == b || std::filesystem::equivalent(std::filesystem::u8path(a), std::filesystem::u8path(b), ec);
    };
    std::string from = file;
    for (const auto& c : g_cores)
        if (c.second->asked_path() == file || same(c.second->source_path(), file))
        {
            separate = true;
            from = c.second->source_path(); // the full path, also when it was asked by its bare name
        }
    const std::int32_t r = core->load(from, separate);
    if (r != kOk) return r;
    core->set_asked_path(file);
    ++g_next_id;
    g_cores.emplace(id, std::move(core));
    return id;
}

std::int32_t libretro_core_unload(std::int32_t core)
{
    if (!find(core)) return last_code();
    g_cores.erase(core);
    return ok();
}

LibretroCoreInfo libretro_core_get_info(std::int32_t core)
{
    const Core* c = find(core);
    if (!c)
    {
        LibretroCoreInfo out{};
        out.error = last_code();
        return out;
    }
    LibretroCoreInfo out = to_info(c->info(), c->library_path());
    out.runs_without_content = c->runs_without_content();
    out.performance_level = static_cast<std::int32_t>(c->performance_level());
    ok();
    return out;
}

std::int32_t libretro_core_reset(std::int32_t core)
{
    Core* c = find(core);
    return c ? c->reset() : last_code();
}

// ---------------------------------------------------------------------------------------------------------------------
// Content
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_content_load(std::int32_t core, std::string_view path)
{
    Core* c = find(core);
    if (!c) return last_code();
    const std::string file = resolve_file(std::string(path));
    if (file.empty()) return fail(kFileNotFound, "file not found: " + std::string(path) + save_area_hint());
    return c->content_file(file);
}

std::int32_t libretro_content_load_buffer(std::int32_t core, GMBuffer buffer, std::int32_t offset, std::int32_t size, std::string_view name)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (size <= 0) return fail(kInvalidArgument, "size must be > 0");
    if (name.empty()) return fail(kInvalidArgument, "name is empty: give the game's file name, such as \"game.gb\"");
    const std::uint8_t* data = span(buffer, offset, static_cast<std::uint64_t>(size));
    if (!data) return last_code();
    return c->content_memory(data, static_cast<std::size_t>(size), std::string(name));
}

std::int32_t libretro_content_load_none(std::int32_t core)
{
    Core* c = find(core);
    return c ? c->content_none() : last_code();
}

std::int32_t libretro_content_unload(std::int32_t core)
{
    Core* c = find(core);
    if (!c) return last_code();
    c->content_unload();
    return ok();
}

bool libretro_content_is_loaded(std::int32_t core)
{
    const Core* c = find(core);
    return c && c->content_loaded();
}

// ---------------------------------------------------------------------------------------------------------------------
// Running
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_update(std::int32_t core, double seconds)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (!good(seconds) || seconds < 0) return fail(kInvalidArgument, "seconds must be >= 0");
    return c->update(seconds);
}

std::int32_t libretro_run(std::int32_t core, std::int32_t frames)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (frames < 1 || frames > 600) return fail(kInvalidArgument, "frames must be 1-600");
    return c->run(frames);
}

std::int32_t libretro_set_speed(std::int32_t core, double speed)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (!good(speed) || speed < 0 || speed > 16) return fail(kInvalidArgument, "speed must be 0-16");
    c->set_speed(speed);
    return ok();
}

double libretro_get_speed(std::int32_t core)
{
    const Core* c = find(core);
    return c ? c->speed() : last_code();
}

// ---------------------------------------------------------------------------------------------------------------------
// Video
// ---------------------------------------------------------------------------------------------------------------------
LibretroVideoInfo libretro_video_get_info(std::int32_t core)
{
    LibretroVideoInfo o{};
    const Core* c = find(core);
    if (!c)
    {
        o.error = last_code();
        return o;
    }
    ok();
    const AvInfo& av = c->av();
    o.width = static_cast<std::int32_t>(c->width());
    o.height = static_cast<std::int32_t>(c->height());
    o.max_width = static_cast<std::int32_t>(av.geometry.max_width);
    o.max_height = static_cast<std::int32_t>(av.geometry.max_height);
    const double w = av.geometry.base_width, h = av.geometry.base_height;
    o.aspect = av.geometry.aspect_ratio > 0 ? static_cast<double>(av.geometry.aspect_ratio) : h > 0 ? w / h : 0;
    o.rotation = static_cast<std::int32_t>(c->rotation());
    o.fps = av.fps;
    o.pixel_format = c->pixel_format();
    o.frame = c->frame();
    o.frames_run = c->frames_run();
    return o;
}

double libretro_video_get_frame(std::int32_t core)
{
    const Core* c = find(core);
    return c ? c->frame() : last_code();
}

std::int32_t libretro_video_get_width(std::int32_t core)
{
    const Core* c = find(core);
    return c ? static_cast<std::int32_t>(c->width()) : last_code();
}

std::int32_t libretro_video_get_height(std::int32_t core)
{
    const Core* c = find(core);
    return c ? static_cast<std::int32_t>(c->height()) : last_code();
}

std::int32_t libretro_video_read(std::int32_t core, GMBuffer buffer, std::int32_t offset, std::int32_t order)
{
    const Core* c = find_running(core);
    if (!c) return last_code();
    if (order != 0 && order != 1) return fail(kInvalidArgument, "order must be a LibretroPixelOrder (0-1)");
    const std::uint64_t size = static_cast<std::uint64_t>(c->width()) * c->height() * 4;
    if (size == 0)
    {
        ok();
        return 0;
    }
    std::uint8_t* out = span(buffer, offset, size);
    if (!out) return last_code();
    c->convert(out, order == 1);
    ok();
    return static_cast<std::int32_t>(size);
}

double libretro_video_hash(std::int32_t core)
{
    const Core* c = find_running(core);
    if (!c || c->width() == 0) return -1;
    ok();
    return c->hash();
}

// ---------------------------------------------------------------------------------------------------------------------
// Audio
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_audio_set_mode(std::int32_t core, std::int32_t mode)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (mode < 0 || mode > 2) return fail(kInvalidArgument, "mode must be a LibretroAudioMode (0-2)");
    return c->set_audio_mode(mode);
}

std::int32_t libretro_audio_set_volume(std::int32_t core, double volume, double pan)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (!good(volume) || !good(pan) || volume < 0) return fail(kInvalidArgument, "volume must be 0-4 and pan -1 to 1");
    c->voice()->volume = static_cast<float>(std::min(volume, 4.0));
    c->voice()->pan = static_cast<float>(std::clamp(pan, -1.0, 1.0));
    return ok();
}

std::int32_t libretro_audio_set_latency(std::int32_t core, double milliseconds)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (!good(milliseconds) || milliseconds < 16 || milliseconds > 500) return fail(kInvalidArgument, "milliseconds must be 16-500");
    c->set_latency(milliseconds / 1000);
    return ok();
}

LibretroAudioInfo libretro_audio_get_info(std::int32_t core)
{
    LibretroAudioInfo o{};
    const Core* c = find(core);
    if (!c)
    {
        o.error = last_code();
        return o;
    }
    ok();
    const double rate = c->av().sample_rate;
    o.mode = c->audio_mode();
    o.sample_rate = rate;
    o.device_rate = mixer::device_rate();
    o.buffered = static_cast<std::int32_t>(c->voice()->ring.count());
    o.buffered_ms = rate > 0 ? o.buffered * 1000.0 / rate : 0;
    o.produced = c->audio_produced();
    o.consumed = static_cast<double>(c->voice()->consumed.load());
    o.dropped = c->audio_dropped();
    o.underruns = static_cast<std::int32_t>(c->voice()->underruns.load());
    o.peak = c->audio_peak();
    return o;
}

std::int32_t libretro_audio_read(std::int32_t core, GMBuffer buffer, std::int32_t offset, std::int32_t max_samples, std::int32_t channels,
                                 std::int32_t sample_rate)
{
    Core* c = find_running(core);
    if (!c) return last_code();
    if (c->audio_mode() != 2) return fail(kInvalidArgument, "libretro_audio_read needs libretro_audio_set_mode(core, LibretroAudioMode.Buffer)");
    if (channels != 1 && channels != 2) return fail(kInvalidArgument, "channels must be 1 or 2");
    if (max_samples < 0 || max_samples > 10000000) return fail(kInvalidArgument, "max_samples is out of range");
    if (sample_rate != 0 && (sample_rate < 8000 || sample_rate > 192000)) return fail(kInvalidArgument, "sample_rate must be 0 or 8000-192000");
    std::uint8_t* out = span(buffer, offset, static_cast<std::uint64_t>(max_samples) * static_cast<std::uint64_t>(channels) * 2);
    if (!out) return last_code();
    if (reinterpret_cast<std::uintptr_t>(out) % 2 != 0) return fail(kInvalidArgument, "offset must be even");
    ok();
    return static_cast<std::int32_t>(c->read_audio(reinterpret_cast<std::int16_t*>(out), static_cast<std::size_t>(max_samples), channels, sample_rate));
}

std::int32_t libretro_audio_suspend(bool suspended)
{
    return mixer::suspend(suspended) ? ok() : fail(kNotSupported, "the sound device did not answer");
}

std::int32_t libretro_audio_set_master_volume(double volume)
{
    if (!good(volume) || volume < 0) return fail(kInvalidArgument, "volume must be 0-4");
    mixer::set_master(static_cast<float>(std::min(volume, 4.0)));
    return ok();
}

// ---------------------------------------------------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_input_set_device(std::int32_t core, std::int32_t port, std::int32_t device)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (device < 0) return fail(kInvalidArgument, "device must be >= 0");
    return c->set_device(static_cast<unsigned>(port), static_cast<unsigned>(device));
}

std::vector<LibretroInputDevice> libretro_input_get_devices(std::int32_t core, std::int32_t port)
{
    std::vector<LibretroInputDevice> out;
    const Core* c = find(core);
    if (!c || !check_port(port)) return out;
    ok();
    if (const auto* types = c->controllers(static_cast<unsigned>(port)))
        for (const ControllerType& t : *types) out.push_back({static_cast<std::int32_t>(t.id), t.name});
    return out;
}

std::vector<LibretroInputDescription> libretro_input_get_descriptions(std::int32_t core)
{
    std::vector<LibretroInputDescription> out;
    const Core* c = find(core);
    if (!c) return out;
    ok();
    for (const InputDescription& d : c->descriptions())
        out.push_back({static_cast<std::int32_t>(d.port), static_cast<std::int32_t>(d.device), static_cast<std::int32_t>(d.index),
                       static_cast<std::int32_t>(d.id), d.text});
    return out;
}

std::int32_t libretro_input_set_joypad(std::int32_t core, std::int32_t port, std::int32_t buttons)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    PortInput& p = c->port(static_cast<unsigned>(port));
    p.joypad = static_cast<std::uint16_t>(buttons & 0xFFFF);
    for (std::size_t i = 0; i < 16; ++i) p.buttons[i] = p.joypad >> i & 1 ? std::int16_t{32767} : std::int16_t{0};
    return ok();
}

std::int32_t libretro_input_set_button(std::int32_t core, std::int32_t port, std::int32_t button, double value)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (button < 0 || button > 15) return fail(kInvalidArgument, "button must be a LibretroJoypad (0-15)");
    if (!good(value)) return fail(kInvalidArgument, "value must be 0-1");
    PortInput& p = c->port(static_cast<unsigned>(port));
    p.buttons[static_cast<std::size_t>(button)] = axis(std::max(value, 0.0));
    const unsigned bit = 1u << button;
    p.joypad = static_cast<std::uint16_t>(value >= 0.5 ? p.joypad | bit : p.joypad & ~bit);
    return ok();
}

std::int32_t libretro_input_set_analog(std::int32_t core, std::int32_t port, std::int32_t stick, double x, double y)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (stick != 0 && stick != 1) return fail(kInvalidArgument, "stick must be a LibretroStick (0-1)");
    if (!good(x) || !good(y)) return fail(kInvalidArgument, "x and y must be -1 to 1");
    PortInput& p = c->port(static_cast<unsigned>(port));
    p.sticks[stick][0] = axis(x);
    p.sticks[stick][1] = axis(y);
    return ok();
}

std::int32_t libretro_input_set_mouse(std::int32_t core, std::int32_t port, double dx, double dy, std::int32_t buttons)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (!good(dx) || !good(dy)) return fail(kInvalidArgument, "dx and dy must be numbers");
    PortInput& p = c->port(static_cast<unsigned>(port));
    p.mouse_dx = std::clamp(p.mouse_dx + dx, -100000.0, 100000.0);
    p.mouse_dy = std::clamp(p.mouse_dy + dy, -100000.0, 100000.0);
    constexpr std::uint32_t kWheel = 32 | 64 | 128 | 256;
    p.mouse_buttons = static_cast<std::uint32_t>(buttons) & ~kWheel;
    p.mouse_wheel |= static_cast<std::uint32_t>(buttons) & kWheel; // until a frame has seen it
    return ok();
}

std::int32_t libretro_input_set_pointer(std::int32_t core, std::int32_t port, std::int32_t index, double x, double y, bool pressed)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (index < 0 || index >= static_cast<std::int32_t>(kPointers)) return fail(kInvalidArgument, "index must be 0-7");
    if (!good(x) || !good(y)) return fail(kInvalidArgument, "x and y must be -1 to 1");
    auto& f = c->port(static_cast<unsigned>(port)).pointers[index];
    f.x = axis(x);
    f.y = axis(y);
    f.pressed = pressed && std::abs(x) <= 1 && std::abs(y) <= 1;
    return ok();
}

std::int32_t libretro_input_set_lightgun(std::int32_t core, std::int32_t port, double x, double y, std::int32_t buttons)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (!good(x) || !good(y)) return fail(kInvalidArgument, "x and y must be numbers");
    PortInput& p = c->port(static_cast<unsigned>(port));
    p.gun_outside = std::abs(x) > 1 || std::abs(y) > 1;
    p.gun_x = axis(x);
    p.gun_y = axis(y);
    p.gun_buttons = static_cast<std::uint32_t>(buttons);
    return ok();
}

std::int32_t libretro_input_set_key(std::int32_t core, std::int32_t key, bool pressed, std::int32_t character, std::int32_t modifiers)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (key <= 0 || key >= RETROK_LAST) return fail(kInvalidArgument, "key must be a libretro key number (RETROK), 1-" + std::to_string(RETROK_LAST - 1));
    ok();
    c->key(static_cast<unsigned>(key), pressed, static_cast<std::uint32_t>(std::max(character, 0)), static_cast<std::uint16_t>(modifiers));
    return last_code();
}

std::int32_t libretro_input_clear(std::int32_t core)
{
    Core* c = find(core);
    if (!c) return last_code();
    ok();
    c->clear_input();
    return last_code();
}

double libretro_input_get_rumble(std::int32_t core, std::int32_t port, std::int32_t motor)
{
    Core* c = find(core);
    if (!c || !check_port(port)) return last_code();
    if (motor != 0 && motor != 1) return fail(kInvalidArgument, "motor must be a LibretroRumble (0-1)");
    ok();
    return c->port(static_cast<unsigned>(port)).rumble[motor].load() / 65535.0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Options
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_option_count(std::int32_t core)
{
    const Core* c = find(core);
    if (!c) return last_code();
    ok();
    return static_cast<std::int32_t>(c->options().size());
}

LibretroOption libretro_option_get(std::int32_t core, std::int32_t index)
{
    LibretroOption o{};
    const Core* c = find(core);
    if (c && (index < 0 || static_cast<std::size_t>(index) >= c->options().size()))
    {
        fail(kNotFound, "the core has no option number " + std::to_string(index));
        c = nullptr;
    }
    if (!c)
    {
        o.error = last_code();
        return o;
    }
    ok();
    const Option& from = c->options()[static_cast<std::size_t>(index)];
    o.key = from.key;
    o.name = from.name;
    o.description = from.info;
    o.category = from.category.empty() ? std::string() : c->category_name(from.category);
    o.value = from.value;
    o.default_value = from.default_value;
    for (const OptionValue& v : from.values)
    {
        o.values.push_back(v.value);
        o.labels.push_back(v.label);
    }
    o.visible = from.visible;
    return o;
}

std::string libretro_option_get_value(std::int32_t core, std::string_view key)
{
    const Core* c = find(core);
    if (!c) return {};
    if (const Option* o = c->option(std::string(key)))
    {
        ok();
        return o->value;
    }
    fail(kNotFound, "the core has no option \"" + std::string(key) + "\"");
    return {};
}

std::int32_t libretro_option_set_value(std::int32_t core, std::string_view key, std::string_view value)
{
    Core* c = find(core);
    return c ? c->set_option(std::string(key), std::string(value)) : last_code();
}

std::int32_t libretro_option_reset(std::int32_t core)
{
    Core* c = find(core);
    if (!c) return last_code();
    c->reset_options();
    return ok();
}

// ---------------------------------------------------------------------------------------------------------------------
// States and memory
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_state_size(std::int32_t core)
{
    Core* c = find_running(core);
    if (!c) return last_code();
    ok();
    return static_cast<std::int32_t>(std::min<std::size_t>(c->state_size(), 0x7FFFFFFF));
}

std::int32_t libretro_state_save(std::int32_t core, GMBuffer buffer, std::int32_t offset)
{
    Core* c = find_running(core);
    if (!c) return last_code();
    const std::size_t size = c->state_size();
    if (size == 0 || size > 0x7FFFFFFF) return fail(kNotSupported, "this core can't save states");
    std::uint8_t* out = span(buffer, offset, size);
    if (!out) return last_code();
    const std::int32_t r = c->state_save(out, size);
    return r == kOk ? static_cast<std::int32_t>(size) : r;
}

std::int32_t libretro_state_load(std::int32_t core, GMBuffer buffer, std::int32_t offset, std::int32_t size)
{
    Core* c = find_running(core);
    if (!c) return last_code();
    if (size <= 0) return fail(kInvalidArgument, "size must be > 0");
    const std::uint8_t* data = span(buffer, offset, static_cast<std::uint64_t>(size));
    return data ? c->state_load(data, static_cast<std::size_t>(size)) : last_code();
}

namespace
{
    // address .. address + size inside a memory of the machine, or null
    std::uint8_t* machine_memory(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t size)
    {
        Core* c = find_running(core);
        if (!c) return nullptr;
        if (memory < 0) return fail(kInvalidArgument, "memory must be a LibretroMemory"), nullptr;
        std::size_t total = 0;
        std::uint8_t* data = c->memory(static_cast<unsigned>(memory), total);
        if (!data) return fail(kNotSupported, "this game or core has no such memory"), nullptr;
        if (address < 0 || size < 0 || static_cast<std::size_t>(address) + static_cast<std::size_t>(size) > total)
            return fail(kInvalidArgument, "outside this memory, which has " + std::to_string(total) + " bytes"), nullptr;
        ok();
        return data + address;
    }
}

std::int32_t libretro_memory_size(std::int32_t core, std::int32_t memory)
{
    Core* c = find_running(core);
    if (!c) return last_code();
    if (memory < 0) return fail(kInvalidArgument, "memory must be a LibretroMemory");
    ok();
    std::size_t size = 0;
    c->memory(static_cast<unsigned>(memory), size);
    return static_cast<std::int32_t>(std::min<std::size_t>(size, 0x7FFFFFFF));
}

std::int32_t libretro_memory_read(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t size, GMBuffer buffer, std::int32_t offset)
{
    const std::uint8_t* from = machine_memory(core, memory, address, size);
    if (!from) return last_code();
    std::uint8_t* to = span(buffer, offset, static_cast<std::uint64_t>(size));
    if (!to) return last_code();
    std::copy(from, from + size, to);
    return size;
}

std::int32_t libretro_memory_write(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t size, GMBuffer buffer, std::int32_t offset)
{
    std::uint8_t* to = machine_memory(core, memory, address, size);
    if (!to) return last_code();
    const std::uint8_t* from = span(buffer, offset, static_cast<std::uint64_t>(size));
    if (!from) return last_code();
    std::copy(from, from + size, to);
    return size;
}

std::int32_t libretro_memory_peek(std::int32_t core, std::int32_t memory, std::int32_t address)
{
    const std::uint8_t* from = machine_memory(core, memory, address, 1);
    return from ? *from : last_code();
}

std::int32_t libretro_memory_poke(std::int32_t core, std::int32_t memory, std::int32_t address, std::int32_t value)
{
    if (value < 0 || value > 255) return fail(kInvalidArgument, "value must be 0-255");
    std::uint8_t* to = machine_memory(core, memory, address, 1);
    if (!to) return last_code();
    *to = static_cast<std::uint8_t>(value);
    return kOk;
}

// ---------------------------------------------------------------------------------------------------------------------
// Cheats and discs
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t libretro_cheat_set(std::int32_t core, std::int32_t index, bool enabled, std::string_view code)
{
    Core* c = find(core);
    if (!c) return last_code();
    if (index < 0 || code.empty()) return fail(kInvalidArgument, "index must be >= 0 and code not empty");
    return c->cheat_set(static_cast<unsigned>(index), enabled, std::string(code));
}

std::int32_t libretro_cheat_reset(std::int32_t core)
{
    Core* c = find(core);
    return c ? c->cheat_reset() : last_code();
}

namespace
{
    Core* find_drive(std::int32_t core)
    {
        Core* c = find_running(core);
        if (c && !c->has_disc())
        {
            fail(kNotSupported, "this core has no disc drive");
            return nullptr;
        }
        return c;
    }
}

std::int32_t libretro_disc_count(std::int32_t core)
{
    Core* c = find_drive(core);
    if (!c) return last_code();
    ok();
    return static_cast<std::int32_t>(c->disc_count());
}

std::int32_t libretro_disc_get_index(std::int32_t core)
{
    Core* c = find_drive(core);
    if (!c) return last_code();
    ok();
    return static_cast<std::int32_t>(c->disc_index());
}

std::int32_t libretro_disc_set_index(std::int32_t core, std::int32_t index)
{
    Core* c = find_drive(core);
    if (!c) return last_code();
    if (index < 0 || index > static_cast<std::int32_t>(c->disc_count())) return fail(kNotFound, "there is no disc number " + std::to_string(index));
    return c->disc_set(static_cast<unsigned>(index));
}

std::string libretro_disc_get_label(std::int32_t core, std::int32_t index)
{
    Core* c = find_drive(core);
    if (!c) return {};
    if (index < 0 || index >= static_cast<std::int32_t>(c->disc_count()))
    {
        fail(kNotFound, "there is no disc number " + std::to_string(index));
        return {};
    }
    ok();
    return c->disc_label(static_cast<unsigned>(index));
}

std::int32_t libretro_disc_add(std::int32_t core, std::string_view path)
{
    Core* c = find_drive(core);
    if (!c) return last_code();
    const std::string file = resolve_file(std::string(path));
    if (file.empty()) return fail(kFileNotFound, "file not found: " + std::string(path) + save_area_hint());
    return c->disc_add(file);
}
