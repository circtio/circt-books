require_relative 'change'

# A7 and its relations load A and X.
decoder = change('09_decoder.rb', 'Decoder65', 'DecoderLax', [
  ['main = local(:main, code[1..0] == 1, width: 1)',
   "lax = local(:lax, (code[1..0] == 3) & (code[7..5] == 5) & ((code[4..2] == 1) | (code[4..2] == 3) | (code[4..2] == 0) | (code[4..2] == 4) | (code[4..2] == 5) | (code[4..2] == 7)), width: 1)\n" \
   "    main = local(:main, (code[1..0] == 1) | lax, width: 1)"],
  ['way <= mux(code[1..0] == 3, IMPLIED, how)', 'way <= mux((code[1..0] == 3) & ~lax, IMPLIED, how)'],
  ['by_y <= (main & ((bbb == 4) | (bbb == 6)))', 'by_y <= (main & ((bbb == 4) | (bbb == 6))) | (lax & code[4])'],
  ['to_x <= loads_x | dex', 'to_x <= loads_x | lax | dex']
])
type = change('20_cpu.rb', 'CPU6502', 'CPULax', [['instance :decoder, Decoder65', 'instance :decoder, DecoderLax']])
with_simulator(type) do |s|
  bench = Bench.new(s, fill(assemble(<<~'END')), irq_n: 1, nmi_n: 1)
          .ORG $0200
          .BYTE $A7, $20
          STA $40
          STX $41
          .ORG $0020
          .BYTE $77
          .ORG $FFFC
          .WORD $0200
  END
  4.times { bench.step }
  puts bench.memory[0x40, 2].map { |byte| format('%02X', byte) }.join(' ')
end
puts "and the 151? #{same?(type, {irq_n: 1, nmi_n: 1})}"
