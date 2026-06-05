# frozen_string_literal: true

require 'environment'

RSpec.describe Environment do
  describe '#size' do
    it 'defaults to 10' do
      expect(described_class.new.size).to eq(10)
    end

    it 'accepts a custom size' do
      expect(described_class.new(size: 5).size).to eq(5)
    end
  end
end
