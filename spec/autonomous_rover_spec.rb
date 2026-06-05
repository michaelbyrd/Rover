require 'autonomous_rover'

RSpec.describe AutonomousRover do
  subject(:rover) { described_class.new(x: 5, y: 5) }

  describe '#position' do
    it 'returns the initial position' do
      expect(rover.position).to eq([5, 5])
    end
  end

  describe '#glyph' do
    it 'returns o' do
      expect(rover.glyph).to eq('o')
    end
  end

  describe '#attempt_random_move' do
    context 'when the constraint allows the move' do
      it 'changes position to an adjacent cell' do
        constraint = double('constraint', passable?: true)
        rover.attempt_random_move(constraint)
        expect(rover.position).not_to eq([5, 5])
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
