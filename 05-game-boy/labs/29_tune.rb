require_relative '27_listen'
require_relative '29_notes'

desk = console(TUNE, pins: {keys: 0})
samples = desk.listen((ARGV[0] || 3100).to_i)
write_wav('pictures/29_tune.wav', samples)
note = 12 * RATE / 64
puts "left:  #{loudness(samples.map { |l, _| [l] }, 32)}"
puts "right: #{loudness(samples.map { |_, r| [r] }, 32)}"
puts "note 4: #{pitch(samples[3 * note + 900, 4000].map { |l, _| [l] })}, should be 523.3"
