require_relative '29_board'
require_relative '17_console'

RATE = 32_768

class Pocket
  # Listen for some milliseconds: a pair of numbers for the two
  # loudspeakers, every 128 ticks.
  def listen(milliseconds)
    (milliseconds * RATE / 1000).round.times.map do
      run(128)
      [look(:boy__left), look(:boy__right)]
    end
  end
end

def write_wav(name, samples)
  # A capacitor in front of the headphones takes away the middle.
  middle = [0.0, 0.0]
  data = samples.flat_map do |pair|
    pair.each_with_index.map do |value, i|
      middle[i] += (value - middle[i]) * 0.004
      ((value - middle[i]) * 60).round.clamp(-32_768, 32_767)
    end
  end.pack('s<*')
  header = ['RIFF', 36 + data.length, 'WAVE', 'fmt ', 16, 1, 2, RATE,
            RATE * 4, 4, 16, 'data', data.length]
  File.binwrite(name, header.pack('A4VA4A4VvvVVvvA4V') + data)
  puts "saved #{name}"
end

# How many times in a second does it go up?
def pitch(samples)
  sums = samples.map(&:sum)
  middle = (sums.min + sums.max) / 2.0
  ups = (1...sums.length).select { |i| sums[i - 1] <= middle && sums[i] > middle }
  return 0 if ups.length < 2

  ((ups.length - 1) * RATE.to_f / (ups.last - ups.first)).round(1)
end

# Print the loudness as a row of signs, one for each part
def loudness(samples, parts)
  samples.each_slice(samples.length / parts).map do |part|
    sums = part.map(&:sum)
    format('%2d', (sums.max - sums.min) / 16)
  end.join(' ')
end

# Set some of the registers, then stop.
def play(registers)
  lines = registers.map { |box, byte| " LD A,#{byte}\n LDH ($#{format('%02X', box)}),A\n" }
  start = " .ORG $100\n LD A,$80\n LDH ($26),A\n LD A,$77\n LDH ($24),A\n" \
          " LD A,$FF\n LDH ($25),A\n"
  desk = console(start + lines.join + "STOP: JR STOP\n", pins: {keys: 0})
  desk.run(4 * (100 + 6 * registers.length))
  desk
end
