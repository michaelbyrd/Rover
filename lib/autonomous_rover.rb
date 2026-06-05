require_relative 'navigation'

class AutonomousRover
  include Navigation

  def initialize(x:, y:)
    @x = x
    @y = y
  end

  def attempt_random_move(constraint)
    direction = DIRECTIONS.sample
    dx, dy = DELTAS[direction]
    nx = x + dx
    ny = y + dy
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end

  def position
    [x, y]
  end

  def glyph
    'o'
  end

  private

  attr_reader :x, :y

  def move_to(nx, ny)
    @x = nx
    @y = ny
  end
end
