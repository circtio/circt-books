
require_relative '21_desk'

# The same with a disk, 1 MB in four rows of chips
class Computer
  def inside_disk(name) = @s.peek("disk__#{name}")

  def insert(bytes)
    fours = bytes.each_slice(4).to_a
    4.times { |i| @s.write_memory("disk__lane#{i}__cells", fours.map { |four| four[i] || 0 }) }
    self
  end
end
