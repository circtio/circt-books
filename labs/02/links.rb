require_relative 'pins'

root = Core::CPU
connections = root._connection_defs.map { |c| c.values_at(:source, :dest) }
raise 'count' unless connections.size == 119
registers = {
  instr_reg: [:ctrl_instr_latch_en, :instruction_reg],
  op_lo_reg: [:ctrl_operand_lo_latch_en, :operand_lo],
  op_hi_reg: [:ctrl_operand_hi_latch_en, :operand_hi],
  mem_data_reg: [:ctrl_mem_data_latch_en, :mem_data_latched],
  indirect_hi_reg: [:ctrl_indirect_hi_latch_en, :indirect_hi],
  indirect_lo_reg: [:ctrl_indirect_lo_latch_en, :indirect_lo]
}
registers.each do |name, (load, out)|
  {clk: :clk, rst: :rst, d: :mem_data_in, en: load}.each do |pin, src|
    raise "missing #{name}.#{pin}" unless connections.include?([src, [name, pin]])
  end
  raise 'return path' unless connections.include?([[name, :q], out])
end
root._instance_defs.each do |part|
  child = part.fetch(:name)
  type = part.fetch(:component_class)
  type._port_defs.each do |pin|
    endpoint = [child, pin[:name]]
    pos = pin[:direction] == :in ? 1 : 0
    uses = connections.count { |pair| pair[pos] == endpoint }
    raise "multiple drivers #{endpoint}" if pos == 1 && uses > 1
    puts "#{child}.#{pin[:name]} #{pin[:direction]}" if uses.zero?
  end
end
