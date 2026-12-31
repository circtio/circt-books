#include "tools.h"

#define DISK(at) (*(volatile unsigned *)(0x10001000 + (at)))
#define SECTOR 512
// Everything before this is really done before anything after it. It also
// tells the compiler that somebody else may have changed the memory.
#define FENCE __asm__ volatile("fence" : : : "memory")

// One line in the table of the pieces
struct piece {
  unsigned address, address_high, length;
  unsigned short flags, next;
};
#define GOES_ON 1                      // there's another piece after this one
#define FOR_THE_DISK_TO_WRITE 2

// The three tables, where the disk expects them
struct tables {
  struct piece pieces[8];
  unsigned short nothing, orders;      // how many orders have there been?
  unsigned short order[8];
  char gap[4096 - 128 - 20];
  volatile unsigned short nothing2, done;
  struct { unsigned which, length; } list[8];  // which orders are done?
};
__attribute__((aligned(4096))) struct tables tables;

volatile unsigned char state;

// Put an order for one sector into three of the pieces, but don't ring.
struct { unsigned writes, zero, sector, sector_high; } heads[2];

void order(int which, unsigned sector, unsigned *data) {
  struct piece *p = &tables.pieces[3 * which];
  heads[which].writes = 0;
  heads[which].sector = sector;
  p[0] = (struct piece){(unsigned)&heads[which], 0, 16, GOES_ON, 3 * which + 1};
  p[1] = (struct piece){(unsigned)data, 0, SECTOR, GOES_ON | FOR_THE_DISK_TO_WRITE, 3 * which + 2};
  p[2] = (struct piece){(unsigned)&state, 0, 1, FOR_THE_DISK_TO_WRITE, 0};
  tables.order[tables.orders % 8] = 3 * which;
  FENCE;
  tables.orders++;
}

unsigned one[SECTOR / 4], two[SECTOR / 4];

int main(void) {
  DISK(0x70) = 0;
  DISK(0x28) = 4096;
  DISK(0x40) = (unsigned)&tables >> 12;
  DISK(0x70) = 7;
  order(1, 2, two);
  order(0, 1, one);
  FENCE;
  DISK(0x50) = 0;                      // ring once
  while (tables.done != 2) {}
  FENCE;
  for (int i = 0; i < 2; i++) {
    print("done: the order that begins with piece ");
    print_number(tables.list[i].which);
    put('\n');
  }
  print((char *)one);
  print((char *)two);
  return 0;
}
