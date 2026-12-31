#include "tools.h"

// Everything that's stored in this box is written on the paper.
#define PAPER (*(volatile unsigned *)0x10000000)

void put(char letter) { PAPER = letter; }

void print(const char *text) {
  while (*text != 0) {
    put(*text);
    text = text + 1;
  }
}

void print_number(unsigned n) {
  if (n >= 10) print_number(n / 10);
  put('0' + n % 10);
}
