#include "tools.h"
#include "control.h"
#include "calls.h"
#include "pages.h"

struct program {
  unsigned kept[32];
  unsigned *root;
  int runs;
};
struct program programs[2];
int running;

extern char user_code[], user_data[];
void called(void);
void go_on(unsigned *kept);

// ---- One program. It's going to run twice.

#define FOR_USER_CODE __attribute__((section(".user_code"), noinline))
#define FOR_USER_DATA __attribute__((section(".user_data")))
FOR_USER_DATA volatile unsigned number = 0;

FOR_USER_CODE void user_number(unsigned n) {
  if (n >= 10) user_number(n / 10);
  ask(PUT, '0' + n % 10);
}

FOR_USER_CODE void user_program(unsigned step) {
  while (number < 5 * step) {
    number = number + step;
    user_number(number);
    ask(PUT, ' ');
    for (volatile int wait = 0; wait < 700; wait++) {}
  }
  ask(PUT, '\n');
  ask(PUT, '@');
  user_number((unsigned)&number);
  ask(STOP, 0);
}

// ---- The kernel

unsigned *next(void) {
  int other = 1 - running;
  if (programs[other].runs) running = other;
  if (!programs[running].runs) {
    print("\nNobody's left.\n");
    *(volatile unsigned *)0x100000 = 0;
    for (;;) {}
  }
  use(programs[running].root);
  return programs[running].kept;
}

unsigned *choose(unsigned *kept) {
  unsigned cause = READ(scause);
  if (cause == 0x80000001) {
    CLEAR(sip, 2);
    return next();
  }
  if (cause == 8 && kept[17] == PUT) {
    kept[0] += 4;
    put(kept[10]);
    return kept;
  }
  if (cause != 8) {
    print("\ncause ");
    print_number(cause);
    print(", address ");
    print_hex(READ(stval));
  }
  programs[running].runs = 0;
  return next();
}

#define PROGRAM 0x10000                // where each program thinks it is

void prepare(struct program *program, unsigned step) {
  unsigned *root = new_page();
  // The kernel sees the memory and the devices where they really are.
  root[0x80000000 >> 22] = (0x80000000 >> 12) << 10 | A | D | R | W | X | V;
  root[0x10000000 >> 22] = (0x10000000 >> 12) << 10 | A | D | R | W | V;
  map(root, 0x100000, 0x100000, R | W);

  // The code is there once, for both. The numbers are there twice.
  unsigned *data = new_page();
  unsigned *from = (unsigned *)user_data;
  for (int i = 0; i < PAGE / 4; i++) data[i] = from[i];
  map(root, PROGRAM, (unsigned)user_code, U | R | X);
  map(root, PROGRAM + PAGE, (unsigned)data, U | R | W);
  map(root, PROGRAM + 2 * PAGE, (unsigned)new_page(), U | R | W);

  program->root = root;
  program->kept[0] = PROGRAM + ((char *)user_program - user_code);
  program->kept[2] = PROGRAM + 3 * PAGE;
  program->kept[10] = step;
  program->runs = 1;
}

int main(void) {
  prepare(&programs[0], 1);
  prepare(&programs[1], 100);
  WRITE(stvec, called);
  WRITE(sie, 2);
  WRITE(sstatus, 0x20);
  use(programs[0].root);
  go_on(programs[0].kept);
  return 0;
}
