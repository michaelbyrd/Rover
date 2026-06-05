# frozen_string_literal: true

class Renderer
  GLYPHS = {
    north: '^',
    east:  '>',
    south: 'v',
    west:  '<'
  }.freeze

  def initialize(rover:, environment:)
    @rover = rover
    @environment = environment
  end

  def render
    grid = build_rows.join("\n")
    in_bounds? ? grid : grid + off_grid_notice
  end

  private

  attr_reader :rover, :environment

  def build_rows
    (0...environment.size).map { |i| build_row(environment.size - 1 - i) }
  end

  def build_row(y)
    (0...environment.size).map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    rover_at?(x, y) ? GLYPHS[rover.direction] : '·'
  end

  def rover_at?(x, y)
    rx, ry = rover.position
    rx == x && ry == y
  end

  def in_bounds?
    rx, ry = rover.position
    rx >= 0 && rx < environment.size && ry >= 0 && ry < environment.size
  end

  def off_grid_notice
    x, y = rover.position
    "\n[rover off-grid at (#{x}, #{y})]"
  end
end
