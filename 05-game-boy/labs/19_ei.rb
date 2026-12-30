require_relative '19_cpu'
require_relative '12_bench'
require_relative '08_asm'

# An interrupt that has been waiting: what's still done after EI?
program = <<~'END'
          LD SP,$D000
          EI
          INC B
          INC C
          INC D
          .ORG $40
          RETI
END
with_simulator(SM83) do |s|
  bench = Bench.new(s, asm(program, size: 65_536))
  s.poke(:irq, 1).evaluate
  7.times do
    first = bench.log.length
    where = bench.pc
    bench.step
    cycles = bench.log.drop(first)
    name = cycles.length == 5 ? '(interrupted)' : NAMES[bench.memory[where]]
    puts format('%04X  %-14s %s', where, name, cycles.map { |way, box, _|
      way == '-' ? '-' : format('%s%04X', way, box)
    }.join(' '))
    s.poke(:irq, 0).evaluate if where == 0x40
  end
end
