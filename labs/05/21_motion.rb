require_relative '20_frames'
require_relative '21_cartridge'

def scene_at(sys, step, number, x)
  advance_to(sys, step)
  line = sys.debug_state.fetch(:video_v_cnt)
  raise 'capture outside blank' unless (144..153).cover?(line)
  raise 'frame number' unless sys.frame_count == number
  state = sys.cpu_state.values_at(:pc, :sp, :b, :c, :halted)
  raise state.inspect unless state == [0x1ce, 0xfffe, 0xff, 0xec, true]
  image = sys.read_framebuffer
  raise 'height' unless image.size == 144
  image.each_with_index do |row, y|
    expected = [2, 3] * 80
    expected[x, 8] = [1] * 8 if (24...32).cover?(y)
    raise "frame #{number} line #{y}" unless row == expected
  end
  puts "frame #{number} at #{step}, line #{line}, object x=#{x}"
end

with_system(*Motion.images) do |sys|
  advance_to(sys, 6400)
  raise 'timer' unless sys.sim.peek('gb_core__if_r') == 4
  audio = %w[audio_l audio_r].map { |p| sys.sim.peek(p) }
  raise audio.inspect unless audio == [1792, 0]

  advance_to(sys, 10_000)
  state = sys.cpu_state.values_at(:pc, :sp, :b, :c)
  raise state.inspect unless state == [0xff89, 0xfffc, 0xff, 0xec]
  raise 'transfer' unless sys.sim.peek('gb_core__video_unit__dma_cnt') == 341
  raise 'DMA' unless sys.sim.peek('gb_core__video_unit__dma_active') == 1
  advance_to(sys, 10_400)
  raise 'display' unless sys.debug_state.fetch(:video_lcdc) == 0x93

  scene_at(sys, 80_000, 1, 8)
  sys.inject_key(0)
  advance_to(sys, 147_000)
  raise 'nested stack' unless sys.cpu_state.fetch(:sp) == 0xfffa
  scene_at(sys, 149_000, 2, 8)
  sys.release_key(0)
  scene_at(sys, 218_000, 3, 9)
  scene_at(sys, 288_000, 4, 9)
end
