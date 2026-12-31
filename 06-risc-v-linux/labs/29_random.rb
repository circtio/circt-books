require_relative '27_random'

# The same behind pages. Some of them are missing, or don't allow what
# the program wants.
class Pages < Modes
  ROOT = 0x30000
  CODE = 0x31000
  DATA = 0x32000
  # The kernel has the first page to itself, and the program comes after it.
  HANDLER = Modes::HANDLER.sub('la    t0, BODY', <<~END.chomp).sub(/^BODY:/, "        .align 4096\n")
    li    t0, #{0x8008_0000 + (ROOT >> 12)}
            csrw  satp, t0
            sfence.vma
            li    t0, 0x80001000
  END
  WRONG = Modes::WRONG + %i[sfence.vma]
  # V, R, W, X, U, G, A and D. The most useful ones come often.
  GOOD = [0xdf, 0xcf, 0x1f, 0x0f, 0x5f, 0x4f, 0xd7, 0xc7, 0x13, 0x03, 0x17, 0x07, 0x19, 0x09]

  def initialize(random, **rest)
    super(random, length: 2000, **rest)
  end

  # x31 moves about between 60 pages, at two places far from each other.
  def places = 40.times.map { |i| 0x40010 + i } + 20.times.map { |i| 0x40050 + i } + [0x40410]

  def one(name)
    super
    add('lui', 31, pick(places)) if @random.rand(6) == 0
  end

  def bytes
    all = super.each_slice(1).map(&:first)
    all += [0] * (0x40000 - all.length)
    put = ->(at, number) { 4.times { |i| all[at + i] = (number >> (8 * i)) & 255 } }
    frame = ->(at) { (0x80000 + (at >> 12)) << 10 }

    # The program itself. In one of three, its third page can't be run.
    put.(ROOT + 0x200 * 4, frame.(CODE) | 1)
    user = @mode == 0 ? 0x10 : 0
    16.times { |i| put.(CODE + 4 * i, frame.(i << 12) | 0xcf | (i == 0 ? 0 : user)) }
    put.(CODE + 4 * 2, frame.(2 << 12) | 0xc7 | user) if @random.rand(3) == 0

    # The boxes, in any order, and with any rights
    put.(ROOT + 0x100 * 4, frame.(DATA) | 1)
    places.each do |page|
      rights = @random.rand(3) == 0 ? @random.rand(256) : pick(GOOD)
      put.(DATA + 4 * (page & 1023), frame.(BOXES + (@random.rand(24) << 12)) | rights)
    end
    # 4 MB in one go, either right or crooked
    put.(ROOT + 0x101 * 4, frame.(@random.rand(2) << 12) | pick(GOOD))
    all
  end
end
