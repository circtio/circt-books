#include "tools.h"
#include "control.h"
#include "calls.h"

struct program {
  unsigned kept[32];                   // the pc, and then x1 to x31
  int runs;
  unsigned stack[256];
};
struct program programs[3];
int running;
unsigned ticks = 0;

void called(void);
void go_on(unsigned *kept);

// The next program that still runs
unsigned *next(void) {
  for (int i = 1; i <= 3; i++) {
    int which = (running + i) % 3;
    if (programs[which].runs) {
      running = which;
      return programs[which].kept;
    }
  }
  print("Nobody's left.\n");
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
    return kept;
  }
  print("\ncause ");
  print_number(cause);
  print(" at ");
  print_hex(kept[0]);
  put('\n');
  return stop(" did something it may not do");
}

// ---- Three programs. They can only ask.

void letters(void) {
  for (int i = 0; i < 60; i++) {
    ask(PUT, 'a' + i % 26);
    for (volatile int wait = 0; wait < 50; wait++) {}
  }
  ask(STOP, 0);
}

void digits(void) {
  while (ask(TICKS, 0) < 12) {
    ask(PUT, '0' + ask(TICKS, 0) % 10);
    for (volatile int wait = 0; wait < 100; wait++) {}
  }
  ask(STOP, 0);
}

void rude(void) {
  for (int i = 0; i < 10; i++) {
    ask(PUT, '!');
    for (volatile int wait = 0; wait < 100; wait++) {}
  }
  CLEAR(sstatus, 2);                   // no interrupts any more: all mine!
  for (;;) ask(PUT, '!');
}

void prepare(int which, void (*start)(void)) {
  programs[which].kept[0] = (unsigned)start;
  programs[which].kept[2] = (unsigned)(programs[which].stack + 256);
  programs[which].runs = 1;
}

int main(void) {
  prepare(0, letters);
  prepare(1, digits);
  prepare(2, rude);
  WRITE(stvec, called);
  WRITE(sie, 2);
  WRITE(sstatus, 0x20);                // sret goes to U, with interrupts
  go_on(programs[0].kept);
  return 0;
}
