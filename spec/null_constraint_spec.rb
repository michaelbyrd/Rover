require 'null_constraint'

RSpec.describe NullConstraint do
  subject(:constraint) { described_class.new }

  describe '#passable?' do
    it 'returns true for in-bounds coordinates' do
      expect(constraint.passable?(0, 0)).to be true
    end

    it 'returns true for any coordinates' do
      expect(constraint.passable?(-1, 999)).to be true
    end
  end
end
