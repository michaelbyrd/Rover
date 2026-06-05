class World
  def initialize(rover:, environment:, autonomous_rovers:, obstacles:)
    @rover             = rover
    @environment       = environment
    @autonomous_rovers = autonomous_rovers
    @obstacles         = obstacles
  end

  def move_player_forward
    rover.move_forward(self)
  end

  def move_player_backward
    rover.move_backward(self)
  end

  def turn_player_left
    rover.turn_left
  end

  def turn_player_right
    rover.turn_right
  end

  def tick
    autonomous_rovers.each { |ar| ar.attempt_random_move(self) }
  end

  def passable?(x, y)
    in_bounds?(x, y) && !occupied?(x, y)
  end

  def entity_at(x, y)
    all_entities.find { |e| e.position == [x, y] }
  end

  def status
    rover.status
  end

  def size
    environment.size
  end

  private

  attr_reader :rover, :environment, :autonomous_rovers, :obstacles

  def in_bounds?(x, y)
    x >= 0 && x < environment.size && y >= 0 && y < environment.size
  end

  def occupied?(x, y)
    all_entities.any? { |e| e.position == [x, y] }
  end

  def all_entities
    [rover] + autonomous_rovers + obstacles
  end
end
