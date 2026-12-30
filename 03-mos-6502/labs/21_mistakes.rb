require_relative '10_random'
require_relative '17_word'
require_relative '20_cpu'

MISTAKES = [
  ['nothing changed', 'FETCH => SECOND', 'FETCH => SECOND'],
  ['branch goes on from the wrong page', 'mux(hop[8] ^ lo[7], FIX, FETCH)', 'FETCH'],
  ['index always assumed to stay in the page', 'mux(changes | crossed, READ, FETCH)', 'mux(changes, READ, FETCH)'],
  ['JMP ($xxFF) gets the right box', 'JUMP_HI => box,', 'JUMP_HI => box + mux(lo == 0, 256, 0),'],
  ['PLA leaves Z alone', 'mux(fetching & sets_nz, alu_z, z)', 'mux(fetching & sets_nz & (code != 0x68), alu_z, z)'],
  ['PHP pushes B as 0', '~forced, d', '0, d'],
  ['RTS forgets the last step', 'PULL_HI => mux(resumes, FETCH, SKIP)', 'PULL_HI => FETCH'],
  ['CPY changes the carry only', 'mux(fetching & sets_nz, alu_n, n)', 'mux(fetching & sets_nz & (code != 0xc0), alu_n, n)'],
  ['(zp),Y goes round in page zero', 'GUESS => hi + crossed', 'GUESS => mux(way == POINT_Y, hi, hi + crossed)']
]

def notices
  yield
  'missed'
rescue RuntimeError
  'caught'
end

# Numbers and instructions that seldom turn up by themselves
AWKWARD = proc do |memory, random|
  (0..0x1ff).each { |box| memory[box] = [0x00, 0xff, 0x80, 0x7f, 0x01].sample(random: random) }
  1500.times { memory[random.rand(65_000), 2] = [0x6c, 0xff] }
end

source = File.read(File.join(__dir__, '20_cpu.rb'))
source = source[source.index('class CPU6502')..]
pins = {irq_n: 1, nmi_n: 1}

puts format('%-41s %s', '', 'sum     random  awkward')
MISTAKES.each_with_index do |(name, right, wrong), number|
  raise "can't find #{right}" unless source.include?(right)

  eval(source.sub(right, wrong).sub('CPU6502', "Wrong#{number}"))
  with_simulator(Object.const_get("Wrong#{number}")) do |s|
    small = notices do
      memory = fill(assemble(SUM))
      memory[0xfffd] = 2
      finish_on(Bench.new(s, memory, pins), limit: 200)
      raise 'wrong sum' if memory[0x40] != 42
    end
    large = notices do
      25.times { |seed| side_by_side(s, MEANING.keys, seed, 400, pins) }
    end
    chosen = notices do
      40.times { |seed| side_by_side(s, MEANING.keys, seed, 400, pins, &AWKWARD) }
    end
    puts format('%-41s %s  %s  %s', name, small, large, chosen)
  end
end
