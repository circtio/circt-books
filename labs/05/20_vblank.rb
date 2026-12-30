require_relative '20_frames'

with_system(*InterruptImage.images) do |sys|
  advance_to(sys, 66_107)
  frame(sys, 1, 2)
  advance_to(sys, 70_224)
  sys.inject_key(0)
  advance_to(sys, 136_331)
  frame(sys, 2, 2)
  advance_to(sys, 136_500)
  expected = [0x10e, 0xfffe, 0xe4, true]
  pins = sys.cpu_state.values_at(:pc, :sp, :a, :halted)
  raise pins.inspect unless pins == expected
  raise 'pending' unless sys.sim.peek('gb_core__if_r') == 0x10
  raise 'BGP' unless sys.sim.peek('gb_core__video_unit__bgp') == 0xe4
  advance_to(sys, 140_448)
  sys.release_key(0)
  advance_to(sys, 210_672)
  frame(sys, 3, 0)
  raise 'handler' unless sys.sim.peek('gb_core__video_unit__bgp') == 0xe6
  advance_to(sys, 280_896)
  frame(sys, 4, 2)
end
