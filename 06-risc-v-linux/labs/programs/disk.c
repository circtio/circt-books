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

struct { unsigned writes, zero, sector, sector_high; } head;
volatile unsigned char state;

// Three pieces make an order: what to do, the data, and a byte for the answer.
void disk(unsigned writes, unsigned sector, unsigned *data) {
  head.writes = writes;
  head.sector = sector;
  state = 0xff;
  tables.pieces[0] = (struct piece){(unsigned)&head, 0, 16, GOES_ON, 1};
  tables.pieces[1] = (struct piece){(unsigned)data, 0, SECTOR,
                                    GOES_ON | (writes ? 0 : FOR_THE_DISK_TO_WRITE), 2};
  tables.pieces[2] = (struct piece){(unsigned)&state, 0, 1, FOR_THE_DISK_TO_WRITE, 0};
  tables.order[tables.orders % 8] = 0;
  FENCE;
  tables.orders++;
  DISK(0x50) = 0;                      // "there's something for you"
  while (tables.done != tables.orders) {}
  FENCE;
}

unsigned page[SECTOR / 4], other[SECTOR / 4];

int main(void) {
  DISK(0x70) = 0;
  DISK(0x28) = 4096;
  DISK(0x40) = (unsigned)&tables >> 12;
  DISK(0x70) = 7;
  disk(0, 1, page);
  print((char *)page);
  for (int i = 0; i < SECTOR / 4; i++) page[i] = i * i;
  disk(1, 9, page);
  disk(0, 9, other);
  int wrong = 0;
  for (int i = 0; i < SECTOR / 4; i++) wrong += other[i] != i * i;
  print_number(wrong);
  print(" words are wrong\n");
  return 0;
}
