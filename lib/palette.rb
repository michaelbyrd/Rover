require 'colorize'

module Palette
  module_function

  COLORS = {
    player:   { color: :light_green, mode: :bold },
    auto:     { color: :light_blue },
    obstacle: { color: :light_red },
    empty:    { color: :light_black },
    border:   { color: :light_black }
  }.freeze

  def render(entity)
    entity.glyph.colorize(COLORS[entity.color_key])
  end

  def render_empty
    '·'.colorize(COLORS[:empty])
  end

  def colorize_border(str)
    str.colorize(COLORS[:border])
  end
end
