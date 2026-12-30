require_relative 'pins'

UART = 0x1000_0000

def echo(base = UART)
  raise 'base must be page aligned' unless (base & 0xfff).zero?
  [
    A.lui(11, base >> 12),
    A.lbu(1, 11, 5),
    A.andi(1, 1, 1),
    A.beq(1, 0, -8),
    A.lbu(10, 11, 0),
    A.lbu(1, 11, 5),
    A.andi(1, 1, 32),
    A.beq(1, 0, -8),
    A.sb(10, 11, 0),
    A.jal(0, -32)
  ]
end

if __FILE__ == $PROGRAM_NAME
  echo.each_with_index do |word, i|
    puts format('%02x  %08x  %s', i * 4, word, [word].pack('V').unpack1('H*'))
  end
  raise unless echo[1] == 0x0055_c083 && echo[8] == 0x00a5_8023
  raise unless echo.pack('V*').bytesize == 40
end
