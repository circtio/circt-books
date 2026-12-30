require_relative '13_every'
require_relative '13_random'

MISTAKES = [
  ['divide gives the remainder', '0xe => 12', '0xe => 13'],
  ['compare changes A', 'works | inverts', 'works | inverts | compares'],
  ['FA jumps whatever Z is', '0xfa => ~z', '0xfa => 1'],
  ['pop reads the wrong box', 'POP => sp + lit(1, width: 8)', 'POP => sp'],
  ['pointer halves swapped in STA', 'WRITE_FAR => cat(hi, lo)',
   'WRITE_FAR => cat(lo, hi)'],
  ['stack is never full', '(calls & (sp == 0))', '(calls & (sp == 256))'],
  ['PC holds 15 bits', 'pc + 1, mux', '(pc + 1)[14..0], mux']
]

source = File.read(File.join(__dir__, '12_cpu.rb'))
source = source[source.index('class CPU')..]

with_simulator(CPU8) do |theirs|
  MISTAKES.each_with_index do |(name, right, wrong), n|
    raise "can't find #{right}" unless source.include?(right)

    eval(source.sub(right, wrong).sub('class CPU', "class Wrong#{n}"))
    with_simulator(Object.const_get("Wrong#{n}")) do |ours|
      program = [0x1a, 0x3b, 0x3c, 0x2d, 0xf0]
      memory = fill(0 => program, 10 => [0xf8, 0x19, 0x19])
      found = [difference(ours, theirs, memory, 100),
               every_instruction(ours, theirs)]
      found << random_programs(ours, theirs, 60, 42) if found.none?
      puts format('%-30s  %s', name,
                  found.map { |f| f ? 'caught' : 'missed' }.join('  '))
    end
  end
end
