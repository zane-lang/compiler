extern long long started_runs;

__attribute__((constructor)) static void started_start(void) { started_runs++; }
long long started_runs_read(void);
