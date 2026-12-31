#include "tools.h"

#define SIZE 16
int a[SIZE][SIZE], b[SIZE][SIZE], c[SIZE][SIZE];

int main(void) {
  for (int row = 0; row < SIZE; row++)
    for (int column = 0; column < SIZE; column++) {
      a[row][column] = row + column;
      b[row][column] = row + 3 * column;
    }
  for (int row = 0; row < SIZE; row++)
    for (int column = 0; column < SIZE; column++) {
      int sum = 0;
      for (int i = 0; i < SIZE; i++) sum += a[row][i] * b[i][column];
      c[row][column] = sum;
    }
  int diagonal = 0;
  for (int i = 0; i < SIZE; i++) diagonal += c[i][i];
  print_number(diagonal);
  put('\n');
  return 0;
}
