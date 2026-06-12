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
    let(:constraint) { double('constraint', passable?: true) }

    context 'when the action is move forward' do
      before { allow(rover).to receive(:next_action).and_return(:move_forward) }

      it 'moves to an adjacent cell' do
        adjacent = [[5, 6], [6, 5], [5, 4], [4, 5]]
        rover.attempt_random_move(constraint)
        expect(adjacent).to include(rover.position)
      end

      it 'does not change position when the constraint blocks the move' do
        blocked = double('constraint', passable?: false)
        rover.attempt_random_move(blocked)
        expect(rover.position).to eq([5, 5])
      end
    end

    context 'when the action is turn left' do
      before { allow(rover).to receive(:next_action).and_return(:turn_left) }

      it 'does not change position' do
        rover.attempt_random_move(constraint)
        expect(rover.position).to eq([5, 5])
      end
    end

    context 'when the action is turn right' do
      before { allow(rover).to receive(:next_action).and_return(:turn_right) }

      it 'does not change position' do
        rover.attempt_random_move(constraint)
        expect(rover.position).to eq([5, 5])
      end
    end
  end
end
