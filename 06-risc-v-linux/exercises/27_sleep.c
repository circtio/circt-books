#include "tools.h"
#include "control.h"
#include "calls.h"
#define SLEEP 4

struct program {
  unsigned kept[32];                   // the pc, and then x1 to x31
  int runs;
  unsigned wakes;                      // not before this tick
  unsigned stack[256];
};
struct program programs[2];
int running;
unsigned ticks = 0, idle = 0;

void called(void);
void go_on(unsigned *kept);

// The next program that's awake. If they all sleep, the kernel waits for
// the timer itself. Its interrupt is enough to end the wfi, even though
// interrupts are switched off in here.
unsigned *next(void) {
  for (;;) {
    int left = 0;
    for (int i = 1; i <= 2; i++) {
      int which = (running + i) % 2;
      if (!programs[which].runs) continue;
      left = 1;
      if ((int)(ticks - programs[which].wakes) >= 0) {
        running = which;
        return programs[which].kept;
      }
    }
    if (!left) break;
    __asm__ volatile("wfi");
    CLEAR(sip, 2);
    ticks++;
    idle++;
  }
  print("Nobody's left. ");
  print_number(idle);
  print(" of ");
  print_number(ticks);
  print(" ticks went by in wfi.\n");
  *(volatile unsigned *)0x100000 = 0;
  for (;;) {}
}

unsigned *stop(const char *why) {
  programs[running].runs = 0;
  print("[program ");
  print_number(running);
  print(why);
  print("]\n");
  return next();
}

// Everything that happens to a program comes through here.
unsigned *choose(unsigned *kept) {
  unsigned cause = READ(scause);
  if (cause == 0x80000001) {           // M has rung: it's time to change
    CLEAR(sip, 2);
    ticks++;
    return next();
  }
  if (cause == 8) {                    // the program asks for something
    kept[0] += 4;
    if (kept[17] == PUT) put(kept[10]);
    if (kept[17] == TICKS) kept[10] = ticks;
    if (kept[17] == STOP) return stop(" is finished");
    if (kept[17] == SLEEP) {
      programs[running].wakes = ticks + kept[10];
      return next();
    }
    return kept;
  }
  print("\ncause ");
  print_number(cause);
  print(" at ");
  print_hex(kept[0]);
  put('\n');
  return stop(" did something it may not do");
}

// ---- Two programs that rest most of the time

void slow(void) {
  for (int i = 0; i < 4; i++) {
    ask(PUT, 'z');
    ask(SLEEP, 6);
  }
  ask(STOP, 0);
}

void slower(void) {
  for (int i = 0; i < 2; i++) {
    ask(PUT, 'Z');
    ask(SLEEP, 10);
  }
  ask(STOP, 0);
}

void prepare(int which, void (*start)(void)) {
  programs[which].kept[0] = (unsigned)start;
  programs[which].kept[2] = (unsigned)(programs[which].stack + 256);
  programs[which].runs = 1;
}

int main(void) {
  prepare(0, slow);
  prepare(1, slower);
  WRITE(stvec, called);
  WRITE(sie, 2);
  WRITE(sstatus, 0x20);                // sret goes to U, with interrupts
  go_on(programs[0].kept);
  return 0;
}
