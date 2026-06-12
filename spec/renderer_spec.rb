require 'player_rover'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { PlayerRover.new }
  let(:environment) { Environment.new(size: 3) }
  let(:world) do
    World.new(rover: rover, environment: environment, autonomous_rovers: [], obstacles: [])
  end
  subject(:renderer) { described_class.new(world: world) }

  def content_rows(output)
    output.lines[1..-2].map { |l| l.strip.delete('║').strip }
  end

  describe '#render' do
    it 'wraps the grid in a double-line border with a title' do
      lines = renderer.render.lines.map(&:strip)
      expect(lines.first).to start_with('╔')
      expect(lines.last).to start_with('╚')
      expect(lines.first).to include('ROVER CONTROL')
    end

    context 'when rover is at (0, 0) facing north' do
      it 'places ▲ in the bottom-left cell' do
        rows = content_rows(renderer.render)
        expect(rows[0]).to eq('· · ·')
        expect(rows[1]).to eq('· · ·')
        expect(rows[2]).to eq('▲ · ·')
      end
    end

    context 'when rover faces east' do
      it 'shows ▶ at the rover cell' do
        rover.turn_right
        expect(content_rows(renderer.render).last).to eq('▶ · ·')
      end
    end

    context 'when rover faces south' do
      it 'shows ▼ at the rover cell' do
        2.times { rover.turn_right }
        expect(content_rows(renderer.render).last).to eq('▼ · ·')
      end
    end

    context 'when rover faces west' do
      it 'shows ◀ at the rover cell' do
        rover.turn_left
        expect(content_rows(renderer.render).last).to eq('◀ · ·')
      end
    end

    context 'when rover is at (1, 2) in a 3x3 grid' do
      it 'renders the glyph at the correct row and column' do
        rover.turn_right   # east
        rover.move_forward # (1, 0)
        rover.turn_left    # north
        rover.move_forward # (1, 1)
        rover.move_forward # (1, 2)
        rows = content_rows(renderer.render)
        expect(rows[0]).to eq('· ▲ ·')
      end
    end

    context 'when an autonomous rover is on the grid' do
      it 'renders ● at the autonomous rover position' do
        world_with_ar = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [AutonomousRover.new(x: 2, y: 2)],
          obstacles:         []
        )
        rows = content_rows(described_class.new(world: world_with_ar).render)
        expect(rows[0]).to eq('· · ●')
      end
    end

    context 'when an obstacle is on the grid' do
      it 'renders ▪ at the obstacle position' do
        world_with_obs = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [],
          obstacles:         [Obstacle.new(x: 1, y: 1)]
        )
        rows = content_rows(described_class.new(world: world_with_obs).render)
        expect(rows[1]).to eq('· ▪ ·')
      end
    end
  end
end
