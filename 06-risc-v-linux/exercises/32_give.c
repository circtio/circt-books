#include "tools.h"
#include "control.h"
#include "calls.h"

// Two programs count in the same box. Whoever finds the lock taken ends
// its turn.
#define GIVE_UP 4
struct program {
  unsigned kept[32];
  int runs;
  unsigned stack[256];
};
struct program programs[2];
int running;
volatile unsigned box, taken;

void called(void);
void go_on(unsigned *kept);

unsigned *choose(unsigned *kept) {
  if (READ(scause) == 0x80000001) CLEAR(sip, 2);
  else if (kept[17] == GIVE_UP) kept[0] += 4;
  else programs[running].runs = 0;
  if (programs[1 - running].runs) running = 1 - running;
  if (!programs[running].runs) {
    print_number(box);
    put('\n');
    *(volatile unsigned *)0x100000 = 0;
    for (;;) {}
  }
  return programs[running].kept;
}

#define TIMES 20000

void simple(void) {
  for (int i = 0; i < TIMES; i++) box = box + 1;
  ask(STOP, 0);
}

void at_once(void) {
  for (int i = 0; i < TIMES; i++) {
    __asm__ volatile("amoadd.w zero, %0, (%1)" : : "r"(1), "r"(&box) : "memory");
  }
  ask(STOP, 0);
}

unsigned swap(volatile unsigned *where, unsigned new) {
  unsigned old;
  __asm__ volatile("amoswap.w %0, %1, (%2)" : "=r"(old) : "r"(new), "r"(where) : "memory");
  return old;
}

void with_a_lock(void) {
  for (int i = 0; i < TIMES; i++) {
    while (swap(&taken, 1) != 0) ask(GIVE_UP, 0);
    box = box + 1;                     // now nobody else is in here
    swap(&taken, 0);
  }
  ask(STOP, 0);
}

int main(void) {
  void (*way)(void) = with_a_lock;
  for (int i = 0; i < 2; i++) {
    programs[i].kept[0] = (unsigned)way;
    programs[i].kept[2] = (unsigned)(programs[i].stack + 256);
    programs[i].runs = 1;
  }
  WRITE(stvec, called);
  WRITE(sie, 2);
  WRITE(sstatus, 0x20);
  go_on(programs[0].kept);
  return 0;
}
