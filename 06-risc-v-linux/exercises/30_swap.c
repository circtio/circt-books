#include "tools.h"
#include "control.h"
#include "calls.h"
#include "pages.h"

#define FOR_USER_CODE __attribute__((section(".user_code"), noinline))

unsigned kept[32];
unsigned *root;
unsigned given = 0;
extern char user_code[];
void called(void);
void go_on(unsigned *kept);

#define PROGRAM 0x10000
#define BIG 0x40000000                 // here begins the room for numbers
#define BIG_END 0x42000000             // 32 MB, more than anybody needs
#define STACK_END 0x80000000

// ---- The program uses its memory as if all of it were there.

FOR_USER_CODE unsigned deep(unsigned n) {
  volatile unsigned here[64];
  if (n == 0) return 0;
  here[n % 64] = n;
  unsigned rest = deep(n - 1);
  return here[n % 64] + rest;
}

FOR_USER_CODE void user_program(void) {
  volatile unsigned *big = (volatile unsigned *)BIG;
  unsigned sum = 0;
  for (unsigned i = 0; i < 0x800000; i += 0x40000) big[i] = i;
  for (unsigned i = 0; i < 0x800000; i += 0x40000) sum += big[i];
  ask(PUT, sum == 0x7c00000 ? '+' : '-');
  ask(PUT, deep(100) == 5050 ? '+' : '-');
  *(volatile unsigned *)0 = 1;         // and here's a mistake
  ask(PUT, '?');
}

// ---- The kernel has only 20 frames for all this. If they're used up, it
// takes the one away that was given first, but passes over those that
// have been used since it looked the last time.

#define FRAMES 20
#define PLACES 256
unsigned frames[FRAMES], who[FRAMES];  // where it is, and for which address
unsigned hand = 0;
unsigned kept_for[PLACES];             // what's in our "disk"?
unsigned out = 0, back = 0, places = 0;
#define DISK_AT 0x80200000

static unsigned *entry(unsigned address) {
  unsigned *table = (unsigned *)((root[address >> 22] >> 10) << 12);
  return &table[(address >> 12) & 1023];
}

static void copy(unsigned to, unsigned from) {
  for (int i = 0; i < PAGE; i += 4) *(unsigned *)(to + i) = *(unsigned *)(from + i);
}

// Where on the disk is this page? If it has never been there, make room.
static unsigned place(unsigned address, int make) {
  for (unsigned i = 0; i < places; i++) {
    if (kept_for[i] == address) return DISK_AT + i * PAGE;
  }
  if (!make) return 0;
  kept_for[places] = address;
  return DISK_AT + places++ * PAGE;
}

static unsigned a_frame(unsigned address) {
  unsigned which;
  if (given < FRAMES) {
    which = given;
    frames[which] = (unsigned)new_page();
  } else {
    while (*entry(who[hand]) & A) {
      *entry(who[hand]) &= ~A;         // used: look again next time
      hand = (hand + 1) % FRAMES;
    }
    which = hand;
    hand = (hand + 1) % FRAMES;
    copy(place(who[which], 1), frames[which]);
    *entry(who[which]) = 0;
    out++;
  }
  who[which] = address;
  unsigned old = place(address, 0);
  if (old != 0) {
    copy(frames[which], old);
    back++;
  } else {
    for (int i = 0; i < PAGE; i += 4) *(unsigned *)(frames[which] + i) = 0;
  }
  given++;
  return frames[which];
}

unsigned *choose(unsigned *kept) {
  unsigned cause = READ(scause);
  unsigned address = READ(stval);
  if (cause == 8) {
    kept[0] += 4;
    if (kept[17] == PUT) put(kept[10]);
    return kept;
  }
  int is_big = address >= BIG && address < BIG_END;
  int is_stack = address >= STACK_END - 0x100000 && address < STACK_END;
  if ((cause == 13 || cause == 15) && (is_big || is_stack)) {
    address = address / PAGE * PAGE;
    map(root, address, a_frame(address), U | R | W);
    __asm__ volatile("sfence.vma");
    return kept;                       // the same instruction once more
  }
  print("\ncause ");
  print_number(cause);
  print(" at ");
  print_hex(kept[0]);
  print(", address ");
  print_hex(address);
  print("\npages given: ");
  print_number(given);
  print(", taken away: ");
  print_number(out);
  print(", brought back: ");
  print_number(back);
  put('\n');
  *(volatile unsigned *)0x100000 = 0;
  for (;;) {}
}

int main(void) {
  root = new_page();
  root[0x80000000 >> 22] = (0x80000000 >> 12) << 10 | A | D | R | W | X | V;
  root[0x10000000 >> 22] = (0x10000000 >> 12) << 10 | A | D | R | W | V;
  map(root, 0x100000, 0x100000, R | W);
  map(root, PROGRAM, (unsigned)user_code, U | R | X);
  kept[0] = PROGRAM + ((char *)user_program - user_code);
  kept[2] = STACK_END;
  WRITE(stvec, called);
  WRITE(sstatus, 0);
  use(root);
  go_on(kept);
  return 0;
}
