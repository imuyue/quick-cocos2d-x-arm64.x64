#include <stdio.h>

// The bundled Win32 libraries were built with the VS2012 CRT.  VS2015+
// removed __iob_func and replaced it with the indexed UCRT entry point.
extern "C" FILE* __cdecl __acrt_iob_func(unsigned int index);

extern "C" FILE* __cdecl __iob_func(void)
{
    // VS2012 callers use __iob_func() + 0x40 for stderr.  UCRT's FILE
    // objects are not laid out with the old 0x20-byte stride, so return a
    // compatibility base whose old stderr slot points at UCRT stderr.
    unsigned char* stderrAddress = reinterpret_cast<unsigned char*>(__acrt_iob_func(2));
    return reinterpret_cast<FILE*>(stderrAddress - 0x40);
}

// Some old objects reference the CRT function through its __declspec(dllimport)
// thunk.  Provide that thunk locally so those objects do not call an invalid
// or missing import slot when linked with the current CRT.
extern "C" FILE* (__cdecl* __imp____iob_func)(void) = __iob_func;
