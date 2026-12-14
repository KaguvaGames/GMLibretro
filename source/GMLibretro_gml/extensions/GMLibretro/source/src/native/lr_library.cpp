// Shared libraries and files with UTF-8 names.
//
// A core keeps its machine in global variables, so running it twice needs two copies of the library in memory. The
// system gives back the same one for the same file, so the second is loaded from a copy of the file with another name
// (on Android the linker can be told to load it again).
#include "lr_core.h"

#include <atomic>
#include <filesystem>
#include <fstream>

#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#else
#include <dlfcn.h>
#include <unistd.h>
#endif
#if defined(__ANDROID__)
#include <android/dlext.h>
#endif
#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <mach-o/dyld.h>
#endif

namespace fs = std::filesystem;

namespace lr
{
    // ----------------------------------------------------------------------------------------------------------------
    // Files
    // ----------------------------------------------------------------------------------------------------------------
    namespace
    {
        fs::path to_path(const std::string& utf8) { return fs::u8path(utf8); }
        std::string from_path(const fs::path& p) { return p.u8string(); }
    }

    bool file_exists(const std::string& path)
    {
        std::error_code ec;
        return !path.empty() && fs::is_regular_file(to_path(path), ec);
    }

    bool read_file(const std::string& path, std::vector<std::uint8_t>& out)
    {
        std::ifstream f(to_path(path), std::ios::binary | std::ios::ate);
        if (!f) return false;
        const std::streamoff size = f.tellg();
        if (size < 0) return false;
        out.resize(static_cast<std::size_t>(size));
        f.seekg(0);
        if (size > 0) f.read(reinterpret_cast<char*>(out.data()), size);
        return static_cast<bool>(f);
    }

    bool write_file(const std::string& path, const void* data, std::size_t size)
    {
        std::ofstream f(to_path(path), std::ios::binary | std::ios::trunc);
        if (!f) return false;
        f.write(static_cast<const char*>(data), static_cast<std::streamsize>(size));
        f.close();
        return static_cast<bool>(f);
    }

    bool make_dir(const std::string& path)
    {
        std::error_code ec;
        fs::create_directories(to_path(path), ec);
        return fs::is_directory(to_path(path), ec);
    }

    void delete_file(const std::string& path)
    {
        std::error_code ec;
        fs::remove(to_path(path), ec);
    }

    std::string absolute_path(const std::string& path)
    {
        std::error_code ec;
        const fs::path p = fs::weakly_canonical(fs::absolute(to_path(path), ec), ec);
        return ec ? path : from_path(p);
    }

    std::string file_name(const std::string& path)
    {
        const std::size_t at = path.find_last_of("/\\");
        return at == std::string::npos ? path : path.substr(at + 1);
    }

    // ----------------------------------------------------------------------------------------------------------------
    // Library
    // ----------------------------------------------------------------------------------------------------------------
    namespace
    {
#if defined(_WIN32)
        void* sys_open(const std::string& path, std::string& error)
        {
            const bool is_path = path.find_first_of("/\\") != std::string::npos;
            // LOAD_WITH_ALTERED_SEARCH_PATH: the DLLs a core needs can lie beside it. No message box when one is missing
            DWORD old_mode = 0;
            SetThreadErrorMode(SEM_FAILCRITICALERRORS | SEM_NOOPENFILEERRORBOX, &old_mode);
            const HMODULE h = LoadLibraryExW(to_path(path).make_preferred().c_str(), nullptr, is_path ? LOAD_WITH_ALTERED_SEARCH_PATH : 0);
            const DWORD code = h ? 0 : GetLastError();
            SetThreadErrorMode(old_mode, nullptr);
            if (!h)
            {
                char text[256] = "";
                FormatMessageA(FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS, nullptr, code,
                               MAKELANGID(LANG_ENGLISH, SUBLANG_ENGLISH_US), text, sizeof(text), nullptr);
                error = text;
                while (!error.empty() && (error.back() == '\n' || error.back() == '\r' || error.back() == ' ')) error.pop_back();
                if (code == ERROR_BAD_EXE_FORMAT) error += " (is the core for x64 Windows?)";
                error += " [" + std::to_string(code) + "]";
            }
            return reinterpret_cast<void*>(h);
        }
        void sys_close(void* h) { FreeLibrary(reinterpret_cast<HMODULE>(h)); }
        std::string sys_path(void* h, const std::string& fallback)
        {
            wchar_t name[2048];
            const DWORD n = GetModuleFileNameW(reinterpret_cast<HMODULE>(h), name, 2048);
            return n > 0 && n < 2048 ? from_path(fs::path(name)) : fallback;
        }
        [[maybe_unused]] std::string process_tag() { return std::to_string(GetCurrentProcessId()); }
#else
        void* sys_open(const std::string& path, std::string& error)
        {
            void* h = dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL);
            if (!h)
            {
                const char* e = dlerror();
                error = e ? e : "dlopen failed";
            }
            return h;
        }
        void sys_close(void* h) { dlclose(h); }
        std::string sys_path(void* h, const std::string& fallback)
        {
            Dl_info info{};
            void* s = dlsym(h, "retro_init");
            return s && dladdr(s, &info) && info.dli_fname ? std::string(info.dli_fname) : fallback;
        }
        [[maybe_unused]] std::string process_tag() { return std::to_string(getpid()); }
#endif

#if defined(__ANDROID__)
        // Loads the same file again with memory of its own (works for a library inside the APK too)
        void* sys_open_again(const std::string& path, std::string& error)
        {
            android_dlextinfo ext{};
            ext.flags = ANDROID_DLEXT_FORCE_LOAD;
            void* h = android_dlopen_ext(path.c_str(), RTLD_NOW | RTLD_LOCAL, &ext);
            if (!h)
            {
                const char* e = dlerror();
                error = e ? e : "android_dlopen_ext failed";
            }
            return h;
        }
#endif

#if defined(__APPLE__)
        // The folder of the app's program file
        fs::path app_dir()
        {
            char name[4096];
            uint32_t size = sizeof(name);
            if (_NSGetExecutablePath(name, &size) != 0) return {};
            return fs::path(name).parent_path();
        }
#endif

        // Where a bare name ("sameboy_libretro") can be, besides the system's own places
        std::vector<std::string> candidates(const std::string& path)
        {
            std::vector<std::string> out{path};
#if defined(__APPLE__)
            if (path.find('/') == std::string::npos)
            {
                const std::string base = path.size() > 10 && path.compare(path.size() - 10, 10, ".framework") == 0 ? path.substr(0, path.size() - 10) : path;
                for (const char* dir : {"Frameworks", "../Frameworks"})
                {
                    out.push_back(from_path(app_dir() / dir / (base + ".framework") / base));
                    out.push_back(from_path(app_dir() / dir / path));
                }
            }
#endif
            return out;
        }

        [[maybe_unused]] std::atomic<unsigned> g_copies{0}; // Android needs no copies
    }

    Library::~Library() { close(); }

    bool Library::open(const std::string& path, bool separate, [[maybe_unused]] const std::string& temp_dir, std::string& error)
    {
        close();
        std::string first_error;
        for (const std::string& name : candidates(path))
        {
            std::string e;
            if (!separate)
            {
                handle_ = sys_open(name, e);
                if (handle_)
                {
                    path_ = sys_path(handle_, name);
                    return true;
                }
            }
            else
            {
#if defined(__ANDROID__)
                handle_ = sys_open_again(name, e);
                if (handle_)
                {
                    path_ = name;
                    return true;
                }
#else
                if (file_exists(name))
                {
                    std::string stem = file_name(name), ext;
                    const std::size_t dot = stem.find_last_of('.');
                    if (dot != std::string::npos)
                    {
                        ext = stem.substr(dot);
                        stem.resize(dot);
                    }
                    const std::string copy = temp_dir + "/" + stem + "_" + process_tag() + "_" + std::to_string(++g_copies) + ext;
                    std::error_code ec;
                    fs::copy_file(to_path(name), to_path(copy), fs::copy_options::overwrite_existing, ec);
                    if (ec) e = "could not copy it to " + copy + ": " + ec.message();
                    else
                    {
                        handle_ = sys_open(copy, e);
                        if (handle_)
                        {
                            path_ = copy_ = copy;
                            return true;
                        }
                        delete_file(copy);
                    }
                }
                else e = "file not found: " + name;
#endif
            }
            if (first_error.empty()) first_error = e;
        }
        error = first_error;
        return false;
    }

    void Library::close()
    {
        if (handle_) sys_close(handle_);
        handle_ = nullptr;
        if (!copy_.empty()) delete_file(copy_);
        copy_.clear();
        path_.clear();
    }

    void* Library::symbol(const char* name) const
    {
        if (!handle_) return nullptr;
#if defined(_WIN32)
        return reinterpret_cast<void*>(GetProcAddress(reinterpret_cast<HMODULE>(handle_), name));
#else
        return dlsym(handle_, name);
#endif
    }
}
