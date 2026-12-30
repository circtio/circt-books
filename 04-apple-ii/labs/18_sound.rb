require_relative '03_desk'

class Desk
  # Listen for so many cycles. Gives the position of the loudspeaker,
  # 0 or 1, in each of them.
  def listen(cycles)
    cycles.times.map do
      run(14)
      look(:speaker)
    end
  end
end

RATE = 22_050

# Our ears, and the loudspeaker, only notice the average over a while.
def samples(positions)
  each = 1_020_484.0 / RATE
  (positions.length / each).to_i.times.map do |i|
    part = positions[(i * each).round...((i + 1) * each).round]
    part.sum.fdiv(part.length)
  end
end

# How often does it go out and come back in a second?
def pitch(positions)
  moves = positions.each_cons(2).count { |a, b| a != b }
  moves / 2.0 * 1_020_484 / positions.length
end

def write_wav(name, positions)
  sound = samples(positions).map { |s| ((s - 0.5) * 20_000).round }
  data = sound.pack('s<*')
  header = ['RIFF', 36 + data.length, 'WAVE', 'fmt ', 16, 1, 1, RATE,
            RATE * 2, 2, 16, 'data', data.length]
  File.binwrite(name, header.pack('A4VA4A4VvvVVvvA4V') + data)
  puts "saved #{name}"
end
