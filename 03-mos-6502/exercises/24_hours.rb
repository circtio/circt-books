require_relative 'on_model'

source = File.read(File.join(__dir__, '../labs/24_program.rb')).sub(/^require_relative.*$/, '')

# Hours, and an NMI that sets the clock back to 00:00:00
program = source.dup
program.sub!("  CHANGED = $12\n", "  CHANGED = $12\n  HOURS = $13\n") or raise
program.sub!("          STA MINUTES\n          LDA #\$57", "          STA HOURS\n          LDA #\$59\n          STA MINUTES\n          LDA #\$57") or raise
program.sub!("          LDX SECONDS\n          CLI\n",
             "          LDX SECONDS\n          LDY HOURS\n          CLI\n          PHA\n          TYA\n" \
             "          JSR PAIR\n          LDA #':'\n          STA LETTER\n          PLA\n") or raise
program.sub!("          ADC #0           ; the CMP has left C at 1\n          STA MINUTES\n",
             "          ADC #0           ; the CMP has left C at 1\n          STA MINUTES\n" \
             "          CMP #\$60\n          BNE DONE\n          LDA #0\n          STA MINUTES\n" \
             "          LDA HOURS\n          ADC #0\n          CMP #\$24\n          BNE SAME\n          LDA #0\n" \
             "  SAME:   STA HOURS\n") or raise
program.sub!("  NONE:   RTI              ; nothing to do for an NMI\n",
             "          RTI\n  NONE:   PHA\n          LDA #0\n          STA HOURS\n          STA MINUTES\n" \
             "          STA SECONDS\n          INC CHANGED\n          PLA\n          RTI\n") or raise
eval(program)

require_relative '../labs/23_cpu'
require_relative '../labs/08_fast'
board = File.read(File.join(__dir__, '../labs/24_board.rb'))
eval(board[board.index('class Ram')..].split('if $PROGRAM_NAME')[0])

with_simulator(Computer) do |s|
  s.poke(:button_n, 1).poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate
  page = ''
  7_500.times do |i|
    s.poke(:button_n, i.between?(5_500, 5_600) ? 0 : 1).evaluate
    page << s.peek(:letter).chr if s.peek(:fresh) == 1
    s.step(:clk).evaluate
  end
  puts page
end
