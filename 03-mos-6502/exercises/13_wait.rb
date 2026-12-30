require_relative 'on_model'

_, cycles = on_model(<<~'END')
          .ORG $0200
          LDY #123         ; 2
  OUTER:  LDX #161         ; 2
  INNER:  DEX              ; 2
          BNE INNER        ; 3, or 2 the last time
          NOP              ; 2
          DEY              ; 2
          BNE OUTER        ; 3, or 2 the last time
  STOP:   JMP STOP
END
puts "#{cycles - 3} cycles"
raise 'not exact' if cycles - 3 != 100_000
