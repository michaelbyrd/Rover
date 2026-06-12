require 'positionable'

RSpec.describe Positionable do
  let(:klass) do
    Class.new do
      include Positionable

      def initialize(x, y)
        @x = x
        @y = y
      end
    end
  end

  describe '#position' do
    it 'returns [x, y]' do
      expect(klass.new(3, 7).position).to eq([3, 7])
    end
  end

  describe 'private accessors' do
    it 'does not expose x publicly' do
      expect { klass.new(1, 2).x }.to raise_error(NoMethodError)
    end

    it 'does not expose y publicly' do
      expect { klass.new(1, 2).y }.to raise_error(NoMethodError)
    end
  end
end
