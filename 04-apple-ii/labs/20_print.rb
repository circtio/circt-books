require_relative '20_board'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '05_letters'

class Desk
  # Let the machine run, and be its printer: a letter every 10 ms
  def print_for(pictures)
    paper = +''
    waited = 0
    (pictures * 17).times do
      run(14_000)
      waited += 1
      next unless look(:printer__printing) == 1 && waited >= 10

      paper << (look(:printer__paper) & 127).chr
      set(:printed, 1)
      run(1)
      set(:printed, 0)
      waited = 0
    end
    paper.tr("\r", "\n")
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {rom__bytes: rom_of(BIG_ROM)}, KEYS_UP)
  desk.pictures(3)
  desk.type("C100.C10D\r")
  desk.type("36:00 C1\r")

  # From now on, everything goes to the printer too.
  paper = desk.print_for(10)
  "300.303\r".each_char do |key|
    desk.type(key)
    paper << desk.print_for(4)
  end
  paper << desk.print_for(30)
  puts 'On the screen:', desk.letters.join("\n").rstrip
  puts 'On paper:', paper
end
