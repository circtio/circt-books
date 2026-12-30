require_relative '02_pins'

class NandNetwork < CIRCT::Component
  input :a
  input :b
  output :different
  output :either
  output :both

  behavior do
    n = local(:n_ab, ~(a & b), width: 1)
    left = ~(a & n)
    right = ~(b & n)
    different <= ~(left & right)
    either <= ~(~a & ~b)
    both <= ~(n & n)
  end
end

dut = NandNetwork.new('nand')
gates = [H::AndGate, H::OrGate, H::XorGate, H::NandGate, H::NorGate, H::XnorGate]
bank = gates.map { |type| type.new }
rows = [[0, 0, 0, 1, 1, 1], [0, 1, 1, 1, 0, 0],
        [0, 1, 1, 1, 0, 0], [1, 1, 0, 0, 0, 1]]
rows.each_with_index do |row, i|
  a, b = i.divmod(2)
  drive(dut, a: a, b: b)
  check(dut, both: row[0], either: row[1], different: row[2])
  bank.zip(row).each do |gate, want|
    drive(gate, a0: a, a1: b)
    check(gate, y: want)
  end
  puts "#{a}#{b}  #{row.join}"
end
