// Our first processor can't multiply or divide. If a program does it all
// the same, the compiler calls these functions. They have to have these names.
unsigned __mulsi3(unsigned a, unsigned b) {
  unsigned sum = 0;
  while (b != 0) {
    if (b & 1) sum = sum + a;
    a = a << 1;
    b = b >> 1;
  }
  return sum;
}

unsigned __udivsi3(unsigned a, unsigned b) {
  unsigned result = 0;
  unsigned rest = 0;
  for (int i = 31; i >= 0; i--) {
    rest = (rest << 1) | ((a >> i) & 1);
    result = result << 1;
    if (rest >= b) {
      rest = rest - b;
      result = result | 1;
    }
  }
  return result;
}

unsigned __umodsi3(unsigned a, unsigned b) { return a - __udivsi3(a, b) * b; }
