require_relative 'palette'

class Renderer
  def initialize(world:)
    @world = world
  end

  def render
    size = world.size
    rows = build_rows(size)
    ([border_top(size)] + rows.map { |r| wrap_row(r) } + [border_bottom(size)]).join("\n")
  end

  private

  attr_reader :world

  def build_rows(size)
    (0...size).map { |i| build_row(size - 1 - i, size) }
  end

  def build_row(y, size)
    (0...size).map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    entity = world.entity_at(x, y)
    entity ? Palette.render(entity) : Palette.render_empty
  end

  def border_top(size)
    inner = (size * 2) - 1
    title = '══ ROVER CONTROL '
    padding = '═' * [0, inner - title.length + 1].max
    Palette.colorize_border("╔#{title}#{padding}╗")
  end

  def border_bottom(size)
    Palette.colorize_border("╚#{'═' * ((size * 2) + 1)}╝")
  end

  def wrap_row(row_str)
    "#{Palette.colorize_border('║')} #{row_str} #{Palette.colorize_border('║')}"
  end
end
