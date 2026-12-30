#include "api.h"

net_server net_here;

void net_put(net_server *server, zane_bytes text) { server->bytes += (int64_t)text.size; }
int64_t net_sent(const net_server *server) { return server->bytes; }
int64_t text_length(const net_server *server, zane_bytes text) { return server->bytes * 0 + (int64_t)text.size; }
