require_relative '13_fast'

def every_instruction(ours, theirs)
  256.times do |byte|
    [0, 0x81].each do |a|
      [0, 0x25].each do |b|
        memory = Array.new(65_536, b)
        memory[0, 7] = [0xa0, a, byte, 0x40, 0x41, 0xf0, 0xf0]
        wrong = difference(ours, theirs, memory, 16)
        return format('%02X, A=%02X, %s', byte, a, wrong) if wrong
      end
    end
  end
  nil
end

if $PROGRAM_NAME == __FILE__
  with_simulator(CPU) do |ours|
    with_simulator(CPU8) do |theirs|
      wrong = every_instruction(ours, theirs)
      raise wrong if wrong
      puts '1024 short programs, no difference'
    end
  end
end
