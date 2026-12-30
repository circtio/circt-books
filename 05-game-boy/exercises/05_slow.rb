require_relative '../labs/04_land'
require_relative '../labs/04_picture'
require_relative '../labs/05_screen'
require_relative '../../04-apple-ii/labs/03_change'

# A slow memory: every stage of the fetcher takes twice as long.
slow = change('../../05-game-boy/labs/05_screen.rb', 'Screen', 'Slow', {
  "  wire :moves\n" => "  wire :moves\n  wire :half\n",
  'queue_low: 0, queue_high: 0, left' => 'half: 0, queue_low: 0, queue_high: 0, left',
  "    stage <= mux(begins | loads, lit(0, width: 3),\n             mux(stage == 6, stage, stage + 1))" =>
    "    half <= ~half & ~begins & ~loads\n    stage <= mux(begins | loads, lit(0, width: 3),\n             mux((stage == 6) | ~half, stage, stage + 1))"
})
desk = Pocket.new(picture_machine(:Picture, slow), {video__bytes: land_memory}, {bgp: 0xe4})
desk.pictures(2)
right = Pocket.new(picture_machine(:Usual, Screen), {video__bytes: land_memory}, {bgp: 0xe4})
right.pictures(2)
puts "the same picture: #{desk.rows == right.rows}"
[desk, right].each do |d|
  d.run(1) until d.look(:tick) == 80
  ticks = 1
  ticks += 1 while d.run(1) && d.look(:screen__drawing) == 1
  puts "#{ticks} ticks for a line"
end
