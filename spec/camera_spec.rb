require 'camera'
require 'player_rover'

RSpec.describe Camera do
  let(:rover) { instance_double(PlayerRover, position: [100, 100]) }
  subject(:camera) { described_class.new(rover: rover, world_size: 200) }

  describe '#x_range' do
    it 'is centered on the rover x position' do
      expect(camera.x_range).to eq(91..109)
    end

    it 'extends into negative territory when rover is near the left edge' do
      allow(rover).to receive(:position).and_return([3, 100])
      expect(camera.x_range).to eq(-6..12)
    end

    it 'extends past world_size when rover is near the right edge' do
      allow(rover).to receive(:position).and_return([197, 100])
      expect(camera.x_range).to eq(188..206)
    end
  end

  describe '#y_range' do
    it 'is centered on the rover y position' do
      expect(camera.y_range).to eq(94..106)
    end

    it 'extends into negative territory when rover is near the bottom edge' do
      allow(rover).to receive(:position).and_return([100, 2])
      expect(camera.y_range).to eq(-4..8)
    end

    it 'extends past world_size when rover is near the top edge' do
      allow(rover).to receive(:position).and_return([100, 198])
      expect(camera.y_range).to eq(192..204)
    end
  end

  describe '#in_world?' do
    it 'returns true for a cell within bounds' do
      expect(camera.in_world?(0, 0)).to be true
      expect(camera.in_world?(199, 199)).to be true
    end

    it 'returns false for negative x' do
      expect(camera.in_world?(-1, 0)).to be false
    end

    it 'returns false for negative y' do
      expect(camera.in_world?(0, -1)).to be false
    end

    it 'returns false when x equals world_size' do
      expect(camera.in_world?(200, 0)).to be false
    end

    it 'returns false when y equals world_size' do
      expect(camera.in_world?(0, 200)).to be false
    end
  end
end
