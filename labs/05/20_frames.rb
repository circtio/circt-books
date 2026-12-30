require_relative '19_interrupt'
require './examples/gameboy/utilities/runners/headless_runner'

def with_system(boot, cart)
  ENV['RSPEC_QUIET_OUTPUT'] = '1'
  sys = GB::HeadlessRunner.new(mode: :ir, sim: :compile).runner
  raise 'Game Boy capture required' unless sys.native? && sys.sim.gameboy_mode?
  sys.load_rom(cart)
  sys.load_boot_rom(boot)
  sys.reset
  yield sys
ensure
  sys&.close
end

def advance_to(sys, step)
  delta = step - sys.cycle_count
  raise 'past checkpoint' if delta < 0
  sys.run_steps(delta) if delta > 0
  raise 'short run' unless sys.cycle_count == step
end

def frame(sys, number, shade)
  image = sys.read_framebuffer
  raise 'frame' unless sys.frame_count == number && image.length == 144
  image.each_with_index do |row, line|
    raise "line #{line}" unless row == [shade, 3] * 80
  end
  puts "frame #{number} #{image.flatten.tally}"
end

if $PROGRAM_NAME == __FILE__
  with_system(*Diagnostic.images) do |sys|
    {12 => [3, 0], 408 => [11, 0x55], 516 => [0x106, 0xef]}.each do |n, pair|
      advance_to(sys, n)
      raise "CPU #{n}" unless sys.cpu_state.values_at(:pc, :a) == pair
    end
    advance_to(sys, 66_106)
    raise "early frame" unless sys.frame_count == 0
    probes = sys.debug_state.values_at(:video_lcdc, :video_h_cnt, :video_v_cnt)
    raise probes.inspect unless probes == [0x91, 113, 143]
    advance_to(sys, 66_107)
    frame(sys, 1, 2)
    advance_to(sys, 70_224)
    sys.inject_key(0)
    advance_to(sys, 140_448)
    frame(sys, 2, 0)
    sys.release_key(0)
    advance_to(sys, 210_672)
    frame(sys, 3, 0)
    raise "spin" unless sys.cpu_state.values_at(:pc, :a) == [0x10f, 0xe4]
  end
end
