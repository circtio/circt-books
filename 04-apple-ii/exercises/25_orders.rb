require_relative '../labs/25_start'

# Sector n + 1 stands so many places behind sector n.
def order_with(step)
  places = Array.new(16)
  at = 0
  16.times do |sector|
    at = (at + 1) % 16 while places[at]
    places[at] = sector
    at = (at + step) % 16
  end
  places
end

def loading_time(step)
  bytes, place = program_of(FIRST_PROGRAM, 48)
  parts = {rom__bytes: rom_of(FULL_ROM), disk__program: boot_card,
           drive__surface: starting_disk(bytes, place: place, order: order_with(step))}
  desk = Desk.new(AppleII, parts, KEYS_UP)
  time = 0
  until desk.look(:switches__speaker) == 1 || time > 4500
    desk.run(143_180)
    time += 10
  end
  time
end

step = ARGV[0].to_i
if step.between?(1, 15)
  puts "#{step} places later: #{order_with(step).join(' ')}: #{loading_time(step)} ms"
else
  puts 'usage: 25_orders.rb, and how many places later the next sector comes'
end
