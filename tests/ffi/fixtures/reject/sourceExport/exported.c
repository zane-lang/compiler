/* `__declspec(dllexport)` and the pragma each give the object a linker
   directive on Windows. */
#include "exported.h"
__declspec(dllexport) long long exported(void) { return 1; }
#pragma comment(linker, "/include:included")
long long included(void) { return 2; }
