require_relative '../../03-mos-6502/labs/23_cpu'
require_relative '../../03-mos-6502/labs/08_fast'
require_relative '../../03-mos-6502/labs/03_sum'
require_relative '03_change'

COUNT_UP = <<~'END'
          .ORG $0200
  START:  LDA #40
          CLC
          ADC #2
          STA $40
  STOP:   JMP STOP
          .ORG $FFFC
          .WORD START
END

# The RAM of the last chapter, with this program in it from the start
change('05_ram.rb', 'Ram', 'FilledRam',
       {'depth: 65_536, width: 8' =>
        'depth: 65_536, width: 8, initial: fill(assemble(COUNT_UP))'})

# A 6502 that takes a step in one tick out of fourteen
class Slow < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  output :tick, width: 4
  output :last
  output :addr, width: 16
  output :data, width: 8
  output :pc, width: 16
  output :a, width: 8
  wire :from_cpu, width: 8
  wire :rw
  wire :we
  wire :one
  instance :cpu, CPU6502
  instance :ram, FilledRam
  port :clk => [[:cpu, :clk], [:ram, :clk]]
  port :rst => [:cpu, :rst]
  port :last => [:cpu, :enable]
  port :one => [[:cpu, :ready], [:cpu, :irq_n], [:cpu, :nmi_n]]
  port [:cpu, :addr] => :addr
  port [:cpu, :data_out] => :from_cpu
  port [:cpu, :rw] => :rw
  port [:cpu, :pc_out] => :pc
  port [:cpu, :a_out] => :a
  port :addr => [:ram, :addr]
  port :from_cpu => [:ram, :din]
  port :we => [:ram, :we]
  port [:ram, :dout] => :data
  port :data => [:cpu, :data_in]

  sequential clock: :clk, reset: :rst, reset_values: {tick: 0} do
    tick <= mux(last, lit(0, width: 4), tick + 1)
  end

  behavior do
    one <= 1
    last <= (tick == 13)
    we <= last & ~rw
  end
end

if $PROGRAM_NAME == __FILE__
  with_simulator(Slow) do |s|
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    s.step(:clk).evaluate until s.peek(:addr) == 0x0201 && s.peek(:last) == 1
    puts 'tick  addr  data  last'
    18.times do
      puts format('%4d  %04X   %02X   %4d', s.peek(:tick), s.peek(:addr),
                  s.peek(:data), s.peek(:last))
      s.step(:clk).evaluate
    end
    400.times { s.step(:clk) }
    puts "A is #{s.evaluate.peek(:a)}"
  end
end
