require 'json'
require_relative '05_connect'

# How many gates, one after another, does each operation need?
def bits(width) = (width - 1).bit_length

COST = {
  '&' => ->(_) { 1 }, '|' => ->(_) { 1 }, '^' => ->(_) { 1 },
  '+' => ->(w) { 2 * bits(w) + 2 }, '-' => ->(w) { 2 * bits(w) + 3 },
  '<' => ->(w) { 2 * bits(w) + 3 }, '==' => ->(w) { 1 + bits(w) },
  '<<' => ->(w) { 2 * bits(w) }, '>>' => ->(w) { 2 * bits(w) }
}
COST['!='] = COST['==']
%w[> <= >=].each { |op| COST[op] = COST['<'] }

# Looks for the longest way through a design, from one register to the
# next. A wire knows how many gates its signal has gone through.
class Paths
  def initialize(json)
    design = JSON.parse(json)['modules'][0]
    @shared = design['exprs']
    @drives = design['assigns'].to_h { |a| [a['target'], a['expr']] }
    @depth = design['memories'].to_h { |m| [m['name'], m['depth']] }
    @known = {}
    @ends = design['processes'].flat_map { |p| p['statements'] }
                               .to_h { |s| [s['target'], s['expr']] }
    design['write_ports'].each do |port|
      %w[addr data enable].each { |pin| @ends["#{port['memory']} #{pin}"] = port[pin] }
    end
  end

  # Gives back [gates, the wires on the way]
  def wire(name)
    @known[name] ||= begin
      gates, way = @drives.key?(name) ? through(@drives[name]) : [0, []]
      [gates, name.include?('_rt_') ? way : way + [[name, gates]]]
    end
  end

  def through(e)
    case e['kind']
    when 'signal' then wire(e['name'])
    when 'literal' then [0, []]
    when 'expr_ref' then @known[e['id']] ||= through(@shared[e['id']])
    when 'memory_read'
      gates, way = through(e['addr'])
      [gates + 2 * bits(@depth[e['memory']]), way]
    else
      parts = e.values.grep(Hash) + (e['parts'] || [])
      gates, way = parts.map { |part| through(part) }.max_by(&:first)
      [gates + cost(e, parts), way]
    end
  end

  def cost(e, parts)
    return 2 if e['kind'] == 'mux'
    return 0 unless e['kind'] == 'binary'
    # Shifting by a fixed distance takes only wires, and turning a bit
    # round belongs to the gate that follows.
    return 0 if %w[<< >>].include?(e['op']) && parts[1]['kind'] == 'literal'
    return 0 if e['op'] == '^' && parts.any? { |part| part['kind'] == 'literal' }

    COST.fetch(e['op']).call(parts[0]['width'])
  end

  def longest
    @ends.map { |name, e| [name, *through(e)] }.max_by { |row| row[1] }
  end

  def to(name) = through(@ends.fetch(name))
end
