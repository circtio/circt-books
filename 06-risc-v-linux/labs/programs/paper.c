// Everything that's stored in this box is written on the paper.
#define PAPER (*(volatile unsigned *)0x10000000)

void put(char letter) { PAPER = letter; }
