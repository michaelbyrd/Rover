require_relative 'palette'

class Renderer
  def initialize(world:, camera:)
    @world = world
    @camera = camera
  end

  def render
    rows = build_rows
    ([border_top] + rows.map { |r| wrap_row(r) } + [border_bottom]).join("\n")
  end

  private

  attr_reader :world, :camera

  def build_rows
    camera.y_range.to_a.reverse.map { |y| build_row(y) }
  end

  def build_row(y)
    camera.x_range.map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    return ' ' unless camera.in_world?(x, y)

    entity = world.entity_at(x, y)
    entity ? Palette.render(entity) : Palette.render_empty
  end

  def border_top
    inner = (viewport_width * 2) - 1
    title = '══ ROVER CONTROL '
    padding = '═' * [0, inner - title.length + 1].max
    Palette.colorize_border("╔#{title}#{padding}╗")
  end

  def border_bottom
    Palette.colorize_border("╚#{'═' * ((viewport_width * 2) + 1)}╝")
  end

  def wrap_row(row_str)
    "#{Palette.colorize_border('║')} #{row_str} #{Palette.colorize_border('║')}"
  end

  def viewport_width
    camera.x_range.count
  end
end
