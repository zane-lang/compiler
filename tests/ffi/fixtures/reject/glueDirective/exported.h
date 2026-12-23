long long exported(void);
#pragma comment(linker, "/include:exported")
inline __attribute__((used)) long long inlined(void) { return 3; }
