# frozen_string_literal: true

require 'rover'
require 'environment'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { Rover.new }
  let(:environment) { Environment.new(size: 3) }
  subject(:renderer) { described_class.new(rover: rover, environment: environment) }

  describe '#render' do
    context 'when rover is at (0, 0) facing north' do
      it 'places ^ in the bottom-left cell' do
        rows = renderer.render.lines.map(&:strip)
        expect(rows[0]).to eq('· · ·')
        expect(rows[1]).to eq('· · ·')
        expect(rows[2]).to eq('^ · ·')
      end
    end

    context 'when rover faces east' do
      it 'shows > at the rover cell' do
        rover.turn_right
        expect(renderer.render.lines.map(&:strip).last).to eq('> · ·')
      end
    end

    context 'when rover faces south' do
      it 'shows v at the rover cell' do
        2.times { rover.turn_right }
        expect(renderer.render.lines.map(&:strip).last).to eq('v · ·')
      end
    end

    context 'when rover faces west' do
      it 'shows < at the rover cell' do
        rover.turn_left
        expect(renderer.render.lines.map(&:strip).last).to eq('< · ·')
      end
    end

    context 'when rover is at (1, 2) in a 3x3 grid' do
      it 'renders the glyph at the correct row and column' do
        rover.turn_right   # east
        rover.move_forward # (1, 0)
        rover.turn_left    # north
        rover.move_forward # (1, 1)
        rover.move_forward # (1, 2)
        rows = renderer.render.lines.map(&:strip)
        expect(rows[0]).to eq('· ^ ·')
      end
    end

    context 'when rover has walked off the grid' do
      it 'renders all dots and an off-grid notice' do
        rover.move_backward  # (0, -1)
        output = renderer.render
        rows = output.lines.map(&:strip)
        expect(rows[0]).to eq('· · ·')
        expect(rows[1]).to eq('· · ·')
        expect(rows[2]).to eq('· · ·')
        expect(output).to include('[rover off-grid at (0, -1)]')
      end
    end
  end
end
