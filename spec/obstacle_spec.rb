require 'obstacle'

RSpec.describe Obstacle do
  subject(:obstacle) { described_class.new(x: 3, y: 7) }

  describe '#position' do
    it 'returns [x, y]' do
      expect(obstacle.position).to eq([3, 7])
    end
  end

  describe '#glyph' do
    it 'returns #' do
      expect(obstacle.glyph).to eq('#')
    end
  end
end
