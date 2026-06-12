require_relative 'rover'
require_relative 'null_constraint'
require_relative 'renderable'

class PlayerRover < Rover
  include Renderable

  GLYPHS = {
    north: '▲',
    east:  '▶',
    south: '▼',
    west:  '◀'
  }.freeze
  COLOR_KEY = :player

  attr_reader :direction

  def initialize(x: 0, y: 0)
    super
    @direction = :north
  end

  def move_forward(constraint = NullConstraint.new)
    nx, ny = project(+1)
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end

  def move_backward(constraint = NullConstraint.new)
    nx, ny = project(-1)
    move_to(nx, ny) if constraint.passable?(nx, ny)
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

  def rotate_by(steps)
    DIRECTIONS[(DIRECTIONS.index(direction) + steps) % DIRECTIONS.size]
  end

  def project(factor)
    dx, dy = DELTAS[direction]
    [x + (dx * factor), y + (dy * factor)]
  end
end
