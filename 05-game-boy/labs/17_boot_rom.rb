require_relative '07_letters'
require_relative '08_asm'

# What the console does before it looks at the cartridge: clear the
# picture memory, put the letters and a word into it, let the word slide
# down, and hand over at 0100.
BOOT = <<~'END'
          SCY = $42
          LINE = $44
  START:  LD SP,$FFFE
          XOR A
          LD HL,$9FFF
  CLEAR:  LD (HL-),A       ; 8192 boxes, from the top down
          BIT 7,H
          JR NZ,CLEAR

          LD HL,$8010      ; tiles 1 to 10
          LD DE,LETTERS
  UNPACK: LD A,(DE)        ; each byte twice: only light and dark
          INC DE
          LD (HL+),A
          LD (HL+),A
          LD A,L
          CP $B0
          JR NZ,UNPACK

          LD HL,$9925      ; ten tiles in a row, in line 9
          LD A,1
  WORD:   LD (HL+),A
          INC A
          CP 11
          JR NZ,WORD

          LD A,$FC
          LDH ($47),A
          LD A,100
          LDH (SCY),A
          LD A,$91
          LDH ($40),A
  SLIDE:  LDH A,(LINE)     ; wait for the end of the picture
          CP 144
          JR NZ,SLIDE
          LD B,30          ; and then for the next line
  LINGER: DEC B
          JR NZ,LINGER
          LDH A,(SCY)
          DEC A
          LDH (SCY),A
          JR NZ,SLIDE
          LD B,0
  REST:   DEC BC
          LD A,B
          OR C
          JR NZ,REST
          JP LEAVE
END

def boot_rom(word = 'GATE  BOY ', text = BOOT)
  drawings = word.chars.flat_map do |char|
    letter_tiles[16 * letter_number(char), 16].each_slice(2).map(&:first)
  end
  bytes = asm(text + "LETTERS: .BYTE #{drawings.join(',')}\n" \
              " .ORG $FC\nLEAVE: LD A,1\n LDH ($50),A\n", {}, size: 256)
  raise "#{bytes.length} bytes" if bytes.length > 256

  bytes
end

# For experiments: straight on to the cartridge
QUICK = <<~'END'
          LD SP,$FFFE
          JP LEAVE
END
def quick_boot = boot_rom('', QUICK)
