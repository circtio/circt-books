#include "tools.h"
#include "control.h"

#define PAUSE 1000

struct program {
  unsigned kept[32];                   // the pc, and then x1 to x31
  unsigned stack[256];
};
struct program programs[3];
int turns = 0;

// Who has which turn? Program 0 has two of them.
const int plan[4] = {0, 1, 0, 2};

void called(void);
void go_on(unsigned *kept);

// The timer has called. Whose turn is it now?
unsigned *choose(void) {
  ALARM += PAUSE;
  turns++;
  if (turns == 16) *(volatile unsigned *)0x100000 = 0;
  return programs[plan[turns % 4]].kept;
}

void a_program(void) {
  for (;;) {
    put('a');
    for (volatile int i = 0; i < 50; i++) {}
  }
}

void another(void) {
  for (int n = 0;; n++) {
    put('0' + n % 10);
    for (volatile int i = 0; i < 50; i++) {}
  }
}

void a_third(void) {
  for (;;) {
    put('*');
    for (volatile int i = 0; i < 50; i++) {}
  }
}

void prepare(struct program *program, void (*start)(void)) {
  program->kept[0] = (unsigned)start;
  program->kept[2] = (unsigned)(program->stack + 256);
}

int main(void) {
  prepare(&programs[0], a_program);
  prepare(&programs[1], another);
  prepare(&programs[2], a_third);
  WRITE(mtvec, called);
  ALARM_HIGH = 0;
  ALARM = TIME + PAUSE;
  SET(mie, 0x80);
  SET(mstatus, 0x1880);                // mret will go on with interrupts
  go_on(programs[0].kept);
  return 0;                            // nobody ever gets here
}
