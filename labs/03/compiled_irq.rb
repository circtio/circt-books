require_relative 'native_bus'
require_relative 'handler'

compiled(MOS::InterruptCPU) do |sim|
  b = CompiledBus.new(sim)
  [[true,false], [false,true], [true,true]].each do |level, pulse|
    b.start(MAIN) do |m|
      [IRQ, NMI].zip([0xa5, 0x5a]).each do |start, marker|
        code = handler(start, marker)
        m[start, code.length] = code
      end
      m[0xfffe, 2] = [IRQ & 255, IRQ >> 8]
      m[0xfffa, 2] = [NMI & 255, NMI >> 8]
    end
    check_handler(b, level, pulse) do |action, irq, nmi|
      if action == :drive
        sim.poke('irq', irq)
        sim.poke('nmi', nmi)
        sim.evaluate
      else
        b.tick
      end
    end
    raise unless b.mem[0x40, 2] == [42, pulse ? 0x5a : 0xa5]
  end
end
