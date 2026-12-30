require 'circt/components'
logic = CIRCT::HDL
ROOTS = {half: logic::HalfAdder, full: logic::FullAdder,
         add: logic::RippleCarryAdder, alu: logic::ALU, reg: logic::Register,
         pc: logic::ProgramCounter, sp: logic::StackPointer, rom: logic::ROM,
         ram: logic::RAM, file: logic::RegisterFile}
require 'json'

# The definition records survive elaboration. Preserve every fan-out endpoint.
def endpoints(type)
  type._connection_defs.flat_map do |row|
    src, dst = row.values_at(:source, :dest)
    targets = dst.is_a?(Array) && dst.first.is_a?(Array) ? dst : [dst]
    targets.map { |sink| [src, sink] }
  end
end

def inspect_part(part, path, result)
  type = part.class
  spec = {type: type.name, inputs: part.inputs.transform_values(&:width),
          outputs: part.outputs.transform_values(&:width), links: endpoints(type)}
  raise "duplicate #{path}" if result.key?(path)
  result[path] = spec
  children = part.instance_variable_get(:@subcomponents)
  type._instance_defs.each do |definition|
    name = definition.fetch(:name)
    child = children.fetch(name)
    raise 'type mismatch' unless child.is_a?(definition.fetch(:component_class))
    inspect_part(child, "#{path}.#{name}", result)
  end
end

result = {}
ROOTS.each do |label, type|
  inspect_part(type.new(label.to_s), label.to_s, result)
end
puts JSON.pretty_generate(result)
