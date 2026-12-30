require_relative 'change'

change('08_cpu.rb', 'Skips', [
  ["  wire :load_pc\n", "  wire :load_pc\n  wire :skips\n"],
  ["    # The controller\n",
   "    skips <= (state == DECODE) & (length == 3) & ~jumps\n"],
  ['DECODE => mux(length == 1, work, OPERAND1),',
   'DECODE => mux(skips, FETCH, mux(length == 1, work, OPERAND1)),'],
  ['pc <= mux(step, pc + 1, mux(load_pc, target, pc))',
   'pc <= mux(skips, pc + 2, mux(step, pc + 1, mux(load_pc, target, pc)))']
])
times = assemble(<<~END)
          JMP start
          AT 0x20
  start:  LDI 1
          STA 13
          LDI 0
          STA 11
  again:  LDA 10
          JZ done
          LDA 11
          ADD 12
          STA 11
          LDA 10
          SUB 13
          STA 10
          JMP again
  done:   HLT
END
slow = fill(0 => times, 10 => [3, 0, 7, 0])
fast = slow.dup
before = run(CPU.new, slow).length
after = run(Skips.new, fast).length
raise 'different answers' unless slow == fast && fast[11] == 21
puts "#{before} cycles before, #{after} after", 'ok'
