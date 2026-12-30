require_relative 'entry'

# Memory and the actual register components at an interrupt boundary.
class InterruptBench < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :seed
  input :sync
  input :irq_n
  input :nmi_n
  input :resume
  output :pc, width: 16
  output :sp, width: 8
  output :flags, width: 8
  output :phase, width: 3
  output :pull, width: 2
  output :addr, width: 16
  output :reply, width: 8
  output :rw
  wire :done
  wire :idle
  wire :accept
  wire :reading
  wire :cs
  wire :lo, width: 8
  wire :next_sp, width: 8
  wire :next_p, width: 8
  wire :target, width: 16
  wire :write_byte, width: 8
  wire :vector_addr, width: 16
  wire :stack_addr, width: 16
  wire :load
  wire :load_pc
  wire :load_p
  wire :new_pc, width: 16
  wire :new_sp, width: 8
  wire :new_p, width: 8
  wire :zero

  instance :ent, Entry
  instance :counter, MOS::ProgramCounter
  instance :pointer, MOS::StackPointer
  instance :sr, MOS::StatusRegister
  instance :mem, MOS::Memory
  port :clk => %i[ent counter pointer sr mem].map { |n| [n, :clk] }
  port :rst => %i[ent counter pointer sr].map { |n| [n, :rst] }
  port [:counter, :pc] => :pc
  port [:pointer, :sp] => :sp
  port [:pointer, :addr_plus1] => :stack_addr
  port [:sr, :p] => :flags
  port :pc => [:ent, :pc]
  port :sp => [:ent, :sp]
  port :flags => [:ent, :p]
  port :irq_n => [:ent, :irq_n]
  port :nmi_n => [:ent, :nmi_n]
  port :accept => [:ent, :sync]
  port [:ent, :state] => :phase
  port [:ent, :done] => :done
  port [:ent, :next_sp] => :next_sp
  port [:ent, :next_p] => :next_p
  port [:ent, :target] => :target
  port [:ent, :addr] => :vector_addr
  port [:ent, :rw] => :rw
  port [:ent, :byte] => :write_byte
  port :addr => [:mem, :addr]
  port :rw => [:mem, :rw]
  port :cs => [:mem, :cs]
  port :write_byte => [:mem, :data_in]
  port [:mem, :data_out] => :reply
  port :reply => [:ent, :reply]
  port :load_pc => [:counter, :load]
  port :new_pc => [:counter, :addr_in]
  port :load => [:pointer, :load]
  port :new_sp => [:pointer, :data_in]
  port :reading => [:pointer, :inc]
  port :load_p => [:sr, :load_all]
  port :new_p => [:sr, :data_in]
  off = %i[load_flags load_n load_z load_c load_v load_i load_d load_b
           n_in z_in c_in v_in i_in d_in b_in]
  port :zero => [[:counter, :inc], [:pointer, :dec]] + off.map { |p| [:sr, p] }

  behavior do
    zero <= lit(0, width: 1)
    idle <= (phase == 0)
    reading <= (pull != 0)
    accept <= sync & idle & ~reading & ~resume & ~seed
    cs <= reading | (~idle & ~done)
    addr <= mux(reading, stack_addr, vector_addr)
    load <= seed | done
    load_pc <= load | (pull == 3)
    load_p <= load | (pull == 1)
    new_pc <= mux(seed, lit(0x80fe, width: 16),
                  mux(done, target, cat(reply, lo)))
    new_sp <= mux(seed, lit(0, width: 8), next_sp)
    new_p <= mux(seed, lit(0xe1, width: 8), mux(done, next_p, reply))
  end

  sequential clock: :clk, reset: :rst, reset_values: {pull: 0, lo: 0} do
    pull <= mux(reading, (pull + lit(1, width: 2))[1..0],
                cat(lit(0, width: 1), resume & idle & ~seed))
    lo <= mux(pull == 2, reply, lo)
  end
  attr_reader :mem
end

b = InterruptBench.new('boundary')
b.cache_combinational_behavior!(static_expressions: true)
b.mem.set_irq_vector(0x9123)
b.mem.set_nmi_vector(0xa456)
reset(b, irq_n: 1, nmi_n: 1)
edge(b, seed: 1)
initial = [0x80fe, 0, 0xe1]
raise unless sample(b, :pc, :sp, :flags) == initial
[[0, 1, 0x9123], [1, 0, 0xa456]].each do |irq, nmi, target|
  edge(b, seed: 0, sync: 1, irq_n: irq, nmi_n: nmi)
  6.times { edge(b, sync: 0, irq_n: 1, nmi_n: 1) }
  raise unless sample(b, :pc, :sp, :flags) == [target, 0xfd, 0xe5]
  edge(b, resume: 1)
  [[0x1fe, 0xe1], [0x1ff, 0xfe], [0x100, 0x80]].each do |pair|
    raise unless sample(b, :addr, :reply) == pair && b.get_output(:rw) == 1
    edge(b, resume: 0)
  end
  raise unless sample(b, :pc, :sp, :flags) == initial
  puts format('%04X -> %04X -> %04X', initial[0], target, b.get_output(:pc))
end
