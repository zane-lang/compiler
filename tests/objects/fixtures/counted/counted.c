#include "counted.h"

long long counted_bump(long long by) { counted_total += by; return counted_total; }
