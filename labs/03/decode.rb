require_relative 'pins'

MODES = %i[imp acc imm zp zpx zpy abs absx absy ind indx indy rel]
manifest = MOS::Disassembler::MNEMONICS
decoder = Dec.new('decoder')
entries = Dec.build_decode_data
raise 'keys' unless entries.keys.sort == manifest.keys.sort
raise 'count' unless entries.size == 151
renames = {instr_type: :type, cycles_base: :cycles, is_status_op: :is_status}
defined = 0
256.times do |code|
  drive(decoder, opcode: code)
  rec = entries[code]
  unless rec
    flags = sample(decoder, :illegal, :instr_type, :addr_mode,
                   :writes_reg, :is_read, :is_write, :is_rmw)
    raise code.to_s(16) unless flags == [1, Dec::TYPE_NOP, 0, 0, 0, 0, 0]
    next
  end
  raise if decoder.get_output(:illegal) == 1
  (decoder.outputs.keys - [:illegal]).each do |port|
    expected = rec.fetch(renames.fetch(port, port))
    raise [code, port].inspect unless decoder.get_output(port) == expected
  end
  name, mode = manifest.fetch(code)
  raise [code, mode].inspect unless MODES.fetch(rec[:addr_mode]) == mode
  asm = MOS::Assembler::INSTRUCTIONS.fetch(name)
  raise unless asm.fetch(mode).first == code
  defined += 1
end
puts "#{defined} defined, #{256 - defined} default"
MODES.each do |mode|
  opcodes = manifest.select { |_, (_, m)| m == mode }.sort
  terms = opcodes.map { |k, (n, _)| format('%02X=%s', k, n) }
  puts mode.to_s + ' ' + terms.join(' ')
end
