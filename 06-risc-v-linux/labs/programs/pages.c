#include "pages.h"
#include "control.h"

static unsigned free = 0x80100000;

unsigned *new_page(void) {
  unsigned *page = (unsigned *)free;
  for (int i = 0; i < PAGE / 4; i++) page[i] = 0;
  free += PAGE;
  return page;
}

void map(unsigned *root, unsigned address, unsigned frame, unsigned rights) {
  unsigned *entry = &root[address >> 22];
  if ((*entry & V) == 0) *entry = ((unsigned)new_page() >> 12) << 10 | V;
  unsigned *table = (unsigned *)((*entry >> 10) << 12);
  table[(address >> 12) & 1023] = (frame >> 12) << 10 | rights | V;
}

void use(unsigned *root) {
  WRITE(satp, 0x80000000 | (unsigned)root >> 12);
  __asm__ volatile("sfence.vma");
}
