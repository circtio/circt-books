# Two short words for designs with many parts
module Connect
  # Put in a part and connect it: its pins on the left, our wires on
  # the right. Whether a pin is an input, the part knows itself.
  def connect(name, type, pins)
    instance name, type
    pins.each do |pin, ours|
      found = type._ports.find { |port| port.name == pin }
      raise "#{type} has no pin #{pin}" unless found

      if found.direction == :in
        port ours => [name, pin]
      else
        port [name, pin] => ours
      end
    end
  end

  # wires first: 8, second: 1
  def wires(list) = list.each { |name, width| wire name, width: width }
end
