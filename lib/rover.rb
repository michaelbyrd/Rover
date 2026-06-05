require_relative 'navigation'
require_relative 'null_constraint'

class Rover
  include Navigation

  GLYPHS = {
    north: '^',
    east:  '>',
    south: 'v',
    west:  '<'
  }.freeze

  attr_reader :direction

  def initialize
    @x = 0
    @y = 0
    @direction = :north
  end

  def position
    [x, y]
  end

  def move_forward(constraint = NullConstraint.new)
    nx, ny = project(+1)
    move_by(+1) if constraint.passable?(nx, ny)
  end

  def move_backward(constraint = NullConstraint.new)
    nx, ny = project(-1)
    move_by(-1) if constraint.passable?(nx, ny)
  end

  def turn_right
    @direction = rotate_by(+1)
  end

  def turn_left
    @direction = rotate_by(-1)
  end

  def glyph
    GLYPHS[direction]
  end

  def status
    x, y = position
    "Position: (#{x}, #{y}) | Facing: #{direction}"
  end

  private

  attr_reader :x, :y

  def rotate_by(steps)
    DIRECTIONS[(DIRECTIONS.index(direction) + steps) % DIRECTIONS.size]
  end

  def project(factor)
    dx, dy = DELTAS[direction]
    [x + (dx * factor), y + (dy * factor)]
  end

  def move_by(factor)
    @x, @y = project(factor)
  end
end
