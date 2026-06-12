module Renderable
  def glyph
    self.class::GLYPH
  end

  def color_key
    self.class::COLOR_KEY
  end
end
