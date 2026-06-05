class Renderer
  def initialize(world:)
    @world = world
  end

  def render
    build_rows.join("\n")
  end

  private

  attr_reader :world

  def build_rows
    size = world.environment.size
    (0...size).map { |i| build_row(size - 1 - i) }
  end

  def build_row(y)
    size = world.environment.size
    (0...size).map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    entity = world.entity_at(x, y)
    entity ? entity.glyph : '·'
  end
end
