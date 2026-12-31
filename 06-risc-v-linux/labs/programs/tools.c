#include "tools.h"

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

void print_hex(unsigned n) {
  for (int i = 28; i >= 0; i -= 4) put("0123456789abcdef"[(n >> i) & 15]);
}
