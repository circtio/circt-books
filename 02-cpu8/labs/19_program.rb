require_relative '09_asm'
require_relative '18_picture'

def set(box, value)
  "LDI #{value}\nSTA #{box}\n"
end

def copy(from, to)
  "LDA #{from}\nSTA #{to}\n"
end

def add_one(box)
  "LDA #{box}\nADD one\nSTA #{box}\n"
end

def look_up(table, index, to)
  copy(table, 'page') + copy(index, 'slot') + "LDA (page, slot)\nSTA #{to}\n"
end

def combine(a, instruction, b, to)
  copy(a, 'left') + copy(b, 'right') + "LDA left\n#{instruction} right\nSTA #{to}\n"
end

def size_of(v, size)
  <<~END
            LDA #{v}
            AND top_bit
            JZ plus_#{v}
            LDA #{v}
            NOT
            ADD one
            JMP keep_#{v}
    plus_#{v}: LDA #{v}
    keep_#{v}: STA #{size}
            #{look_up('classes', size, 'class')}
            LDA class
            SUB two
            JNZ outside
  END
end

NAMES_OF_BOXES = <<~END
  one     = 0
  four    = 1
  columns = 2
  rows    = 3
  limit   = 4
  top_bit = 5
  two     = 6
  zero    = 7
  left    = 8
  right   = 9
  page    = 14
  slot    = 15
  classes = 0x40
  x_table = 0x41
  y_table = 0x42
  screen  = 0x43
  column  = 0x44
  row     = 0x45
  count   = 0x46
  cx      = 0x47
  cy      = 0x48
  x       = 0x49
  y       = 0x4a
  size_x  = 0x4b
  size_y  = 0x4c
  xx      = 0x4d
  yy      = 0x4e
  sum     = 0x4f
  sign    = 0x50
  product = 0x51
  new_x   = 0x52
  new_y   = 0x53
  diff    = 0x54
  minus   = 0x55
  at_page = 0x56
  at_slot = 0x57
  letter  = 0x58
  class   = 0x59
  dot     = 0x5a
  hash    = 0x5b
END

TABLES = <<~END
          JMP start
          AT 0x100
          BYTES #{CLASSES.join(' ')}
          AT 0x200
          BYTES #{XS.map { |x| x & 255 }.join(' ')}
          AT 0x300
          BYTES #{YS.map { |y| y & 255 }.join(' ')}
          AT 0x400
END

SETTING_UP = <<~END
  start:  #{set('one', 1)}
          #{set('four', 4)}
          #{set('columns', 80)}
          #{set('rows', 24)}
          #{set('limit', 12)}
          #{set('top_bit', 0x80)}
          #{set('two', 2)}
          #{set('zero', 0)}
          #{set('classes', 1)}
          #{set('x_table', 2)}
          #{set('y_table', 3)}
          #{set('screen', 8)}
          #{set('dot', "'.'")}
          #{set('hash', "'#'")}
          #{set('row', 0)}
          #{copy('screen', 'at_page')}
          #{set('at_slot', 0)}
END

LOOPS = <<~END
  next_row:
          LDA row
          SUB rows
          JZ finished
          #{look_up('y_table', 'row', 'cy')}
          #{set('column', 0)}
  next_column:
          LDA column
          SUB columns
          JZ end_of_row
          #{look_up('x_table', 'column', 'cx')}
          LDI 0
          STA x
          STA y
          STA count
END

IS_IT_OUT = <<~END
  again:  LDA count
          SUB limit
          JZ inside
          #{size_of('x', 'size_x')}
          #{size_of('y', 'size_y')}
          LDA size_x
          MUL size_x
          STA xx
          LDA size_y
          MUL size_y
          STA yy
          #{combine('xx', 'ADD', 'yy', 'sum')}
          #{look_up('classes', 'sum', 'class')}
          LDA class
          SUB zero
          JZ outside
END

NEW_X = <<~END
          #{combine('xx', 'SUB', 'yy', 'diff')}
          LDA diff
          AND top_bit
          STA minus
          LDA minus
          JZ positive
          LDA diff
          NOT
          ADD one
          JMP divide
  positive:
          LDA diff
  divide: DIV four
          STA new_x
          LDA minus
          JZ add_cx
          LDA new_x
          NOT
          ADD one
          STA new_x
  add_cx: #{combine('new_x', 'ADD', 'cx', 'new_x')}
END

NEW_Y = <<~END
          LDA x
          AND top_bit
          STA sign
          LDA y
          AND top_bit
          STA left
          #{copy('sign', 'right')}
          LDA left
          XOR right
          STA sign
          LDA size_x
          MUL size_y
          STA product
          #{copy('product', 'left')}
          LDA left
          ADD left
          DIV four
          STA new_y
          LDA sign
          JZ add_cy
          LDA new_y
          NOT
          ADD one
          STA new_y
  add_cy: #{combine('new_y', 'ADD', 'cy', 'new_y')}
END

HOP_AND_DRAW = <<~END
          #{copy('new_x', 'x')}
          #{copy('new_y', 'y')}
          #{add_one('count')}
          JMP again
  outside:
          #{copy('hash', 'letter')}
          JMP draw
  inside: #{copy('dot', 'letter')}
  draw:   #{copy('at_page', 'page')}
          #{copy('at_slot', 'slot')}
          LDA letter
          STA (page, slot)
          #{add_one('at_slot')}
          JNZ same_page
          #{add_one('at_page')}
  same_page:
          #{add_one('column')}
          JMP next_column
  end_of_row:
          #{add_one('row')}
          JMP next_row
  finished:
          HLT
END

PICTURE_PROGRAM = NAMES_OF_BOXES + TABLES + SETTING_UP + LOOPS +
                  IS_IT_OUT + NEW_X + NEW_Y + HOP_AND_DRAW

if $PROGRAM_NAME == __FILE__
  code = assemble(PICTURE_PROGRAM)
  puts "#{code.length - 0x400} bytes of instructions, up to #{(code.length - 1).to_s(16).upcase}"
  code += [0] * (2048 - code.length)
  published = 'examples/8bit/software/bin/mandelbrot_80x24.bin'
  same = File.binread(published).bytes == code
  puts "the same as the image that comes with circt: #{same}"
  raise 'different' unless same
end
