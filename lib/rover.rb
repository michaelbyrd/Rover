require_relative 'navigation'
require_relative 'positionable'

class Rover
  include Navigation
  include Positionable

  def initialize(x: 0, y: 0)
    @x = x
    @y = y
  end

  private

  def move_to(nx, ny)
    @x = nx
    @y = ny
  end
end
