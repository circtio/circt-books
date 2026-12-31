// What a program can ask the kernel for. The number goes to a7.
#define PUT 1
#define STOP 2
#define TICKS 3

static inline unsigned ask(unsigned what, unsigned value) {
  register unsigned a0 __asm__("a0") = value;
  register unsigned a7 __asm__("a7") = what;
  __asm__ volatile("ecall" : "+r"(a0) : "r"(a7) : "memory");
  return a0;
}
