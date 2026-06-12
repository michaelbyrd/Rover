class Camera
  def initialize(rover:, world_size:, viewport_width: 19, viewport_height: 13)
    @rover = rover
    @world_size = world_size
    @viewport_width = viewport_width
    @viewport_height = viewport_height
  end

  def x_range
    half = viewport_width / 2
    cx = rover.position[0]
    (cx - half)..(cx + half)
  end

  def y_range
    half = viewport_height / 2
    cy = rover.position[1]
    (cy - half)..(cy + half)
  end

  def in_world?(x, y)
    x.between?(0, world_size - 1) && y.between?(0, world_size - 1)
  end

  attr_reader :viewport_width

  private

  attr_reader :rover, :world_size, :viewport_height
end
