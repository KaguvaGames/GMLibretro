// Included before every file of SameBoy on Windows: the few things its sources expect from a Unix C library
#pragma once
#include <stdarg.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifndef _SSIZE_T_DEFINED
#define _SSIZE_T_DEFINED
typedef ptrdiff_t ssize_t;
#endif

static inline int vasprintf(char **out, const char *format, va_list args)
{
    va_list copy;
    va_copy(copy, args);
    int n = _vscprintf(format, copy);
    va_end(copy);
    *out = n < 0 ? NULL : (char *)malloc((size_t)n + 1);
    if (!*out) return -1;
    return vsnprintf(*out, (size_t)n + 1, format, args);
}
