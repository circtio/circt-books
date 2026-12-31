#include "tools.h"

// Read a line, and write it back to front.
int main(void) {
  char line[80];
  int length = 0;
  print("Type something: ");
  for (;;) {
    char letter = get();
    put(letter);
    if (letter == '\n') break;
    if (length < 80) line[length++] = letter;
  }
  while (length > 0) put(line[--length]);
  put('\n');
  return 0;
}
