#include "tools.h"
#include "control.h"

#define PAUSE 2000
volatile int calls = 0;

// The compiler puts every register back before it leaves with mret.
__attribute__((interrupt("machine"))) void called(void) {
  ALARM += PAUSE;
  calls++;
  put('.');
}

int main(void) {
  WRITE(mtvec, called);
  ALARM_HIGH = 0;
  ALARM = TIME + PAUSE;
  SET(mie, 0x80);                      // the timer may interrupt
  SET(mstatus, 0x08);                  // interrupts may come at all

  // This part doesn't know anything about the time.
  int primes = 0;
  for (int n = 2; n < 500; n++) {
    int m = 2;
    while (n % m != 0) m++;
    if (m == n) {
      primes++;
      if (primes % 10 == 0) print_number(primes);
    }
  }
  CLEAR(mstatus, 0x08);
  print("\nprimes: ");
  print_number(primes);
  print(", calls: ");
  print_number(calls);
  put('\n');
  return 0;
}
