# The instructions: which shape, which code, and the numbers that tell
# them apart. The third and the fourth column are explained in Chapter 3.
CHART = {
  # Two registers and a place for the result
  'add'   => [:r, 0x33, 0, 0x00], 'sub'  => [:r, 0x33, 0, 0x20],
  'sll'   => [:r, 0x33, 1, 0x00], 'slt'  => [:r, 0x33, 2, 0x00],
  'sltu'  => [:r, 0x33, 3, 0x00], 'xor'  => [:r, 0x33, 4, 0x00],
  'srl'   => [:r, 0x33, 5, 0x00], 'sra'  => [:r, 0x33, 5, 0x20],
  'or'    => [:r, 0x33, 6, 0x00], 'and'  => [:r, 0x33, 7, 0x00],
  # One register and a small number
  'addi'  => [:i, 0x13, 0], 'slti' => [:i, 0x13, 2], 'sltiu' => [:i, 0x13, 3],
  'xori'  => [:i, 0x13, 4], 'ori'  => [:i, 0x13, 6], 'andi'  => [:i, 0x13, 7],
  'slli'  => [:shift, 0x13, 1, 0x00],
  'srli'  => [:shift, 0x13, 5, 0x00], 'srai' => [:shift, 0x13, 5, 0x20],
  # A large number
  'lui'   => [:u, 0x37], 'auipc' => [:u, 0x17],
  # From the memory
  'lb'    => [:i, 0x03, 0], 'lh'  => [:i, 0x03, 1], 'lw' => [:i, 0x03, 2],
  'lbu'   => [:i, 0x03, 4], 'lhu' => [:i, 0x03, 5],
  # To the memory
  'sb'    => [:s, 0x23, 0], 'sh'  => [:s, 0x23, 1], 'sw' => [:s, 0x23, 2],
  # Go somewhere else if ...
  'beq'   => [:b, 0x63, 0], 'bne'  => [:b, 0x63, 1], 'blt' => [:b, 0x63, 4],
  'bge'   => [:b, 0x63, 5], 'bltu' => [:b, 0x63, 6], 'bgeu' => [:b, 0x63, 7],
  # Go there in any case, and remember where you were
  'jal'   => [:j, 0x6f], 'jalr' => [:i, 0x67, 0]
}

# x0 to x31 have names that say what they're usually good for.
NAMES = %w[zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5
           a6 a7 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6]

if $PROGRAM_NAME == __FILE__
  CHART.group_by { |_, row| row[0] }.each do |shape, rows|
    puts "#{shape.to_s.ljust(6)}#{rows.map(&:first).join(' ')}"
  end
  puts "#{CHART.length} instructions"
end
