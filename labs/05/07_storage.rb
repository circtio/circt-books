require_relative '02_pins'

ram = wire_up(GB::DPRAM)
edge(ram, :clock_a, address_a: 19, data_a: 0x91, wren_a: 1)
edge(ram, :clock_a, address_a: 20, data_a: 0x17, wren_a: 1)
edge(ram, :clock_b, address_b: 19, wren_a: 0)
drive(ram, clock_b: 0, address_b: 20)
raise 'asynchronous return' unless ram.get_output(:q_b) == 0x91
edge(ram, :clock_b)
raise 'port B' unless ram.get_output(:q_b) == 0x17

single = wire_up(GB::SPRAM)
edge(single, :clock, address: 19, data_in: 0x2a, wren: 1)
edge(single, :clock, wren: 0)
raise 'single' unless single.get_output(:data_out) == 0x2a

wide = GB::DPRAM.new(addr_width: 15)
width = wide.inputs.fetch(:address_a).width
depth = wide.memory_array.size
raise 'review changed RAM declaration' unless [width, depth] == [13, 8192]
puts "Port A = #{width} address bits, storage = #{depth} bytes"
