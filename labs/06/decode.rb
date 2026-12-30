require_relative 'echo'

dec = RV::Decoder.new('decode')
imm = RV::ImmGen.new('immediate')
echo.each_with_index do |w, i|
  drive(dec, inst: w)
  drive(imm, inst: w)
  controls = sample(dec, :reg_write, :mem_read, :mem_write,
                    :mem_to_reg, :alu_src, :branch, :jump)
  value = imm.get_output(:imm)
  fields = sample(dec, :rd, :rs1, :rs2)
  printf "%02x  %2d %2d %2d  %08x  %s\n", i * 4, *fields, value, controls.join
  raise unless controls[1] == ([1, 4, 5].include?(i) ? 1 : 0)
  raise unless controls[2] == (i == 8 ? 1 : 0)
  raise if [3, 7].include?(i) && value != 0xffff_fff8
end

[-4096, -8, 0, 2, 4094].each do |n|
  drive(imm, inst: A.beq(1, 0, n))
  raise unless imm.get_output(:imm) == (n & 0xffff_ffff)
end
