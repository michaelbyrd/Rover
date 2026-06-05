require 'null_constraint'

RSpec.describe NullConstraint do
  subject(:constraint) { described_class.new }

  describe '#passable?' do
    it 'always returns true regardless of coordinates' do
      expect(constraint.passable?(0, 0)).to be true
      expect(constraint.passable?(-1, 999)).to be true
    end
  end
end
