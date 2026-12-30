require_relative 'board'

SOURCE = <<~'ASM'
  OUTER:
  LDA #$00
  STA $20
  LDX #$00
  INNER:
  LDA $10,X
  STA $21
  INX
  CMP $10,X
  BCC NO_SWAP
  BEQ NO_SWAP
  LDA $10,X
  DEX
  STA $10,X
  INX
  LDA $21
  STA $10,X
  LDA #$01
  STA $20
  NO_SWAP:
  CPX #$04
  BNE INNER
  LDA $20
  BNE OUTER
  BRK
ASM
SORT = MOS::Assembler.new.assemble(SOURCE, START).freeze
SEED = [5, 2, 8, 1, 9].freeze

if __FILE__ == $PROGRAM_NAME
  path = 'spec/examples/mos6502/integration/algorithms_spec.rb'
  text = File.read(path).split("<<~'ASM'").fetch(1).split(/^ *ASM$/).first
  raise 'fixture differs' unless MOS::Assembler.new.assemble(text, START) == SORT
  b = boot(SORT) { |m| m.load_program(SEED, 0x10) }
  passes = []
  swaps = fetches = 0
  2_000.times do |k|
    break if b.get_output(:halted) == 1
    sync, addr, rw, byte = sample(b, :sync, :addr, :rw, :byte)
    fetches += sync
    if sync == 1 && [START, START + SORT.size - 1].include?(addr)
      passes << b.mem.dump(16, 5)
      puts "#{k} #{passes.last.join(' ')}"
    end
    swaps += 1 if [rw, addr, byte] == [0, 0x20, 1]
    edge(b)
  end
  raise 'timeout' unless b.get_output(:halted) == 1
  raise unless b.mem.dump(16, 5) == SEED.sort
  counts = [SORT.size, swaps, fetches, b.get_output(:cycle_count) - 6]
  p counts
  raise unless counts == [40, 4, 169, 726]
  raise unless passes == [SEED, [2, 5, 1, 8, 9], [2, 1, 5, 8, 9],
                          SEED.sort, SEED.sort]
end
