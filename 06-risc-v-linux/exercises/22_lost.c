#include "tools.h"
#define DATA (*(volatile unsigned char *)0x10000000)

// Print without asking if there's room.
int main(void) {
  for (int line = 0; line < 4; line++) {
    for (char letter = 'a'; letter <= 'z'; letter++) DATA = letter;
    DATA = '\n';
  }
  for (int i = 0; i < 5000; i++) __asm__ volatile("nop");
  return 0;
}
