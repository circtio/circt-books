// The registers of the serial port. They have one byte each.
#define DATA (*(volatile unsigned char *)0x10000000)
#define STATE (*(volatile unsigned char *)0x10000005)
#define SOMETHING_CAME 0x01
#define QUEUE_EMPTY 0x20

void put(char letter) {
  while ((STATE & QUEUE_EMPTY) == 0) {}
  DATA = letter;
}

char get(void) {
  while ((STATE & SOMETHING_CAME) == 0) {}
  return DATA;
}
