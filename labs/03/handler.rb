require_relative 'overlay'

MAIN = MOS::Assembler.new.assemble(<<~'ASM', START)
  LDA #$29
  SEC
  CLI
  ADC #$00
  STA $40
  BRK
ASM
IRQ = 0x9123
NMI = 0xa456

def handler(origin, value)
  MOS::Assembler.new.assemble(<<~ASM, origin)
    PHA
    LDA ##{value}
    STA $41
    CLC
    PLA
    RTI
  ASM
end

def check_handler(cpu, level, pulse)
  vector = pulse ? NMI : IRQ
  marker = pulse ? 0x5a : 0xa5
  fetches, writes, phases, reads = [], [], [], []
  at = []
  60.times do |k|
    irq = level && writes.none? { |a, _| a == 0x41 } ? 0 : 1
    nmi = pulse && k == 8 ? 0 : 1
    yield :drive, irq, nmi
    sync, addr, rw, byte = sample(cpu, :sync, :addr, :rw, :data_out)
    state, p, sp, pc = sample(cpu, :state, :reg_p, :reg_sp, :reg_pc)
    phase = cpu.get_output(:irq_phase)
    phases << [phase, addr] if (1..5).cover?(phase)
    writes << [addr, byte] if rw == 0
    reads << [state, addr] if (0x12..0x14).cover?(state)
    if (10..16).cover?(k)
      raise 'lost fetch' unless [pc, sync, state] == [0x8004, 0, 1]
      raise 'opcode changed' unless cpu.get_output(:opcode) == 0x58
    end
    if sync == 1
      fetches << pc
      at << k
      case pc
      when vector
        raise 'entry' unless [p, sp] == [0x25, 0xfa]
      when 0x8004
        raise 'return' unless [p, sp] == [0x21, 0xfd]
      when 0x8008
        raise 'resumed' unless [p, sp] == [0x20, 0xfd]
        break
      end
    end
    yield :tick, irq, nmi
  end
  expected = [START, 0x8002, 0x8003] + [0, 1, 3, 5, 6, 7].map { |x| vector+x }
  raise fetches.inspect unless fetches == expected + [0x8004, 0x8006, 0x8008]
  raise at.inspect unless at == [0,4,7,17,20,24,28,31,35,40,44,48]
  raise unless cpu.get_output(:cycle_count) == 54
  base = pulse ? 0xfffa : 0xfffe
  raise phases.inspect unless phases == [[1,509],[2,508],[3,507],
                                        [4,base],[5,base+1]]
  raise reads.inspect unless reads == [[18,507],[19,508],[20,509]]
  gold = [[509,128],[508,4],[507,33],[506,41],[65,marker],[64,42]]
  raise writes.inspect unless writes == gold
  puts format('%04X marker %02X, RTI to 8004, result 2A', vector, marker)
end

if __FILE__ == $PROGRAM_NAME
  [[true, false], [false, true], [true, true]].each do |level, pulse|
    c = interrupt_cpu
    m = MOS::Memory.new('memory')
    m.load_program(MAIN, START)
    m.load_program(handler(IRQ, 0xa5), IRQ)
    m.load_program(handler(NMI, 0x5a), NMI)
    m.set_reset_vector(START)
    m.set_irq_vector(IRQ)
    m.set_nmi_vector(NMI)
    h = MOS::Harness.new(m, cpu: c)
    check_handler(c, level, pulse) do |action, irq, nmi|
      if action == :drive
        drive(c, clk: 0, irq: irq, nmi: nmi)
      else
        h.clock_cycle(irq: irq, nmi: nmi)
      end
    end
    raise unless m.dump(0x40, 2) == [42, pulse ? 0x5a : 0xa5]
  end
end
