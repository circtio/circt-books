require_relative 'pins'

def row_start(row)
  (row & 7) * 128 + (row >> 3) * 40
end

def cell_address(row, col, page = 0)
  (page + 1) * 0x400 + row_start(row) + col
end

def graphics_address(line, col, page = 0)
  (page + 1) * 0x2000 + (line & 7) * 1024 + row_start(line >> 3) + col
end

if __FILE__ == $PROGRAM_NAME
  timing = Apple::TimingGenerator.new('addresses')
  2.times do |page|
    2.times do |hires|
      drive(timing, clk_14m: 0, text_mode: 1 - hires, hires: hires, page2: page)
      seen = Hash.new(0)
      192.times do |line|
        timing.write_reg(:v, 256 + line)
        40.times do |col|
          timing.write_reg(:h, 88 + col)
          timing.propagate
          blank, addr = outs(timing, :blank, :video_address)
          expected = if hires == 1
                       graphics_address(line, col, page)
                     else
                       cell_address(line >> 3, col, page)
                     end
          raise "line #{line} column #{col}" unless blank == 0 && addr == expected
          seen[addr] += 1
        end
      end
      multiplicity = hires == 1 ? 1 : 8
      raise 'alias' unless seen.values.uniq == [multiplicity]
      puts format('page %d hires %d count %4d each %d',
                  page + 1, hires, seen.size, multiplicity)
    end
  end
end
