require_relative 'pins'

PINS = %i[alu_op alu_src reg_write mem_read mem_write branch jump pc_src
          halt call ret instr_length is_lda sta_indirect lda_indirect]

def expected_decode(byte, z)
  family = byte >> 4
  op = {3 => 0, 4 => 1, 5 => 2, 6 => 3, 7 => 4, 14 => 12}[family] ||
       {0xf1 => 11, 0xf2 => 5, 0xf3 => 1}.fetch(byte, 0)
  length = if [0x10, 0x20, 0xf8, 0xf9, 0xfa].include?(byte)
             3
           elsif family == 10 || [0x11, 0x21, 0xc0, 0xf1, 0xf3].include?(byte)
             2
           else
             1
           end
  reads = [1, 3, 4, 5, 6, 7, 14].include?(family)
  branch = [8, 9].include?(family) || [0xf8, 0xfa].include?(byte)
  jump = family == 11 || byte == 0xf9
  take = jump || family == 12 ||
         (branch && (z == 1) == (family == 8 || byte == 0xf8))
  values = [
    op, family == 10, reads || family == 10 || [0xf1, 0xf2].include?(byte),
    reads || [0xf1, 0xf3].include?(byte), family == 2, branch, jump,
    take ? (length == 3 ? 2 : 1) : 0,
    byte == 0xf0, family == 12, family == 13, length,
    [1, 10].include?(family), byte == 0x20, byte == 0x10
  ]
  values.map { |v| v.is_a?(Integer) ? v : (v ? 1 : 0) }
end

if $PROGRAM_NAME == __FILE__
  decoder = Core::InstructionDecoder.new('decode')
  raise 'pins' unless decoder.outputs.keys == PINS
  lengths = Hash.new(0)
  256.times do |b|
    2.times do |z|
      drive(decoder, instruction: b, zero_flag: z)
      got = read(decoder, *PINS)
      want = expected_decode(b, z)
      raise [b, z, got, want].inspect unless got == want
      lengths[got[11]] += 1 if z == 0
    end
  end
  p lengths.sort
end
