require_relative '32_chart'

# Take some bits of a number and put each at a new place:
# [from, how many, to]
def place(half, *moves) = moves.sum { |from, bits, to| half[from, bits] << to }

# A short instruction, written as the long one that means the same.
# 0 isn't an instruction in either form.
def long(h)
  rd, rs2 = h[7, 5], h[2, 5]
  a, b = h[7, 3] + 8, h[2, 3] + 8           # only x8 to x15
  small = place(h, [2, 5, 0], [12, 1, 5])
  small -= 64 if h[12] == 1
  word_at = place(h, [6, 1, 2], [10, 3, 3], [5, 1, 6])
  case [h[0, 2], h[13, 3]]
  when [0, 0]
    n = place(h, [6, 1, 2], [5, 1, 3], [11, 2, 4], [7, 4, 6])
    n == 0 ? 0 : encode('addi', b, 2, n)
  when [0, 2] then encode('lw', b, a, word_at)
  when [0, 6] then encode('sw', b, a, word_at)
  when [1, 0] then encode('addi', rd, rd, small)
  when [1, 1] then encode('jal', 1, far(h))
  when [1, 2] then encode('addi', rd, 0, small)
  when [1, 3]
    n = place(h, [6, 1, 4], [2, 1, 5], [5, 1, 6], [3, 2, 7]) - (h[12] << 9)
    next_to = rd == 2 ? encode('addi', 2, 2, n) : encode('lui', rd, small)
    small == 0 ? 0 : next_to
  when [1, 4] then sums(h, a, b, small)
  when [1, 5] then encode('jal', 0, far(h))
  when [1, 6] then encode('beq', a, 0, near(h))
  when [1, 7] then encode('bne', a, 0, near(h))
  when [2, 0] then h[12] == 1 ? 0 : encode('slli', rd, rd, rs2)
  when [2, 2]
    n = place(h, [4, 3, 2], [12, 1, 5], [2, 2, 6])
    rd == 0 ? 0 : encode('lw', rd, 2, n)
  when [2, 4] then moves(h, rd, rs2)
  when [2, 6] then encode('sw', rs2, 2, place(h, [9, 4, 2], [7, 2, 6]))
  else 0
  end
end

def sums(h, a, b, small)
  case h[10, 2]
  when 0 then h[12] == 1 ? 0 : encode('srli', a, a, h[2, 5])
  when 1 then h[12] == 1 ? 0 : encode('srai', a, a, h[2, 5])
  when 2 then encode('andi', a, a, small)
  else h[12] == 1 ? 0 : encode(%w[sub xor or and][h[5, 2]], a, a, b)
  end
end

def moves(h, rd, rs2)
  return encode('add', rd, h[12] == 1 ? rd : 0, rs2) if rs2 != 0
  return 0x0010_0073 if rd == 0 && h[12] == 1      # ebreak
  return 0 if rd == 0

  encode('jalr', h[12], rd, 0)
end

# The distances of jumps and of branches
def far(h)
  place(h, [3, 3, 1], [11, 1, 4], [2, 1, 5], [7, 1, 6], [6, 1, 7],
        [9, 2, 8], [8, 1, 10]) - (h[12] << 11)
end

def near(h)
  place(h, [3, 2, 1], [10, 2, 3], [2, 1, 5], [5, 2, 6]) - (h[12] << 8)
end
