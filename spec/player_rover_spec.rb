require 'player_rover'

RSpec.describe PlayerRover do
  subject(:rover) { described_class.new }

  describe '#position' do
    it 'starts at [0, 0]' do
      expect(rover.position).to eq([0, 0])
    end

    it 'starts at the given position when x and y are provided' do
      rover = described_class.new(x: 5, y: 7)
      expect(rover.position).to eq([5, 7])
    end
  end

  describe '#direction' do
    it 'starts facing north' do
      expect(rover.direction).to eq(:north)
    end
  end

  describe '#move_forward' do
    it 'increases y when facing north' do
      rover.move_forward
      expect(rover.position).to eq([0, 1])
    end

    it 'increases x when facing east' do
      rover.turn_right
      rover.move_forward
      expect(rover.position).to eq([1, 0])
    end

    it 'decreases y when facing south' do
      2.times { rover.turn_right }
      rover.move_forward
      expect(rover.position).to eq([0, -1])
    end

    it 'decreases x when facing west' do
      rover.turn_left
      rover.move_forward
      expect(rover.position).to eq([-1, 0])
    end
  end

  describe '#move_backward' do
    it 'decreases y when facing north' do
      rover.move_backward
      expect(rover.position).to eq([0, -1])
    end

    it 'decreases x when facing east' do
      rover.turn_right
      rover.move_backward
      expect(rover.position).to eq([-1, 0])
    end

    it 'increases y when facing south' do
      2.times { rover.turn_right }
      rover.move_backward
      expect(rover.position).to eq([0, 1])
    end

    it 'increases x when facing west' do
      rover.turn_left
      rover.move_backward
      expect(rover.position).to eq([1, 0])
    end
  end

  describe '#turn_right' do
    it 'cycles north → east → south → west → north' do
      rover.turn_right
      expect(rover.direction).to eq(:east)
      rover.turn_right
      expect(rover.direction).to eq(:south)
      rover.turn_right
      expect(rover.direction).to eq(:west)
      rover.turn_right
      expect(rover.direction).to eq(:north)
    end
  end

  describe '#turn_left' do
    it 'cycles north → west → south → east → north' do
      rover.turn_left
      expect(rover.direction).to eq(:west)
      rover.turn_left
      expect(rover.direction).to eq(:south)
      rover.turn_left
      expect(rover.direction).to eq(:east)
      rover.turn_left
      expect(rover.direction).to eq(:north)
    end
  end

  describe '#status' do
    it 'returns a formatted position and direction string' do
      expect(rover.status).to eq('Position: (0, 0) | Facing: north')
    end
  end

  describe '#move_forward' do
    context 'with a blocking constraint' do
      it 'does not move' do
        constraint = double('constraint', passable?: false)
        rover.move_forward(constraint)
        expect(rover.position).to eq([0, 0])
        expect(constraint).to have_received(:passable?).with(0, 1)
      end
    end
  end

  describe '#move_backward' do
    context 'with a blocking constraint' do
      it 'does not move' do
        constraint = double('constraint', passable?: false)
        rover.move_backward(constraint)
        expect(rover.position).to eq([0, 0])
        expect(constraint).to have_received(:passable?).with(0, -1)
      end
    end
  end

  describe '#glyph' do
    it 'returns ▲ when facing north' do
      expect(rover.glyph).to eq('▲')
    end

    it 'returns ▶ when facing east' do
      rover.turn_right
      expect(rover.glyph).to eq('▶')
    end

    it 'returns ▼ when facing south' do
      2.times { rover.turn_right }
      expect(rover.glyph).to eq('▼')
    end

    it 'returns ◀ when facing west' do
      rover.turn_left
      expect(rover.glyph).to eq('◀')
    end
  end

  describe '#color_key' do
    it 'returns :player' do
      expect(rover.color_key).to eq(:player)
    end
  end
end
