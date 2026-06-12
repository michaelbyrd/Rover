require_relative 'positionable'
require_relative 'renderable'

class Obstacle
  include Positionable
  include Renderable

  GLYPH = '▪'.freeze
  COLOR_KEY = :obstacle

  def initialize(x:, y:)
    @x = x
    @y = y
  end
end
