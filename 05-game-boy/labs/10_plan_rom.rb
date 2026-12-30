require_relative '10_plan'

# 512 codes with eight steps each. What a plan doesn't use is filled up
# with the plain fetch, and a code without a plan does nothing for ever.
def rows(plans)
  plans.flat_map do |plan|
    next [{}] * 8 unless plan

    plan + [finish] * (8 - plan.length)
  end
end

# Make a component that holds the plans, one small memory per column.
def plan_rom(name, plans)
  all = rows(plans)
  type = Class.new(CIRCT::Component) do
    include CIRCT::DSL::Memory
    input :place, width: 12
    COLUMNS.each do |column, words|
      numbers = all.map { |row| words.index(row.fetch(column, words[0])) }
      output column, width: WIDTHS[column]
      memory :"#{column}_table", depth: 4096, width: WIDTHS[column],
             initial: numbers
      async_read column, from: :"#{column}_table", addr: :place
    end
  end
  Object.const_set(name, type)
end
