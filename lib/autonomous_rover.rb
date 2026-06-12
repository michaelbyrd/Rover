require_relative 'rover'
require_relative 'renderable'

class AutonomousRover < Rover
  include Renderable

  GLYPH = '●'.freeze
  COLOR_KEY = :auto

  ACTIONS = (([:move_forward] * 8) + [:turn_left] + [:turn_right]).freeze

  def initialize(x: 0, y: 0)
    super
    @direction = DIRECTIONS.sample
  end

  def attempt_random_move(constraint)
    case next_action
    when :move_forward then attempt_forward(constraint)
    when :turn_left    then @direction = rotate_by(-1)
    when :turn_right   then @direction = rotate_by(+1)
    end
  end

  private

  attr_reader :direction

  def attempt_forward(constraint)
    dx, dy = DELTAS[direction]
    nx = x + dx
    ny = y + dy
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end

  def next_action
    ACTIONS.sample
  end

  def rotate_by(steps)
    DIRECTIONS[(DIRECTIONS.index(direction) + steps) % DIRECTIONS.size]
  end
end
