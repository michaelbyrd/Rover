# frozen_string_literal: true

class Rover
  DIRECTIONS = %i[north east south west].freeze
  DELTAS = {
    north: [ 0,  1],
    east:  [ 1,  0],
    south: [ 0, -1],
    west:  [-1,  0]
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

  def move_forward
    move_by(+1)
  end

  def move_backward
    move_by(-1)
  end

  def turn_right
    @direction = rotate_by(+1)
  end

  def turn_left
    @direction = rotate_by(-1)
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

  def move_by(factor)
    dx, dy = DELTAS[direction]
    @x = x + (dx * factor)
    @y = y + (dy * factor)
  end
end
