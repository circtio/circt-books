require_relative 'board'

class AudioAdapter < CIRCT::HDL::Component
  input :clk
  input :speaker
  input :cassette
  output :sample, width: 8
  output :pwm
  output :enabled
  instance :mix, Apple::AudioMixer
  instance :pulse_out, Apple::AudioPWM
  port :speaker => [:mix, :speaker]
  port :cassette => [:mix, :cassette_in]
  port [:mix, :audio_out] => :sample
  port :sample => [:pulse_out, :audio]
  port :clk => [:pulse_out, :clk]
  port [:pulse_out, :aud_pwm] => :pwm
  port [:pulse_out, :aud_sd] => :enabled
end

if __FILE__ == $PROGRAM_NAME
  lab = AppleBench.new([0x2c, 0x30, 0xc0, 0x2c, 0x3f, 0xc0, 0x4c, 6, 2])
  changes = []
  lab.run(210) do |t, board|
    state = [probe(board, :speaker_select_latch), board.get_output(:speaker)]
    changes << [t, *state] if changes.empty? || changes.last.drop(1) != state
  end
  p changes
  raise 'strobe' unless changes.map(&:last).chunk(&:itself).map(&:first) ==
                        [0, 1, 0]
  out = AudioAdapter.new('levels')
  drive(out, clk: 0, speaker: 0, cassette: 1)
  counts = 2.times.map do |period|
    256.times.sum do |tick|
      drive(out, speaker: 1, cassette: 0) if period == 0 && tick == 32
      pulse(out, :clk)
      raise 'disabled' unless out.get_output(:enabled) == 1
      out.get_output(:pwm)
    end
  end
  p counts
  raise 'latched audio' unless counts == [64, 192]

  endpoints = [0, 1, 255].map do |sample|
    c = Apple::AudioPWM.new('test')
    drive(c, clk: 0, audio: sample)
    256.times.sum { pulse(c, :clk); c.get_output(:aud_pwm) }
  end
  p endpoints
  raise 'limits' unless endpoints == [1, 1, 255]
end
