require_relative 'coordinates'
require File.expand_path('spec/support/cpu_assembler')

def renderer
  Assembler.build(0x400) do |p|
    emit = ->(op, arg = 0) { p.instr(op, arg) }
    ld = ->(n) { emit.call(:LDA, n) }
    st = ->(n) { emit.call(:STA, n) }
    set = ->(n, v) { emit.call(:LDI, v); st.call(n) }
    copy = ->(src, dst) { ld.call(src); st.call(dst) }
    jump = ->(dest) { emit.call(:JMP_LONG, dest) }
    zero = ->(dest) { emit.call(:JZ_LONG, dest) }
    nz = ->(dest) { emit.call(:JNZ_LONG, dest) }
    add_one = ->(n) { ld.call(n); emit.call(:ADD, 0); st.call(n) }
    negate = -> { emit.call(:NOT); emit.call(:ADD, 0) }
    lookup = lambda do |page, index, dst|
      copy.call(page, 14)
      copy.call(index, 15)
      ld.call([14, 15])
      st.call(dst)
    end
    pair = lambda do |a, b, op, dst|
      copy.call(a, 8)
      copy.call(b, 9)
      ld.call(8)
      emit.call(op, 9)
      st.call(dst)
    end

    [1, 4, COLS, ROWS, LIMIT, 128, 2, 0].each_with_index do |v, n|
      set.call(n, v)
    end
    [1, 2, 3, 8].each_with_index { |v, n| set.call(0x40 + n, v) }
    set.call(0x5a, '.'.ord)
    set.call(0x5b, '#'.ord)
    set.call(0x45, 0)
    copy.call(0x43, 0x56)
    set.call(0x57, 0)

    p.label(:row)
    ld.call(0x45)
    emit.call(:SUB, 3)
    zero.call(:halt)
    lookup.call(0x42, 0x45, 0x48)
    set.call(0x44, 0)

    p.label(:column)
    ld.call(0x44)
    emit.call(:SUB, 2)
    zero.call(:next_row)
    lookup.call(0x41, 0x44, 0x47)
    set.call(0x49, 0)
    st.call(0x4a)
    st.call(0x46)

    p.label(:iterate)
    ld.call(0x46)
    emit.call(:SUB, 4)
    zero.call(:inside)
    [0x49, 0x4a].each do |z|
      ld.call(z)
      emit.call(:AND, 5)
      zero.call(:"positive_#{z}")
      ld.call(z)
      negate.call
      jump.call(:"save_#{z}")
      p.label(:"positive_#{z}")
      ld.call(z)
      p.label(:"save_#{z}")
      st.call(z + 2)
      lookup.call(0x40, z + 2, 0x59)
      ld.call(0x59)
      emit.call(:SUB, 6)
      nz.call(:escape)
    end
    [0x4b, 0x4c].each do |z|
      ld.call(z)
      emit.call(:MUL, z)
      st.call(z + 2)
    end
    pair.call(0x4d, 0x4e, :ADD, 0x4f)
    lookup.call(0x40, 0x4f, 0x59)
    ld.call(0x59)
    emit.call(:SUB, 7)
    zero.call(:escape)

    pair.call(0x4d, 0x4e, :SUB, 0x54)
    ld.call(0x54)
    emit.call(:AND, 5)
    st.call(0x55)
    ld.call(0x55)
    zero.call(:positive_diff)
    ld.call(0x54)
    negate.call
    jump.call(:divide)
    p.label(:positive_diff)
    ld.call(0x54)
    p.label(:divide)
    emit.call(:DIV, 1)
    st.call(0x52)
    ld.call(0x55)
    zero.call(:add_real)
    ld.call(0x52)
    negate.call
    st.call(0x52)
    p.label(:add_real)
    pair.call(0x52, 0x47, :ADD, 0x52)

    ld.call(0x49)
    emit.call(:AND, 5)
    st.call(0x50)
    ld.call(0x4a)
    emit.call(:AND, 5)
    st.call(8)
    copy.call(0x50, 9)
    ld.call(8)
    emit.call(:XOR, 9)
    st.call(0x50)
    ld.call(0x4b)
    emit.call(:MUL, 0x4c)
    st.call(0x51)
    copy.call(0x51, 8)
    ld.call(8)
    emit.call(:ADD, 8)
    emit.call(:DIV, 1)
    st.call(0x53)
    ld.call(0x50)
    zero.call(:add_imag)
    ld.call(0x53)
    negate.call
    st.call(0x53)
    p.label(:add_imag)
    pair.call(0x53, 0x48, :ADD, 0x53)

    copy.call(0x52, 0x49)
    copy.call(0x53, 0x4a)
    add_one.call(0x46)
    jump.call(:iterate)
    p.label(:escape)
    copy.call(0x5b, 0x58)
    jump.call(:plot)
    p.label(:inside)
    copy.call(0x5a, 0x58)
    p.label(:plot)
    copy.call(0x56, 14)
    copy.call(0x57, 15)
    ld.call(0x58)
    st.call([14, 15])
    add_one.call(0x57)
    nz.call(:next_column)
    add_one.call(0x56)
    p.label(:next_column)
    add_one.call(0x44)
    jump.call(:column)
    p.label(:next_row)
    add_one.call(0x45)
    jump.call(:row)
    p.label(:halt)
    emit.call(:HLT)
  end
end

def assembled
  code = renderer
  data = canvas
  raise 'overlap' unless code.size <= FRAME - 0x400
  data[0x400, code.size] = code
  data
end

if $PROGRAM_NAME == __FILE__
  image = assembled
  file = published
  offset = image.each_index.find { |i| image[i] != file[i] }
  raise format('byte %04X', offset) if offset
  raise 'size' unless image.size == file.size && renderer.size == 393
  puts "Matched #{image.size} bytes, #{renderer.size} bytes of code"
end
