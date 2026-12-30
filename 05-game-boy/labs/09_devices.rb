require_relative '02_pins'

def mapper(kind, **pins)
  chip = wire_up(kind, ce: 1, reset: 1, **pins)
  edge(chip)
  drive(chip, reset: 0)
  chip
end

def command(chip, address, byte)
  edge(chip, cpu_addr: address, cpu_di: byte, cpu_wr: 1)
  drive(chip, cpu_wr: 0)
end

two = mapper(GB::MBC2, rom_mask: 15, cart_mbc_type: 6)
command(two, 0x2000, 0x0a)
command(two, 0x2100, 7)
drive(two, cpu_addr: 0xb345)
pins = read(two, :ram_enable, :rom_bank, :ram_addr, :has_battery)
raise pins.inspect unless pins == [1, 7, 0x145, 1]

five = mapper(GB::MBC5, rom_mask: 511, ram_mask: 7, has_ram: 1,
              cart_mbc_type: 0x1e)
command(five, 0x0000, 0x0a)
command(five, 0x2000, 0)
raise 'zero bank' unless five.get_output(:rom_bank).zero?
command(five, 0x3000, 1)
command(five, 0x4000, 0x0b)
pins = read(five, :rom_bank, :ram_bank, :ram_enable, :rumbling)
raise pins.inspect unless pins == [256, 3, 1, 1]

rtc = mapper(GB::MBC3, enable: 1, has_ram: 1, cart_mbc_type: 0x10,
             rom_mask: 127, ram_mask: 3)
command(rtc, 0, 10)
command(rtc, 0x4000, 8)
command(rtc, 0xa000, 12)
command(rtc, 0x6000, 0)
command(rtc, 0x6000, 1)
command(rtc, 0xa000, 13)
drive(rtc, cpu_rd: 1)
pins = read(rtc, :cart_oe, :cram_do, :ram_enable, :rtc_mode)
raise pins.inspect unless pins == [1, 12, 0, 1]

# Host timestamp 101. Backup timestamp 100. Restore day 511, 23:59:59.
edge(rtc, cpu_rd: 0, rtc_time: (1 << 32) | 101)
packed = (511 << 17) | (23 << 12) | (59 << 6) | 59
[100, 0, packed & 0xffff, packed >> 16, 0].each_with_index do |word, i|
  edge(rtc, bk_rtc_wr: 1, bk_addr: i, bk_data: word)
end
edge(rtc, bk_rtc_wr: 0)
command(rtc, 0x6000, 0)
command(rtc, 0x6000, 1)
pins = read(rtc, :rtc_days, :rtc_hours, :rtc_minutes, :rtc_seconds,
            :rtc_overflow)
raise pins.inspect unless pins == [0, 0, 0, 0, 1]
puts 'MBC2 A8, MBC5 bank 256, MBC3 snapshot and day carry passed.'
