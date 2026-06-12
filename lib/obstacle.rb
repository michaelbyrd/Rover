require_relative 'positionable'

class Obstacle
  include Positionable

  def initialize(x:, y:)
    @x = x
    @y = y
  end

  def glyph
    '#'
  end
end
