#include "tools.h"
#include "control.h"

#define LINUX 0x80400000
#define TREE 0x81f00000

// What a system can ask us for. The numbers are fixed in a document that
// is called SBI. a7 says which part of it is meant, and a6 which function.
enum { BASE = 0x10, TIMER = 0x54494d45, FENCES = 0x52464e43, RESET = 0x53525354,
       OLD_TIMER = 0, OLD_PUT = 1, OLD_GET = 2, OLD_OFF = 8 };
#define NOT_THERE -2

static void set_alarm(unsigned low, unsigned high) {
  ALARM_HIGH = 0xffffffff;             // so that it can't ring in between
  ALARM = low;
  ALARM_HIGH = high;
  CLEAR(mip, 0x20);
  SET(mie, 0x80);
}

static void off(void) {
  print("\r\nThe firmware says goodbye.\r\n");
  *(volatile unsigned *)0x100000 = 0;
  for (;;) {}
}

static void asked(unsigned *x) {
  unsigned which = x[17], function = x[16], a = x[10], b = x[11];
  x[10] = 0;                           // 0 means that it went well
  x[11] = 0;                           // and this is the answer
  if (which == BASE && function == 0) x[11] = 2;            // our version
  else if (which == BASE && function == 3)                  // do you have ...?
    x[11] = a == BASE || a == TIMER || a == FENCES || a == RESET;
  else if (which == BASE) x[11] = 0;
  else if (which == TIMER || which == OLD_TIMER) set_alarm(a, b);
  else if (which == FENCES) __asm__ volatile("fence.i\n sfence.vma");
  else if (which == OLD_PUT) put(a);
  else if (which == OLD_GET) x[10] = -1;
  else if (which == RESET || which == OLD_OFF) off();
  else x[10] = NOT_THERE;
}

// Give it back to the system, as if we had never been called.
static void pass_on(void) {
  unsigned status = READ(mstatus);
  unsigned from = (status >> 11) & 1, allowed = (status >> 1) & 1;
  WRITE(sepc, READ(mepc));
  WRITE(scause, READ(mcause));
  WRITE(stval, READ(mtval));
  CLEAR(mstatus, 0x1922);              // MPP, SPP, SPIE and SIE
  SET(mstatus, 0x0800 | from << 8 | allowed << 5);
  WRITE(mepc, READ(stvec) & ~3u);
}

// ---- Instructions that our processor doesn't have

// Read and write with the eyes of the program that called: MPRV and MXR
static unsigned look(unsigned at) {
  unsigned value;
  __asm__ volatile("csrs mstatus, %1\n lw %0, 0(%2)\n csrc mstatus, %1"
                   : "=&r"(value) : "r"(0xa0000), "r"(at));
  return value;
}

static void leave(unsigned at, unsigned value) {
  __asm__ volatile("csrs mstatus, %0\n sw %1, 0(%2)\n csrc mstatus, %0"
                   : : "r"(0x20000), "r"(value), "r"(at));
}

// 32 registers of 64 bits, for numbers with a point. We can't calculate
// with them, but programs also like to put them away and fetch them back.
static unsigned with_point[32][2];

// Do such an instruction by hand. The answer is 0 if we don't know it.
static int pretend(unsigned *x) {
  unsigned pc = READ(mepc);
  unsigned word = look(pc & ~3u);
  if (pc & 2) word = word >> 16 | look((pc & ~3u) + 4) << 16;
  unsigned op = word & 127, kind = (word >> 12) & 7;
  unsigned d = (word >> 7) & 31, a = (word >> 15) & 31, b = (word >> 20) & 31;
  if (op == 0x07 && (kind == 2 || kind == 3)) {             // flw, fld
    unsigned at = x[a] + ((int)word >> 20);
    with_point[d][0] = look(at);
    with_point[d][1] = kind == 3 ? look(at + 4) : 0xffffffff;
  } else if (op == 0x27 && (kind == 2 || kind == 3)) {      // fsw, fsd
    unsigned at = x[a] + (((int)word >> 25) << 5) + d;
    leave(at, with_point[b][0]);
    if (kind == 3) leave(at + 4, with_point[b][1]);
  } else if (op == 0x73 && kind != 0 && word >> 20 < 4) {   // their state: 0
    if (d != 0) x[d] = 0;
  } else {
    return 0;
  }
  WRITE(mepc, pc + 4);
  return 1;
}

void handle(unsigned *x) {
  unsigned cause = READ(mcause);
  if (cause == 0x80000007) {           // the alarm: ring for the system
    CLEAR(mie, 0x80);
    SET(mip, 0x20);
  } else if (cause == 9) {
    asked(x);
    WRITE(mepc, READ(mepc) + 4);
  } else if (cause != 2 || !pretend(x)) {
    pass_on();
  }
}

int main(void) {
  print("The firmware is here.\r\n");
  WRITE(medeleg, 0xb1fb);              // S looks after most of what goes wrong,
  WRITE(mideleg, 0x222);               // and after its interrupts.
  WRITE(mcounteren, 7);                // It may read the clocks.
  WRITE(mstatus, 0x0800);
  WRITE(mepc, LINUX);
  // Linux wants to know: which processor am I, and where's the tree?
  register unsigned a0 __asm__("a0") = 0;
  register unsigned a1 __asm__("a1") = TREE;
  __asm__ volatile("mret" : : "r"(a0), "r"(a1));
  return 0;
}
