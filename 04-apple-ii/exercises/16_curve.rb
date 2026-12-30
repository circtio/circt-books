require_relative '../labs/16_board'
require_relative '../labs/16_tint'
require_relative '../labs/13_monitor_rom'
require_relative '../labs/12_typing'
require_relative 'texts'
texts_from('15_plot.rb', 'PLOT_ROM', 'CURVE', 'curve_rom')

class Desk
  # How many places in the first 160 rows are white, and how many colored?
  def tally
    places = rows.first(160).flat_map { |row| paint(row).each_slice(3).to_a }
    white = places.count([255, 255, 255])
    "#{white} white, #{places.count { |rgb| rgb.uniq.length > 1 }} colored"
  end
end

desk = Desk.new(AppleII, {rom__bytes: curve_rom}, KEYS_UP)
desk.pictures(30)
desk.save('ex_curve')
puts "as it was: #{desk.tally}"

# Two dots next to each other in every row
CURVE.sub!(/^ *INX\n *BNE CURVE\n/, <<~'END')
          INX
          LDA HEIGHTS-1,X
          JSR PLOT
          TXA
          BNE CURVE
END
desk.switch_on({rom__bytes: curve_rom}, KEYS_UP)
desk.pictures(34)
desk.save('ex_curve_white')
puts "with two dots: #{desk.tally}"
