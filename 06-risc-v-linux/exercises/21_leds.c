#include "tools.h"

#define LAMPS (*(volatile unsigned char *)0x10002000)
#define LONG 200

static void wait(int rounds) {
  while (rounds > 0) {
    __asm__ volatile("nop");
    rounds--;
  }
}

int main(void) {
  for (int times = 0; times < 2; times++) {
    for (int i = 0; i < 7; i++) {
      LAMPS = 1 << i;
      wait(LONG);
    }
    for (int i = 7; i > 0; i--) {
      LAMPS = 1 << i;
      wait(LONG);
    }
  }
  return 0;
}
