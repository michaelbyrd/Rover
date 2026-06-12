require_relative 'rover'

class AutonomousRover < Rover
  def attempt_random_move(constraint)
    direction = DIRECTIONS.sample
    dx, dy = DELTAS[direction]
    nx = x + dx
    ny = y + dy
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end

  def glyph
    'o'
  end
end
