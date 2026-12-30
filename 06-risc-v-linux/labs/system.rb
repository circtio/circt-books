require_relative 'monitor'
require_relative 'port'
require 'tmpdir'

class EchoComputer < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :rx_data, width: 8
  input :rx_valid
  output :rx_accept
  output :tx_valid
  output :tx_data, width: 8
  output :pc, width: 32
  output :fault
  output :reply, width: 32
  output :status_reg, width: 32
  output :store_count, width: 16
  output :store_pc, width: 32
  output :store_byte, width: 8
  wire :slot, width: 4
  wire :inst, width: 32
  wire :low
  wire :none, width: 32
  wire :reg_id, width: 5
  wire :bad_access
  instance :cpu, ObservedCPU
  instance :terminal, PolledPort
  memory :code, depth: 16, width: 32, initial: echo + [0] * 6, readonly: true
  async_read :inst, from: :code, addr: :slot

  port :clk => [[:cpu, :clk], [:terminal, :clk]]
  port :rst => [[:cpu, :rst], [:terminal, :rst]]
  port :low => %i[irq_timer irq_external irq_software].map { |p| [:cpu, p] }
  %i[inst_ptw_pte1 inst_ptw_pte0 data_ptw_pte1 data_ptw_pte0].each do |p|
    port :none => [:cpu, p]
  end
  port :reg_id => [:cpu, :debug_reg_addr]
  port [:cpu, :inst_addr] => :pc
  port :inst => [:cpu, :inst_data]
  port [:cpu, :data_addr] => [:terminal, :addr]
  port [:cpu, :data_wdata] => [:terminal, :write_data]
  port [:cpu, :data_we] => [:terminal, :mem_write]
  port [:cpu, :data_re] => [:terminal, :mem_read]
  port [:cpu, :data_funct3] => [:terminal, :funct3]
  port [:terminal, :read_data] => [:cpu, :data_rdata]
  port [:terminal, :fault] => :bad_access
  %i[rx_valid rx_data].each { |p| port p => [:terminal, p] }
  %i[rx_accept tx_valid tx_data].each { |p| port [:terminal, p] => p }
  %i[store_pc store_count store_byte].each { |p| port [:cpu, p] => p }

  port [:terminal, :read_data] => :reply
  port [:cpu, :debug_x1] => :status_reg

  behavior do
    reg_id <= lit(0, width: 5)
    low <= lit(0, width: 1)
    none <= lit(0, width: 32)
    slot <= pc[5..2]
    bad_fetch = (pc >= lit(40, width: 32)) | (pc[1..0] != lit(0, width: 2))
    fault <= bad_access | bad_fetch
  end
end

design = CIRCT.compile(EchoComputer, frontend: :ruby)
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :jit, cache: dir) do |s|
    s.poke(:clk, 0).poke(:rst, 1).poke(:rx_valid, 0).poke(:rx_data, 0)
    s.step(:clk)
    s.poke(:rst, 0)
    sent, received, pcs = [], [], []
    3000.times do |i|
      available = i >= 3 && sent.size < 256
      s.poke(:rx_valid, available ? 1 : 0)
      s.poke(:rx_data, available ? sent.size : 0)
      s.poke(:clk, 0)
      watch = %i[pc status_reg reply fault]
      cycles = s.cycle
      views = Array.new(4) do
        s.evaluate
        watch.map { |k| s.peek(k) }
      end
      raise 'clock advanced' unless s.cycle == cycles
      raise 'unstable' unless views[-1] == views[-2]
      p [i, *views.last] if i < 8
      pc = s.peek(:pc)
      pcs << pc if i < 14
      s.expect(:fault, 0)
      s.poke(:clk, 1).commit
      if s.peek(:rx_accept) == 1
        raise 'unexpected receive' unless available
        sent << sent.size
      end
      if s.peek(:tx_valid) == 1
        raise 'store PC' unless pc == 32
        byte = s.peek(:tx_data)
        raise 'order' unless received.size < sent.size && byte == received.size
        raise 'timing' unless i == 11 + 9 * byte
        received << byte
        puts "step #{i} byte #{byte}" if [0, 1, 255].include?(byte)
      end
      s.expect(:store_count, received.size)
    end
    p pcs
    raise 'path' unless pcs == [0, 4, 8, 12, 4, 8, 12, 16, 20, 24, 28, 32, 36, 4]
    raise 'stream' unless sent == (0..255).to_a && received == sent
    s.expect(:store_pc, 32).expect(:store_byte, 255)
    puts '256 bytes echoed once in order'
  end
end
