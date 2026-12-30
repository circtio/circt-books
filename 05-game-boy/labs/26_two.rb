require_relative '29_board'
require_relative '17_console'

# Two consoles and a cable
class Pair < CIRCT::Component
  input :clk
  input :rst
  input :keys, width: 8
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  %i[boy other].each { |name| instance name, GameBoy }
  instance :cart, Cartridge
  instance :other_cart, Cartridge
  port :keys => [[:boy, :keys], [:other, :keys]]
  %i[dot shift latch top].each { |name| port [:boy, name] => name }
  {boy: :cart, other: :other_cart}.each do |boy, cart|
    port :clk => [[boy, :clk], [cart, :clk]]
    port :rst => [[boy, :rst], [cart, :rst]]
    {bus: :addr, bus_we: :we, from_cpu: :din}.each do |from, to|
      wire :"#{boy}_#{from}", width: {bus: 16, bus_we: 1, from_cpu: 8}[from]
      port [boy, from] => :"#{boy}_#{from}"
      port :"#{boy}_#{from}" => [cart, to]
    end
    wire :"#{boy}_from_cart", width: 8
    port [cart, :dout] => :"#{boy}_from_cart"
    port :"#{boy}_from_cart" => [boy, :from_cart]
  end

  # The cable crosses over: what goes out here comes in there.
  {boy: :other, other: :boy}.each do |here, there|
    {link_out: :link_in, link_clock_out: :link_clock_in}.each do |out, into|
      wire :"#{here}_#{out}"
      port [here, out] => :"#{here}_#{out}"
      port :"#{here}_#{out}" => [there, into]
    end
  end
end

SWAP_BYTE = <<~'END'
          .ORG $100
          LD A,MINE
          LDH ($01),A
          LD A,HOW         ; 81: I give the clock. 80: I wait for it.
          LDH ($02),A
  WAIT:   LDH A,($02)
          BIT 7,A
          JR NZ,WAIT
          LDH A,($01)
          LD ($C000),A
  STOP:   JR STOP
END

if $PROGRAM_NAME == __FILE__
  program = ->(mine, how) { asm(SWAP_BYTE, {'MINE' => mine, 'HOW' => how}) }
  desk = Pocket.new(Pair, {boy__boot__bytes: quick_boot, other__boot__bytes: quick_boot,
                           cart__rom: program.(0x35, 0x81),
                           other_cart__rom: program.(0xca, 0x80)}, {keys: 0})
  got = {}
  cycles = 0
  until got.length == 2
    %i[boy other].each do |name|
      if desk.look(:"#{name}__cpu__wr") == 1 && desk.look(:"#{name}__cpu__addr_out") == 0xc000
        got[name] = desk.look(:"#{name}__cpu__data_out")
      end
    end
    desk.run(4)
    cycles += 1
  end
  got.each { |name, byte| puts "#{name} got #{format('%02X', byte)}" }
  raise 'wrong' unless got == {boy: 0xca, other: 0x35}
  puts "after #{cycles} cycles"
end
