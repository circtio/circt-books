require_relative '03_desk'
require_relative '11_keyboard'

# A pair of hands for our desk
class Desk
  def send_code(code)
    data = 8.times.map { |i| code[i] }
    [0, *data, data.sum.even? ? 1 : 0, 1].each do |bit|
      set(:key_data, bit)
      run(200)
      set(:key_clk, 0)
      run(400)
      set(:key_clk, 1)
      run(200)
    end
  end

  # Press and release the keys that are needed for a text. Give the
  # machine time after each one.
  def type(text, pause: 15_000)
    text.each_char do |letter|
      keys, code = SCAN_CODES.find { |both, _| both.include?(letter) }
      raise "there's no key for #{letter}" unless code

      shift = keys[0] != letter
      send_code(0x12) if shift
      [code, 0xf0, code].each { |byte| send_code(byte) }
      [0xf0, 0x12].each { |byte| send_code(byte) } if shift
      run(pause)
      pictures(1) if letter == "\r"
    end
  end
end

KEYS_UP = {key_clk: 1, key_data: 1}
