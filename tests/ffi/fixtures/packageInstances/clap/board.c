#include "board.h"

clap_board clap_board_one;
int32_t clap_board_pressed(clap_board *board) { return ++board->presses; }
