# Some labs bring a board with them, and there can be only one. This gets
# a program, or a def, out of a lab file without the rest.
def texts_from(file, *names)
  source = File.read("#{__dir__}/../labs/#{file}")
  names.each do |name|
    part = source[/^#{name} = .*?^END$/m] || source[/^def #{name}\b.*?^end$/m]
    raise "there's no #{name} in #{file}" unless part

    TOPLEVEL_BINDING.eval(part)
  end
end
