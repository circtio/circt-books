#include "tools.h"

// Which words come how often? The words are made up, the program isn't.
#define PLACES 256
struct word {
  struct word *next;
  unsigned count;
  char letters[8];
};
struct word *places[PLACES];
struct word words[600];
int used = 0;

unsigned dice = 1;
unsigned roll(unsigned sides) {
  dice = dice * 1103515245 + 12345;
  return (dice >> 16) % sides;
}

int same(const char *a, const char *b) {
  while (*a == *b && *a != 0) a++, b++;
  return *a == *b;
}

void count(const char *letters) {
  unsigned place = 0;
  for (int i = 0; letters[i] != 0; i++) place = place * 31 + letters[i];
  place %= PLACES;
  for (struct word *w = places[place]; w != 0; w = w->next) {
    if (same(w->letters, letters)) {
      w->count++;
      return;
    }
  }
  struct word *w = &words[used++];
  for (int i = 0; i < 8; i++) w->letters[i] = letters[i];
  w->count = 1;
  w->next = places[place];
  places[place] = w;
}

int main(void) {
  for (int n = 0; n < 4000; n++) {
    char letters[8] = {0};
    unsigned length = 1 + roll(3);
    for (unsigned i = 0; i < length; i++) letters[i] = 'a' + roll(8);
    count(letters);
  }
  unsigned most = 0;
  for (int i = 0; i < used; i++) if (words[i].count > words[most].count) most = i;
  print_number(used);
  print(" words, most often ");
  print(words[most].letters);
  put('\n');
  return 0;
}
