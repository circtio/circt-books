require_relative '04_model'
require_relative '05_registers'
require_relative '05_alu'
require_relative '../../03-mos-6502/labs/08_fast'

random = Random.new(6)
# Numbers with little in them find more mistakes than any others.
special = [0, 1, 2, 31, 32, 0x7fff_ffff, 0x8000_0000, 0xffff_fffe, 0xffff_ffff]
number = -> { random.rand(2) == 0 ? special.sample(random: random) : random.rand(1 << 32) }

with_simulator(Alu) do |s|
  names = %w[add sll slt sltu xor srl or and]
  tests = 0
  2000.times do
    a, b = number.call, number.call
    [*names, 'sub', 'sra'].each do |name|
      which = {'sub' => 0, 'sra' => 5}.fetch(name) { names.index(name) }
      s.poke(:a, a)
      s.poke(:b, b)
      s.poke(:which, which)
      s.poke(:other, %w[sub sra].include?(name) ? 1 : 0)
      s.evaluate
      wanted = SUMS[name].call(a, b) & ALL
      raise "#{name} #{a.to_s(16)} #{b.to_s(16)}" if s.peek(:result) != wanted

      tests += 1
    end
    {equal: 'beq', less: 'blt', below: 'bltu'}.each do |pin, name|
      raise pin.to_s if (s.peek(pin) == 1) != TESTS[name].call(a, b)
    end
  end
  puts "ALU: #{tests} sums right"
end

with_simulator(Registers) do |s|
  copy = [0] * 32
  5000.times do
    rd, rs1, rs2 = 3.times.map { random.rand(32) }
    value = number.call
    {writes: 1, rd: rd, value: value, rs1: rs1, rs2: rs2}.each { |k, v| s.poke(k, v) }
    s.evaluate
    raise 'registers' if [s.peek(:a), s.peek(:b)] != [copy[rs1], copy[rs2]]

    s.step(:clk)
    copy[rd] = value if rd != 0
  end
  puts 'registers: 5000 ticks right'
end
