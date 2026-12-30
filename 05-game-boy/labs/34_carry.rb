require_relative '34_board'
require_relative '33_panel'
require_relative '17_console'

# Put 2048 bytes into the picture memory, by hand or with the carrier.
def carry(how)
  program = <<~END
            .ORG $100
            LD A,1
            LD ($C000),A
            #{how}
            XOR A
            LD ($C000),A
    STAY:   JR STAY
            .ORG $1000
    #{(0...128).map { |i| ' .BYTE ' + (0..15).map { |k| (7 * i + k) % 256 }.join(',') }.join("\n")}
  END
  desk = console(program, pins: {keys: 0})
  ticks = 0
  times = []
  received = []
  until times.length == 2
    if desk.look(:boy__video_we) == 1
      received[desk.look(:boy__video_box)] = desk.look(:boy__video_in)
    end
    times << ticks if desk.look(:boy__cpu_we) == 1 && desk.look(:boy__cpu__addr_out) == 0xc000
    desk.run(1)
    ticks += 1
  end
  should = (0...2048).map { |i| (7 * (i / 16) + i % 16) % 256 }
  raise 'wrong bytes' unless received == should

  times[1] - times[0]
end

by_hand = carry(<<~'END')
          LD HL,$1000
          LD DE,$8000
          LD BC,2048
  NEXT:   LD A,(HL+)
          LD (DE),A
          INC DE
          DEC BC
          LD A,B
          OR C
          JR NZ,NEXT
END
carrier = carry(<<~'END')
          LD C,$51
          LD A,$10
          LDH (C),A
          INC C
          XOR A
          LDH (C),A
          INC C
          LDH (C),A
          INC C
          LDH (C),A
          LD A,127         ; 128 blocks
          LDH ($55),A
END
puts "by hand: #{by_hand} ticks, #{(by_hand / 70_224.0).round(2)} pictures"
puts "carrier: #{carrier} ticks, #{(carrier / 70_224.0).round(2)} pictures"
