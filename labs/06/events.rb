require_relative 'pins'

class BoardEvents < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :addr, width: 32
  input :write_data, width: 32
  input :mem_write
  input :mem_read
  input :funct3, width: 3
  input :disk
  input :serial
  output :flags, width: 32
  output :value, width: 32
  wire :local_result, width: 32
  wire :external_result, width: 32
  wire :soft
  wire :timer
  wire :external

  instance :c, RV::Clint
  instance :p, RV::Plic
  %i[clk rst addr write_data mem_write mem_read funct3].each do |pin|
    port pin => [[:c, pin], [:p, pin]]
  end
  port :disk => [:p, :source1]
  port :serial => [:p, :source10]
  port [:c, :irq_timer] => :timer
  port [:c, :irq_software] => :soft
  port [:p, :irq_external] => :external
  port [:c, :read_data] => :local_result
  port [:p, :read_data] => :external_result
  behavior do
    flags <= cat(lit(0, width: 22), external, lit(0, width: 1), timer,
                 lit(0, width: 1), timer, lit(0, width: 1), soft,
                 lit(0, width: 3))
    value <= local_result | external_result
  end
end

def store(dev, addr, value)
  edge(dev, mem_write: 1, mem_read: 0, addr: addr, write_data: value)
  drive(dev, mem_write: 0)
end

c = RV::Clint
p = RV::Plic
dev = BoardEvents.new('devices')
edge(dev, rst: 1)
drive(dev, rst: 0, funct3: 2)
store(dev, c::MTIMECMP_LOW_ADDR, 4)
store(dev, c::MTIMECMP_HIGH_ADDR, 0)
store(dev, c::MSIP_ADDR, 1)
raise unless dev.get_output(:flags) == 8
edge(dev)
raise unless dev.get_output(:flags) == 0xa8
store(dev, c::MSIP_ADDR, 0)
store(dev, c::MTIMECMP_HIGH_ADDR, 0xffff_ffff)
raise unless dev.get_output(:flags).zero?

store(dev, p::PRIORITY_1_ADDR, 2)
store(dev, p::PRIORITY_10_ADDR, 2)
store(dev, p::SENABLE_ADDR, (1 << 10) | (1 << 1))
store(dev, p::STHRESHOLD_ADDR, 2)
edge(dev, disk: 1, serial: 1)
drive(dev, disk: 0, serial: 0)
raise unless dev.get_output(:flags).zero?
store(dev, p::STHRESHOLD_ADDR, 1)
[1, 10].each do |id|
  drive(dev, mem_read: 1, addr: p::SCLAIM_COMPLETE_ADDR)
  raise unless sample(dev, :flags, :value) == [0x200, id]
  edge(dev)
  raise unless dev.get_output(:flags).zero?
  store(dev, p::SCLAIM_COMPLETE_ADDR, id)
end
raise unless dev.get_output(:flags).zero?
puts 'timer at 4, priority tie resolved as 1 then 10'
