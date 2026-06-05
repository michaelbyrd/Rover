class Rover
  DIRECTIONS = [:north, :east, :south, :west].freeze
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
    @x = x + DELTAS[direction][0]
    @y = y + DELTAS[direction][1]
  end

  def move_backward
    @x = x - DELTAS[direction][0]
    @y = y - DELTAS[direction][1]
  end

  def turn_right
    @direction = DIRECTIONS[(DIRECTIONS.index(direction) + 1) % DIRECTIONS.size]
  end

  def turn_left
    @direction = DIRECTIONS[(DIRECTIONS.index(direction) - 1) % DIRECTIONS.size]
  end

  private

  attr_reader :x, :y
end
