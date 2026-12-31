#include "tools.h"
#include "control.h"
#include "calls.h"

#define LIST 512
#define PLIC(at) (*(volatile unsigned *)(0x0c000000 + (at)))
#define SERIAL 10                      // its number at the PLIC
#define DATA (*(volatile unsigned char *)0x10000000)
#define ALLOW (*(volatile unsigned char *)0x10000001)
#define REASON (*(volatile unsigned char *)0x10000002)
#define STATE (*(volatile unsigned char *)0x10000005)

struct program {
  unsigned kept[32];
  unsigned stack[256];
};
struct program programs[2];
int running;
volatile unsigned work = 0;

void called(void);
void go_on(unsigned *kept);

int finished = 0;                      // has the first one said all it wanted to?

unsigned *next(void) {
  running = finished ? 1 : 1 - running;
  return programs[running].kept;
}

// What the programs have printed and the port hasn't got yet
char list[LIST];
unsigned first = 0, behind = 0;

// If the port's queue is empty, there's room for sixteen letters.
void feed(void) {
  if ((STATE & 0x20) == 0) return;
  for (int i = 0; i < 16 && first != behind; i++) DATA = list[first++ % LIST];
}

void the_end(void) {
  print("the other one counted to ");
  print_number(work);
  put('\n');
  *(volatile unsigned *)0x100000 = 0;
  for (;;) {}
}

void port_is_empty(void) {
  unsigned who = PLIC(0x201004);
  if (who == SERIAL) {
    (void)REASON;                      // reading it answers the call
    if (finished && first == behind) the_end();
    feed();
  }
  if (who != 0) PLIC(0x201004) = who;
}

void print_later(char letter) {
  while (behind - first == LIST) feed();
  list[behind++ % LIST] = letter;
  feed();
}

unsigned *choose(unsigned *kept) {
  unsigned cause = READ(scause);
  if (cause == 0x80000009) {
    port_is_empty();
    return kept;
  }
  if (cause == 0x80000001) {
    CLEAR(sip, 2);
    return next();
  }
  kept[0] += 4;
  if (kept[17] == PUT && LATER) print_later(kept[10]);
  if (kept[17] == PUT && !LATER) put(kept[10]);
  if (kept[17] == STOP) {
    finished = 1;
    if (first == behind) the_end();
    return next();
  }
  return kept;
}

// ---- Two programs. One prints a lot, the other one is busy.

void talker(void) {
  for (int i = 0; i < 400; i++) {
    ask(PUT, 'a' + i % 26);
    if (i % 50 == 49) ask(PUT, '\n');
  }
  ask(STOP, 0);
}

void worker(void) {
  for (;;) work = work + 1;
}

void prepare(int which, void (*start)(void)) {
  programs[which].kept[0] = (unsigned)start;
  programs[which].kept[2] = (unsigned)(programs[which].stack + 256);
}

int main(void) {
  prepare(0, talker);
  prepare(1, worker);
  PLIC(4 * SERIAL) = 1;                // how urgent it is
  PLIC(0x2080) = 1 << SERIAL;          // S wants to hear of it
  PLIC(0x201000) = 0;                  // even if it isn't urgent
  ALLOW = LATER ? 2 : 0;               // the port calls when it has nothing left
  WRITE(stvec, called);
  WRITE(sie, 0x202);
  WRITE(sstatus, 0x20);
  go_on(programs[0].kept);
  return 0;
}
