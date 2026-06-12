require 'spec_helper'
require 'renderable'

RSpec.describe Renderable do
  let(:entity_class) do
    klass = Class.new { include Renderable }
    klass.const_set(:GLYPH, '●')
    klass.const_set(:COLOR_KEY, :auto)
    klass
  end

  subject(:entity) { entity_class.new }

  describe '#glyph' do
    it 'returns the class GLYPH constant' do
      expect(entity.glyph).to eq('●')
    end
  end

  describe '#color_key' do
    it 'returns the class COLOR_KEY constant' do
      expect(entity.color_key).to eq(:auto)
    end
  end
end
