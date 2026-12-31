#include <zane_ffi.h>

typedef struct { int64_t bytes; } net_server;

extern net_server net_here;

void net_put(net_server *server, zane_bytes text);
int64_t net_sent(const net_server *server);
int64_t text_length(const net_server *server, zane_bytes text);
