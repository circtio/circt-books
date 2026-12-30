require_relative '../../labs/01/04_pins'

class ParityOf < CIRCT::Component
  input :data, width: 9
  output :odd

  behavior do
    odd <= data[0] ^ data[1] ^ data[2] ^ data[3] ^ data[4] ^
           data[5] ^ data[6] ^ data[7] ^ data[8]
  end
end

sender = ParityOf.new
receiver = ParityOf.new
256.times do |byte|
  drive(sender, data: byte)
  message = byte + 256 * sender.get_output(:odd)
  drive(receiver, data: message)
  check(receiver, odd: 0)
  9.times do |i|
    drive(receiver, data: message ^ 2**i)
    check(receiver, odd: 1)
    9.times do |j|
      drive(receiver, data: message ^ 2**i ^ 2**j)
      check(receiver, odd: 0)
    end
  end
end
puts 'one changed bit is always noticed, two never are'
