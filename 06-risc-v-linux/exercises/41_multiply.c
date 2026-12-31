#include "tools.h"
#include "control.h"

#define TIMES 200
#define STOP (*(volatile unsigned *)0x100000)
unsigned kept[32], pretended = 0;
void called(void);
void go_on(unsigned *kept);

__attribute__((noinline)) static unsigned multiply(unsigned a, unsigned b) {
  unsigned sum = 0;
  while (b != 0) {
    if (b & 1) sum += a;
    a <<= 1;
    b >>= 1;
  }
  return sum;
}

// ---- In M: do the multiplication by adding.
unsigned *choose(unsigned *x) {
  unsigned word = *(unsigned *)x[0];
  if (READ(mcause) != 2 || (word & 0xfe00707f) != 0x02000033) {
    print("I don't know this one.\n");
    STOP = 0;
  }
  unsigned a = x[(word >> 15) & 31], b = x[(word >> 20) & 31];
  if (((word >> 15) & 31) == 0) a = 0;       // the place of x0 has the pc
  if (((word >> 20) & 31) == 0) b = 0;
  if ((word >> 7) & 31) x[(word >> 7) & 31] = multiply(a, b);
  x[0] += 4;
  pretended++;
  return x;
}

// ---- A program that multiplies
volatile unsigned factor = 1234;

void a_program(void) {
  unsigned sum = 0;
  for (unsigned i = 0; i < TIMES; i++) {
    unsigned product;
#ifdef SUBROUTINE
    product = multiply(i, factor);
#else
    __asm__ volatile("mul %0, %1, %2" : "=r"(product) : "r"(i), "r"(factor));
#endif
    sum += product;
  }
  print_hex(sum);
  print(", pretended: ");
  print_hex(pretended);
  STOP = 0;
  for (;;) {}
}

unsigned stack[256];

int main(void) {
  WRITE(mtvec, called);
  WRITE(mstatus, 0x1800);
  kept[0] = (unsigned)a_program;
  kept[2] = (unsigned)(stack + 256);
  go_on(kept);
  return 0;
}
