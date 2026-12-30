require_relative 'change'

# CALL becomes three bytes long: C0, high, low. There are two new states,
# so that both halves of the address go on the stack and come off it.
PUSH_HI = 0x0e
POP_HI = 0x0f
change('12_cpu.rb', 'LongCalls', [
  ['0xc0 => 2, ', ''],
  ['0xf9 => 3, 0xfa => 3', '0xf9 => 3, 0xfa => 3, 0xc0 => 3'],
  ['OPERAND2 => mux(far, POINT_HI, EXECUTE)',
   'OPERAND2 => mux(far, POINT_HI, mux(stops | refuse, HALT, ' \
   'mux(calls, PUSH, EXECUTE)))'],
  ["      PUSH => EXECUTE,\n      POP => EXECUTE,\n",
   "      PUSH => PUSH_HI,\n      PUSH_HI => EXECUTE,\n" \
   "      POP => POP_HI,\n      POP_HI => EXECUTE,\n"],
  ['(calls & (sp == 0)) | (returns & (sp == 0xff))',
   '(calls & (sp < 2)) | (returns & (sp >= 0xfe))'],
  ['mux(returns, data, mux(', 'mux(returns, cat(hi, lo), mux('],
  ['PUSH => sp, POP => sp + lit(1, width: 8),',
   'PUSH => sp, PUSH_HI => sp, POP => sp + lit(1, width: 8), ' \
   'POP_HI => sp + lit(1, width: 8),'],
  ['(state == READ_FAR) | (state == POP)
    mem_read_en',
   '(state == READ_FAR) | (state == POP) | (state == POP_HI)
    mem_read_en'],
  ['(state == WRITE_FAR) | (state == PUSH)',
   '(state == WRITE_FAR) | (state == PUSH) | (state == PUSH_HI)'],
  ['mux(state == PUSH, pc[7..0], acc)',
   'case_select(state, {PUSH => pc[7..0], PUSH_HI => pc[15..8]}, default: acc)'],
  ['hi <= mux(state == POINT_HI,',
   'hi <= mux((state == POINT_HI) | (state == POP),'],
  ['lo <= mux(state == POINT_LO,',
   'lo <= mux((state == POINT_LO) | (state == POP_HI),'],
  ['mux(state == PUSH, sp - 1, mux(state == POP, sp + 1, sp))',
   'mux((state == PUSH) | (state == PUSH_HI), sp - 1, ' \
   'mux((state == POP) | (state == POP_HI), sp + 1, sp))']
])
# The program from Chapter 12 that came back to the wrong page.
memory = fill(0 => [0xf9, 0x01, 0x10], 0x0110 => [0xc0, 0x02, 0x40, 0xf0],
              0x0240 => [0xa0, 0x77, 0xd0])
log = run(LongCalls.new, memory)
route = log.select { |row| row[0] == FETCH }.map { |row| row[2] }
raise "went #{route}" unless route == [0, 0x0110, 0x0240, 0x0242, 0x0113]
puts 'ok'
