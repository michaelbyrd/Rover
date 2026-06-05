class Obstacle
  def initialize(x:, y:)
    @x = x
    @y = y
  end

  def position
    [x, y]
  end

  def glyph
    '#'
  end

  private

  attr_reader :x, :y
end
