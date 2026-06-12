require 'spec_helper'
require 'palette'

RSpec.describe Palette do
  describe '.render' do
    it 'returns the entity glyph as a string' do
      entity = double('entity', glyph: '●', color_key: :auto)
      expect(Palette.render(entity)).to eq('●')
    end
  end

  describe '.render_empty' do
    it 'returns the empty cell glyph' do
      expect(Palette.render_empty).to eq('·')
    end
  end

  describe '.colorize_border' do
    it 'returns the border string unchanged (colorization disabled)' do
      expect(Palette.colorize_border('╔══╗')).to eq('╔══╗')
    end
  end
end
