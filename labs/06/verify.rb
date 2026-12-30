require 'circt/examples/riscv'
require 'circt/sim/gates'
unit = CIRCT::Examples::RISCV::Pipeline::HazardUnit
ir = CIRCT::Synth::Lower.from_components([unit.new('dut')], name: 'hazards')
all = (1 << 64) - 1
load = all ^ ((1 << 32) - 1)
words = Array.new(32) { |n| Array.new(64, n) }
source = Array.new(64) { |i| i & 31 }
sim = CIRCT::Sim::Native::Netlist::Simulator.new(ir, backend: :interpreter)
begin
  raise 'unexpected state' unless sim.native? && ir.dffs.empty?
  sim.poke('dut.id_rs1_addr', source)
  sim.poke('dut.ex_mem_read', load)
  count = 0
  [0, all].repeated_permutation(2) do |branch, jump|
    sim.poke('dut.branch_taken', branch)
    sim.poke('dut.jump', jump)
    redirect = branch | jump
    32.times do |rd|
      sim.poke('dut.ex_rd_addr', words[rd])
      32.times do |rs2|
        sim.poke('dut.id_rs2_addr', words[rs2])
        conflict = rd == rs2 ? load : 1 << (32 + rd)
        conflict = 0 if rd.zero?
        stall = conflict & ~redirect
        want = [stall, redirect, redirect | conflict]
        64.times do |mem|
          sim.poke('dut.mem_rd_addr', words[mem & 31])
          sim.poke('dut.mem_mem_read', mem < 32 ? 0 : all)
          sim.evaluate
          got = %w[stall flush_if_id flush_id_ex].map { |p| sim.peek("dut.#{p}") }
          raise [branch, jump, rd, rs2, mem, got, want].inspect if got != want
          count += 64
        end
      end
    end
  end
  raise unless count == 2**24
  puts "#{count} vectors, #{ir.gates.size} gates"
ensure
  sim.close
end
