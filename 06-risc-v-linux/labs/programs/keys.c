#include "tools.h"
#include "control.h"
#include "calls.h"

#define GET 4
#define PLIC(at) (*(volatile unsigned *)(0x0c000000 + (at)))
#define SERIAL 10                      // its number at the PLIC
#define DATA (*(volatile unsigned char *)0x10000000)
#define ALLOW (*(volatile unsigned char *)0x10000001)
#define STATE (*(volatile unsigned char *)0x10000005)

struct program {
  unsigned kept[32];
  int waits;                           // it can't go on before a key comes
  unsigned stack[256];
};
struct program programs[2];
int running;
char letters[16];
int came = 0, taken = 0;

void called(void);
void go_on(unsigned *kept);

unsigned *next(void) {
  for (int i = 1; i <= 2; i++) {
    int which = (running + i) % 2;
    if (!programs[which].waits) {
      running = which;
      return programs[which].kept;
    }
  }
  for (;;) {}                          // can't happen: one never waits
}

// A letter has come. Does anybody wait for one?
void letter_came(void) {
  unsigned who = PLIC(0x201004);       // "I'll take it"
  if (who == SERIAL) {
    while (STATE & 1) letters[came++ % 16] = DATA;
  }
  if (who != 0) PLIC(0x201004) = who;  // "it's done"
  for (int i = 0; i < 2; i++) {
    if (programs[i].waits && taken != came) {
      programs[i].kept[10] = letters[taken++ % 16];
      programs[i].waits = 0;
    }
  }
}

unsigned *choose(unsigned *kept) {
  unsigned cause = READ(scause);
  if (cause == 0x80000009) {
    letter_came();
    return next();
  }
  if (cause == 0x80000001) {
    CLEAR(sip, 2);
    return next();
  }
  kept[0] += 4;
  if (kept[17] == PUT) put(kept[10]);
  if (kept[17] == GET) {
    if (taken == came) {
      programs[running].waits = 1;
      return next();
    }
    kept[10] = letters[taken++ % 16];
  }
  if (kept[17] == STOP) {
    *(volatile unsigned *)0x100000 = 0;
    for (;;) {}
  }
  return kept;
}

// ---- Two programs. One waits for keys, the other one is busy.

volatile unsigned work = 0;

void listener(void) {
  for (;;) {
    unsigned letter = ask(GET, 0);
    if (letter == 'q') break;
    ask(PUT, '<');
    ask(PUT, letter);
    unsigned n = work;
    for (unsigned size = 100000; size > 0; size /= 10) ask(PUT, '0' + n / size % 10);
    ask(PUT, '>');
    ask(PUT, '\n');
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
  prepare(0, listener);
  prepare(1, worker);
  PLIC(4 * SERIAL) = 1;                // how urgent it is
  PLIC(0x2080) = 1 << SERIAL;          // S wants to hear of it
  PLIC(0x201000) = 0;                  // even if it isn't urgent
  ALLOW = 1;                           // the port calls when a letter comes
  WRITE(stvec, called);
  WRITE(sie, 0x202);
  WRITE(sstatus, 0x20);
  go_on(programs[0].kept);
  return 0;
}
