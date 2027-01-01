#include <stdint.h>

typedef struct clap_board { int32_t presses; } clap_board;
extern clap_board clap_board_one;
void clap_board_start(clap_board *board);
int32_t clap_board_pressed(clap_board *board);
