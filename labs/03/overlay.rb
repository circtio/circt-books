require_relative 'entry'
require_relative 'image'
require 'digest/sha2'

# Operate on in-memory copies only. The line ranges end at the HDL blocks.
module InterruptBuild
  def self.build(file, hash, first, last)
    root = 'packages/circt-rb-examples/gems/circt-mos6502'
    path = "#{root}/lib/circt/examples/mos6502/hdl/#{file}.rb"
    text = File.read(path, encoding: 'UTF-8').gsub("\r\n", "\n")
    digest = Digest::SHA256.hexdigest(text)
    raise "Check the revision of #{path}" unless digest == hash
    src = text.lines[(first - 1)..(last - 1)].join
    yield src
    MOS.module_eval(src + "\nend\n", "#{file}_experiment.rb", first)
  end

  def self.edit(src, old, replacement)
    raise old unless src.scan(old).size == 1
    src.sub!(old) { replacement }
  end

  control = '5bc2f42426a31f3b36ff00fc8fc069dd528fa89c64fc17b46f84673b2fdfd850'
  build('control_unit', control, 12, 462) do |s|
    edit(s, 'class ControlUnit <', 'class InterruptControl <')
    edit(s, 'input :clk', "input :clk\n    input :hold_irq\n    input :rti")
    edit(s, 'state <= mux(rdy_active,', 'state <= mux(rdy_active & ~hold_irq,')
    edit(s, 'load_opcode <= (state', 'load_opcode <= ~hold_irq & (state')
    edit(s, "lit(STATE_RTS_PULL_LO, width: 8),",
         'mux(rti, lit(STATE_RTI_PULL_P, width: 8),
                   lit(STATE_RTS_PULL_LO, width: 8)),')
  end

  cpu = 'e13cfff66ae1d5d7bebeebed89329f424241c95d7cb7897b325c93fae326f82e'
  build('cpu', cpu, 20, 640) do |s|
    edit(s, 'class CPU <', 'class InterruptCPU <')
    edit(s, 'instance :control, ControlUnit',
         'instance :control, InterruptControl')
    edit(s, 'actual_pc_inc <= ctrl_pc_inc',
         'actual_pc_inc <= ctrl_pc_inc & ~hold_irq')
    # Keep the existing expressions intact and select new values downstream.
    signals = {addr: 16, data_out: 8, rw: 1, sync: 1, actual_load_all: 1,
               actual_pc_load: 1, actual_pc_addr: 16, actual_sp_load: 1,
               actual_sp_data: 8, sr_data_in: 8}
    signals.each_key do |name|
      edit(s, "      #{name} <=", "      base_#{name} <=")
    end
    declarations = signals.map do |name, width|
      "    wire :base_#{name}, width: #{width}"
    end
    ports = <<~'HDL'
      output :irq_phase, width: 3
      output :taking
      wire :hold_irq
      wire :owner
      wire :rti
      wire :restore_p
      wire :finish
      wire :target, width: 16
      wire :new_sp, width: 8
      wire :new_p, width: 8
      wire :frame_addr, width: 16
      wire :frame_byte, width: 8
      wire :frame_rw
      instance :entry, ::Entry
      port :clk => [:entry, :clk]
      port :rst => [:entry, :rst]
      port :base_sync => [:entry, :sync]
      port :irq => [:entry, :irq_n]
      port :nmi => [:entry, :nmi_n]
      port :pc_val => [:entry, :pc]
      port :sp_val => [:entry, :sp]
      port :sr_p => [:entry, :p]
      port :data_in => [:entry, :reply]
      port [:entry, :state] => :irq_phase
      port [:entry, :take] => :taking
      port [:entry, :done] => :finish
      port [:entry, :target] => :target
      port [:entry, :next_sp] => :new_sp
      port [:entry, :next_p] => :new_p
      port [:entry, :addr] => :frame_addr
      port [:entry, :byte] => :frame_byte
      port [:entry, :rw] => :frame_rw
      port :hold_irq => [:control, :hold_irq]
      port :rti => [:control, :rti]
    HDL
    edit(s, '    behavior do', (declarations + [ports, 'behavior do']).join("\n"))
    logic = <<~'HDL'
      hold_irq <= taking | (irq_phase != 0)
      owner <= (irq_phase != 0) & ~finish
      sync <= base_sync & ~hold_irq
      addr <= mux(owner, frame_addr, base_addr)
      data_out <= mux(owner, frame_byte, base_data_out)
      rw <= mux(owner, frame_rw, base_rw)
      actual_pc_load <= finish | base_actual_pc_load
      actual_pc_addr <= mux(finish, target, base_actual_pc_addr)
      actual_sp_load <= finish | base_actual_sp_load
      actual_sp_data <= mux(finish, new_sp, base_actual_sp_data)
      rti <= (ir_opcode == 0x40)
      restore_p <= (ctrl_state == ControlUnit::STATE_RTI_PULL_P)
      actual_load_all <= finish | restore_p | base_actual_load_all
      sr_data_in <= mux(finish, new_p, mux(restore_p, data_in, base_sr_data_in))
    HDL
    last = 'cycle_count <= ctrl_cycle_count'
    edit(s, last, last + "\n" + logic)
  end
end

def interrupt_cpu
  c = MOS::InterruptCPU.new('service')
  c.cache_combinational_behavior!(static_expressions: true)
end

if __FILE__ == $PROGRAM_NAME
  raise unless MOS::CPU._instance_defs.size == 13
  raise unless MOS::InterruptCPU._instance_defs.size == 14
  c = interrupt_cpu
  m = MOS::Memory.new('memory')
  m.load_program(IMAGE, START)
  m.load_program(VALUES, DATA_BASE)
  m.set_reset_vector(START)
  h = MOS::Harness.new(m, cpu: c)
  100.times do
    break if h.halted?
    h.clock_cycle
  end
  raise unless m.read(64) == 42 && h.clock_count == 99 && h.halted?
  puts 'Original sum with interrupt inputs idle, 92 execution clocks'
end
