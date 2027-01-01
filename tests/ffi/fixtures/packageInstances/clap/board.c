#include "board.h"

clap_board clap_board_one;
void clap_board_start(clap_board *board) { board->presses += 10; }
int32_t clap_board_pressed(clap_board *board) { return ++board->presses; }
