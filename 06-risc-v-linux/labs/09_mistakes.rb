require_relative '09_random'
require_relative '07_table'
require_relative '08_cpu'
require_relative '09_change'

FILES = {'Alu' => ['05_alu.rb', ':alu, Alu,'], 'Decoder' => ['08_decoder.rb', ':decoder, Decoder,'],
         'Registers' => ['05_registers.rb', ':registers, Registers,']}

MISTAKES = [
  ['lui forgets to leave the register out', 'Decoder', 'from_zero <= lui', 'from_zero <= lit(0, width: 1)'],
  ['sra doesn\'t keep the sign', 'Alu', 'other & a[31]', 'a[31] & 0'],
  ['slt is wrong if the signs differ', 'Alu', 'borrow, a[31])', 'borrow, borrow)'],
  ['x0 can be written', 'Registers', 'writes & (rd != 0)', 'writes'],
  ['lb never has a sign', 'Cpu', 'byte[7].replicate(24)', 'lit(0, width: 24)'],
  ['sh always goes to the lower half', 'Cpu', 'mux(lane[1], lit(0b1100, width: 4), lit(0b0011, width: 4))',
   'lit(0b0011, width: 4)'],
  ['jalr keeps bit 0', 'Cpu', 'cat(result[31..1], lit(0, width: 1))', 'result'],
  ['bgeu looks at the sign', 'Cpu', 'default: below)', 'default: mux(f3[0], less, below))'],
  ['a branch 4K back is wrong', 'Decoder', 'cat(sign.replicate(20), inst[7]', 'cat(sign.replicate(20), sign']
]

def make(number, part, right, wrong)
  return change('08_cpu.rb', 'Cpu', "Cpu#{number}", {right => wrong}) if part == 'Cpu'

  file, place = FILES[part]
  change(file, part, "#{part}#{number}", {right => wrong})
  change('08_cpu.rb', 'Cpu', "Cpu#{number}", {place => place.sub(part, "#{part}#{number}")})
end

MISTAKES.each_with_index do |(what, *how), number|
  type = make(number, *how)
  done = 0
  message = 'not found'
  40.times do |seed|
    bytes = Nonsense.new(Random.new(seed)).bytes
    bench = Bench.new(type, bytes)
    begin
      done += side_by_side(bench, Model.new(Memory.new(bytes)))
    rescue RuntimeError => e
      message = "program #{seed + 1}: #{e.message}"
      break
    end
  end
  puts "#{what.ljust(40)}#{message}"
end
