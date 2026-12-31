require_relative '04_model'
require_relative '07_table'
require_relative '07_cpu'

bytes, names = assemble(<<~END)
          la   s0, BOX
          li   t0, 0x12345678
          sw   t0, 0(s0)
          sh   t0, 4(s0)
          sb   t0, 7(s0)
          lb   a0, 3(s0)
          lh   a1, 0(s0)
          lw   a2, 4(s0)
          li   t1, 0x89
          sb   t1, 0(s0)
          lb   a3, 0(s0)
          lbu  a4, 0(s0)
          lh   a5, 0(s0)
          lhu  a6, 0(s0)
  BOX:    .word 0, 0
END

bench = Bench.new(Cpu, bytes)
printf "BOX is %08x\n", names['BOX']
until bench.look(:done_pc) == names['BOX'] - 4
  store = bench.inside(:d_store) == 1
  row = [bench.inside(:d_addr), bench.inside(:d_mask), bench.inside(:d_out)]
  _, rd, value = bench.step
  if store
    printf "write  %08x  lanes %04b  %08x\n", *row
  else
    printf "%-6s %08x\n", NAMES[rd], value
  end
end
bench.step
printf "BOX: %08x %08x\n", bench.word(names['BOX']), bench.word(names['BOX'] + 4)
