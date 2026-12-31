#include "tools.h"

int main(void) {
  unsigned longest = 0, best = 0;
  for (unsigned first = 1; first < 10000; first++) {
    unsigned n = first, steps = 0;
    while (n != 1) {
      if (n & 1) n = 3 * n + 1;
      else n = n / 2;
      steps++;
    }
    if (steps > longest) {
      longest = steps;
      best = first;
    }
  }
  print_number(best);
  print(" takes ");
  print_number(longest);
  print(" steps.\n");
  return 0;
}
