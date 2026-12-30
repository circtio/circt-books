require_relative '23_format'
require_relative '../../03-mos-6502/labs/03_sum'

# What stands in sector 0 of track 0. It reads PAGES more pages, from
# sector 1 on, to the addresses from PLACE, and jumps to ENTRY.
LOADER = <<~'END'
  PTR = $26
  SLOT = $2B
  READER = $2C
  SECTOR = $3D
  TRACK = $41
  HALF = $50               ; the arm's place, in half tracks
  LEFT = $51
  WAIT = $FCA8
          .ORG $0801
          LDA #0
          STA HALF
          LDA #>PLACE
          STA PTR+1
          LDA #PAGES
          STA LEFT
  NEXT:   INC SECTOR
          LDA SECTOR
          CMP #16
          BCC SAME
          LDA #0           ; go to the next track
          STA SECTOR
          INC TRACK
          JSR INWARDS
          JSR INWARDS
  SAME:   JSR CALL
          INC PTR+1
          DEC LEFT
          BNE NEXT
          LDX SLOT
          LDA $C088,X      ; motor off
          JMP ENTRY
  CALL:   JMP (READER)

  INWARDS: INC HALF
          LDA HALF
          AND #3
          ASL A
          ORA SLOT
          TAX
          LDA $C081,X
          LDA #$30
          JSR WAIT
          LDA $C080,X
          RTS
END

# Every other sector on a track, so that there's time in between
ORDER = [0, 8, 1, 9, 2, 10, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15]

# A disk that starts a program: bytes are put at place.
def starting_disk(bytes, place:, entry: place, order: ORDER)
  pages = bytes.each_slice(256).map { |page| page + [0] * (256 - page.length) }
  loader = assemble(LOADER, {'PLACE' => place, 'PAGES' => pages.length,
                             'ENTRY' => entry}).fetch(0x0801)
  raise 'the loader is too long' if loader.length > 255

  sectors = {[0, 0] => [1, *loader, *[0] * (255 - loader.length)]}
  pages.each_with_index { |page, i| sectors[(i + 1).divmod(16)] = page }
  disk_of(sectors, order)
end
