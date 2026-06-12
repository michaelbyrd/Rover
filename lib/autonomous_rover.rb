require_relative 'rover'
require_relative 'renderable'

class AutonomousRover < Rover
  include Renderable

  GLYPH = '●'.freeze
  COLOR_KEY = :auto

  def attempt_random_move(constraint)
    direction = DIRECTIONS.sample
    dx, dy = DELTAS[direction]
    nx = x + dx
    ny = y + dy
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end
end
