#include "tools.h"

// Read a number. The letter behind it goes to *next.
static int number(char *next) {
  int n = 0;
  char letter = get();
  while (letter >= '0' && letter <= '9') {
    put(letter);
    n = 10 * n + letter - '0';
    letter = get();
  }
  put(letter);
  *next = letter;
  return n;
}

int main(void) {
  for (;;) {
    char what, end;
    int a = number(&what);
    if (what == '\n') return 0;           // an empty line is the end
    int b = number(&end);
    int result = what == '+' ? a + b : what == '-' ? a - b : what == '*' ? a * b : b == 0 ? 0 : a / b;
    if (result < 0) {
      put('-');
      result = -result;
    }
    print_number(result);
    put('\n');
  }
}
