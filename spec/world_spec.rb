require 'player_rover'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'

RSpec.describe World do
  let(:rover)       { instance_double(PlayerRover,    position: [0, 0]) }
  let(:environment) { instance_double(Environment,    size: 10) }
  let(:auto_rover)  { instance_double(AutonomousRover, position: [5, 5]) }
  let(:obstacle)    { instance_double(Obstacle,        position: [3, 3]) }

  subject(:world) do
    described_class.new(
      rover:             rover,
      environment:       environment,
      autonomous_rovers: [auto_rover],
      obstacles:         [obstacle]
    )
  end

  describe '#passable?' do
    it 'returns true for an empty in-bounds cell' do
      expect(world.passable?(1, 1)).to be true
    end

    it 'returns false when x is negative' do
      expect(world.passable?(-1, 0)).to be false
    end

    it 'returns false when x equals grid size' do
      expect(world.passable?(10, 0)).to be false
    end

    it 'returns false when y is negative' do
      expect(world.passable?(0, -1)).to be false
    end

    it 'returns false when y equals grid size' do
      expect(world.passable?(0, 10)).to be false
    end

    it 'returns false when the rover occupies the cell' do
      expect(world.passable?(0, 0)).to be false
    end

    it 'returns false when an autonomous rover occupies the cell' do
      expect(world.passable?(5, 5)).to be false
    end

    it 'returns false when an obstacle occupies the cell' do
      expect(world.passable?(3, 3)).to be false
    end
  end

  describe '#entity_at' do
    it 'returns the rover when queried at the rover position' do
      expect(world.entity_at(0, 0)).to eq(rover)
    end

    it 'returns an autonomous rover when queried at its position' do
      expect(world.entity_at(5, 5)).to eq(auto_rover)
    end

    it 'returns an obstacle when queried at its position' do
      expect(world.entity_at(3, 3)).to eq(obstacle)
    end

    it 'returns nil for an empty cell' do
      expect(world.entity_at(1, 1)).to be_nil
    end
  end

  describe '#move_player_forward' do
    it 'passes world as the constraint to rover' do
      expect(rover).to receive(:move_forward).with(world)
      world.move_player_forward
    end
  end

  describe '#move_player_backward' do
    it 'passes world as the constraint to rover' do
      expect(rover).to receive(:move_backward).with(world)
      world.move_player_backward
    end
  end

  describe '#turn_player_left' do
    it 'tells the rover to turn left' do
      expect(rover).to receive(:turn_left)
      world.turn_player_left
    end
  end

  describe '#turn_player_right' do
    it 'tells the rover to turn right' do
      expect(rover).to receive(:turn_right)
      world.turn_player_right
    end
  end

  describe '#status' do
    it 'delegates to rover status' do
      allow(rover).to receive(:status).and_return('Position: (0, 0) | Facing: north')
      expect(world.status).to eq('Position: (0, 0) | Facing: north')
    end
  end

  describe '#size' do
    it 'delegates to environment size' do
      expect(world.size).to eq(10)
    end
  end

  describe '#tick' do
    it 'tells each autonomous rover to attempt a random move with world as constraint' do
      expect(auto_rover).to receive(:attempt_random_move).with(world)
      world.tick
    end

    it 'moves autonomous rovers in initialization order' do
      auto_rover2 = instance_double(AutonomousRover, position: [7, 7])
      ordered_world = described_class.new(
        rover:             rover,
        environment:       environment,
        autonomous_rovers: [auto_rover, auto_rover2],
        obstacles:         []
      )
      order = []
      allow(auto_rover).to  receive(:attempt_random_move) { order << :first }
      allow(auto_rover2).to receive(:attempt_random_move) { order << :second }
      ordered_world.tick
      expect(order).to eq(%i[first second])
    end
  end
end
