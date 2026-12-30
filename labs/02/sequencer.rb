require_relative 'pins'

class Sequencer < HD::Component
  input :clk
  input :rst
  input :byte, width: 8
  input :z
  input :empty
  input :full
  output :instruction, width: 8

  instance :opcode, HD::Register, width: 8
  instance :dec, Core::InstructionDecoder
  instance :ctl, Core::ControlUnit
  port :clk => [[:opcode, :clk], [:ctl, :clk]]
  port :rst => [[:opcode, :rst], [:ctl, :rst]]
  port :byte => [:opcode, :d]
  port [:opcode, :q] => :instruction
  port :instruction => [[:dec, :instruction], [:ctl, :instruction]]
  port :z => [:dec, :zero_flag]
  port :empty => [:ctl, :sp_empty]
  port :full => [:ctl, :sp_full]

  {
    instr_length: :instr_length, halt: :is_halt, call: :is_call, ret: :is_ret,
    branch: :is_branch, jump: :is_jump, is_lda: :is_lda,
    reg_write: :is_reg_write, mem_read: :is_mem_read, mem_write: :is_mem_write,
    lda_indirect: :is_lda_indirect, sta_indirect: :is_sta_indirect,
    pc_src: :pc_src, alu_src: :alu_src
  }.each do |src, dst|
    port [:dec, src] => [:ctl, dst]
  end
  Core::ControlUnit._port_defs.each do |pin|
    next unless pin[:direction] == :out
    name = pin.fetch(:name)
    output name, width: pin.fetch(:width)
    port [:ctl, name] => name
  end
  port :instr_latch_en => [:opcode, :en]
end

def sequence(unit, opcode, empty: 0, full: 0, z: 0)
  edge(unit, rst: 1, byte: 0, z: z, empty: empty, full: full)
  raise 'reset' unless read(unit, :state) == [0]
  edge(unit, rst: 0)
  raise 'fetch' unless read(unit, :state) == [1]
  history = []
  10.times do |n|
    history << unit.outputs.transform_values(&:get)
    edge(unit, byte: n.zero? ? opcode : 0x00)
    raise 'overwritten' unless read(unit, :instruction) == [opcode]
    state = unit.get_output(:state)
    return history if state == 1
    if state == 255
      history << unit.outputs.transform_values(&:get)
      edge(unit)
      raise 'unstable halt' unless unit.get_output(:state) == 255
      return history
    end
  end
  raise 'instruction stalled'
end

if $PROGRAM_NAME == __FILE__
  unit = Sequencer.new('control')
  [0xa0, 0x3c, 0x20, 0xf0].each do |op|
    states = sequence(unit, op).map { |r| '%02X' % r[:state] }
    puts '%02X  ' % op + states.join(' ')
  end
end
