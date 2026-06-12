require 'autonomous_rover'

RSpec.describe AutonomousRover do
  subject(:rover) { described_class.new(x: 5, y: 5) }

  describe '#position' do
    it 'returns the initial position' do
      expect(rover.position).to eq([5, 5])
    end
  end

  describe '#glyph' do
    it 'returns ●' do
      expect(rover.glyph).to eq('●')
    end
  end

  describe '#color_key' do
    it 'returns :auto' do
      expect(rover.color_key).to eq(:auto)
    end
  end

  describe '#attempt_random_move' do
    context 'when the constraint allows the move' do
      it 'moves to an adjacent cell' do
        adjacent = [[5, 6], [6, 5], [5, 4], [4, 5]]
        constraint = double('constraint', passable?: true)
        rover.attempt_random_move(constraint)
        expect(adjacent).to include(rover.position)
      end
    end

    context 'when the constraint blocks the move' do
      it 'does not change position' do
        constraint = double('constraint', passable?: false)
        rover.attempt_random_move(constraint)
        expect(rover.position).to eq([5, 5])
      end
    end
  end
end
