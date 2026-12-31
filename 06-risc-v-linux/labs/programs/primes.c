#include "tools.h"

#define LIMIT 2000
char crossed[LIMIT];

int main(void) {
  int count = 0;
  for (int n = 2; n < LIMIT; n++) {
    if (crossed[n]) continue;
    count++;
    for (int m = n + n; m < LIMIT; m += n) crossed[m] = 1;
  }
  print_number(count);
  print(" primes below ");
  print_number(LIMIT);
  put('\n');
  return 0;
}
