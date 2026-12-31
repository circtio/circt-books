#define PAGE 4096
#define V 0x01
#define R 0x02
#define W 0x04
#define X 0x08
#define U 0x10
#define A 0x40
#define D 0x80

// Hand out a page of the memory that nobody has used yet, full of zeros.
unsigned *new_page(void);
// Write into the table: this address leads to that frame.
void map(unsigned *root, unsigned address, unsigned frame, unsigned rights);
// From now on, this table counts.
void use(unsigned *root);
