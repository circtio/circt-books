require 'circt/examples/gameboy'

GB = CIRCT::Examples::GameBoy
raise 'wrong HDL' unless GB::HdlLoader.loaded_from == GB::HdlLoader::DEFAULT_HDL_DIR

def visit(klass, path, tree)
  tree[path] = klass
  klass._instance_defs.each do |child|
    visit(child.fetch(:component_class), "#{path}.#{child.fetch(:name)}", tree)
  end
end

tree = {}
visit(GB::Gameboy, 'top', tree)
tree.each { |name, type| puts "#{name}  #{type.name.split('::').last}" }
raise 'tree' unless tree.size == 23
raise 'memory count' unless tree.values.count(GB::DPRAM) == 4
raise 'CPU' unless tree['top.gb_core.cpu'] == GB::SM83
raise 'unexpected decoder' if tree.value?(GB::SM83_MCode)
ports = GB::Gameboy._port_defs
inputs = ports.select { |p| p[:direction] == :in }
raise 'external ports' unless inputs.size == 8 && ports.size == 47
puts inputs.map { |p| "#{p[:name]}[#{p[:width]}]" }.join(' ')
