#include "tools.h"

#define COUNT 500
int numbers[COUNT];

// Put the numbers from low to high in order: smaller ones to the left of
// the middle one, larger ones to the right, and then each side by itself.
void sort(int *list, int low, int high) {
  int left = low, right = high;
  int middle = list[(low + high) / 2];
  while (left <= right) {
    while (list[left] < middle) left++;
    while (list[right] > middle) right--;
    if (left <= right) {
      int keep = list[left];
      list[left++] = list[right];
      list[right--] = keep;
    }
  }
  if (low < right) sort(list, low, right);
  if (left < high) sort(list, left, high);
}

int main(void) {
  unsigned random = 1;
  for (int i = 0; i < COUNT; i++) {
    // As in Volume 1: shift, and mix the bit that falls out back in.
    random = (random >> 1) ^ (random & 1 ? 0xa3000000 : 0);
    numbers[i] = random & 0xffff;
  }
  sort(numbers, 0, COUNT - 1);
  int mistakes = 0;
  for (int i = 1; i < COUNT; i++)
    if (numbers[i - 1] > numbers[i]) mistakes++;
  print_number(numbers[0]);
  put(' ');
  print_number(numbers[COUNT - 1]);
  put(' ');
  print_number(mistakes);
  print(" mistakes\n");
  return 0;
}
