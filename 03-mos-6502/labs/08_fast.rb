require 'circt/sim/rust'
require 'tmpdir'

def with_simulator(type)
  design = CIRCT.compile(type, frontend: :ruby)
  Dir.mktmpdir do |dir|
    CIRCT::Session.open(design, backend: :jit, cache: dir) { |s| yield s }
  end
end
