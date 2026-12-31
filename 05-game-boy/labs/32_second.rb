require_relative '29_board'
require_relative '17_console'
require_relative '30_game'
require 'stringio'
require 'circt/examples/gameboy'
require File.expand_path('examples/gameboy/utilities/runners/headless_runner')

# The Game Boy that comes with circt: somebody else's design, from the
# same documents
class Theirs
  def initialize(boot, cart)
    # It tells us a lot while it starts. We don't need that here.
    $stdout = StringIO.new
    @runner = RHDL::Examples::GameBoy::HeadlessRunner.new(mode: :ir, sim: :jit).runner
    @runner.load_rom(cart)
    @runner.load_boot_rom(boot)
    @runner.reset
  ensure
    $stdout = STDOUT
  end

  def pictures(n)
    goal = @runner.frame_count + n
    @runner.run_steps(1000) until @runner.frame_count >= goal
  end

  def key(number, down) = down ? @runner.inject_key(number) : @runner.release_key(number)
  def rows = @runner.read_framebuffer
end

if $PROGRAM_NAME == __FILE__
  theirs = Theirs.new(quick_boot, game)
  ours = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: game}, {keys: 0})
  theirs.pictures(12)
  ours.pictures(12)
  picture = theirs.rows
  lines = ours.rows.zip(picture).each_with_index.select { |(a, b), _| a != b }
  puts "different lines: #{lines.map(&:last).minmax.join(' to ')}"

  # That's the bat. Its wings move every eight pictures, so wait for them.
  waited = 0
  until ours.rows == picture || waited == 16
    ours.pictures(1)
    waited += 1
  end
  puts "after #{waited} more: #{ours.rows == picture ? 'the same' : 'still different'}"
end
