require_relative '10_bench'

# Which instructions can the processor of a given chapter do?
def can_do(chapter)
  MEANING.select do |_, (name, way)|
    needed = {imp: 10, acc: 10, imm: 10, zp: 11, abs: 11, rel: 13,
              indx: 15, indy: 15, ind: 15}.fetch(way, 12)
    needed = 14 if needed < 14 && way != :acc && Model::CHANGES.include?(name)
    needed = 13 if name == 'JMP' && way == :abs
    needed = 16 if %w[PHA PHP PLA PLP].include?(name)
    needed = 17 if %w[JSR RTS].include?(name)
    needed = 19 if %w[BRK RTI].include?(name)
    needed <= chapter
  end.keys
end

# Fill the memory with those instructions at random, and run the
# processor and the model side by side.
def side_by_side(s, codes, seed, steps, pins = {})
  random = Random.new(seed)
  memory = Array.new(65_536) { codes[random.rand(codes.length)] }
  yield memory, random if block_given?
  bench = Bench.new(s, memory, pins)
  bench.cycle until bench.sync?
  bench.log.clear
  model = Model.new(memory.dup, bench.pc)
  steps.times do
    return model.log.length unless codes.include?(model.memory[model.pc])

    before = model.log.length
    where = model.pc
    values = [model.a, model.x, model.y, model.s, model.status(0)]
    model.step
    bench.cycle
    same = bench.registers == values
    bench.cycle until bench.sync?
    same &&= bench.log.drop(before) == model.log.drop(before) && bench.pc == model.pc
    raise format('seed %d, %s at %04X', seed, MEANING[model.last], where) unless same
  end
  model.log.length
end

def compare_at_random(chapter, seeds, steps, pins = {})
  codes = can_do(chapter)
  cycles = 0
  with_simulator(CPU6502) do |s|
    seeds.times { |seed| cycles += side_by_side(s, codes, seed, steps, pins) }
  end
  puts "chapter #{chapter}: #{codes.length} instructions, #{cycles} cycles, no difference"
end

if $PROGRAM_NAME == __FILE__
  chapter = (ARGV[0] || 10).to_i
  require_relative "#{chapter}_cpu"
  pins = {irq_n: 19, nmi_n: 20, enable: 23, ready: 23}
  pins = pins.select { |_, since| since <= chapter }.transform_values { 1 }
  compare_at_random(chapter, 40, 300, pins)
end
