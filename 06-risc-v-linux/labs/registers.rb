require_relative 'pins'

[false, true].each do |forward|
  rf = RV::RegisterFile.new('rf', forwarding: forward)
  edge(rf, rst: 1, rd_we: 0)
  edge(rf, rst: 0, rd_we: 1, rd_addr: 0, rd_data: 99)
  drive(rf, rs1_addr: 0, rs2_addr: 0, debug_raddr: 0)
  raise unless sample(rf, :rs1_data, :rs2_data, :debug_rdata) == [0, 0, 0]

  edge(rf, rd_addr: 1, rd_data: 0x61, rd_we: 1)
  drive(rf, rs1_addr: 1, rs3_addr: 1, debug_raddr: 1,
            rd_addr: 1, rd_data: 1, rd_we: 1, forwarding_en: 1)
  before = sample(rf, :rs1_data, :rs3_data, :debug_rdata)
  raise unless before == (forward ? [1, 1, 97] : [97, 97, 97])
  edge(rf)
  drive(rf, rd_we: 0)
  after = sample(rf, :rs1_data, :rs3_data, :debug_rdata)
  raise unless after == [1, 1, 1]
  puts "bypass=#{forward} #{before.inspect} -> #{after.inspect}"
end
