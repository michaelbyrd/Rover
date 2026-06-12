require 'player_rover'
require 'camera'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { PlayerRover.new(x: 5, y: 5) }
  let(:environment) { Environment.new(size: 20) }
  let(:world)       { World.new(rover: rover, environment: environment, autonomous_rovers: [], obstacles: []) }
  let(:camera)      { Camera.new(rover: rover, world_size: 20, viewport_width: 9, viewport_height: 3) }
  subject(:renderer) { described_class.new(world: world, camera: camera) }

  def content_rows(output)
    output.lines[1..-2].map { |l| l.strip.delete('║').strip }
  end

  describe '#render' do
    it 'wraps output in a double-line border with a title' do
      lines = renderer.render.lines.map(&:strip)
      expect(lines.first).to start_with('╔')
      expect(lines.last).to start_with('╚')
      expect(lines.first).to include('ROVER CONTROL')
    end

    context 'rover at (5, 5) facing north' do
      it 'renders ▲ at the center of the viewport' do
        rows = content_rows(renderer.render)
        expect(rows[0]).to eq('· · · · · · · · ·')   # y=6
        expect(rows[1]).to eq('· · · · ▲ · · · ·')   # y=5 — rover at center column
        expect(rows[2]).to eq('· · · · · · · · ·')   # y=4
      end
    end

    context 'when rover faces east' do
      it 'shows ▶ at the rover cell' do
        rover.turn_right
        expect(content_rows(renderer.render)[1]).to eq('· · · · ▶ · · · ·')
      end
    end

    context 'when rover faces south' do
      it 'shows ▼ at the rover cell' do
        2.times { rover.turn_right }
        expect(content_rows(renderer.render)[1]).to eq('· · · · ▼ · · · ·')
      end
    end

    context 'when rover faces west' do
      it 'shows ◀ at the rover cell' do
        rover.turn_left
        expect(content_rows(renderer.render)[1]).to eq('· · · · ◀ · · · ·')
      end
    end

    context 'when an autonomous rover is in the viewport' do
      it 'renders ● at its position' do
        world_with_ar = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [AutonomousRover.new(x: 6, y: 5)],
          obstacles:         []
        )
        rows = content_rows(described_class.new(world: world_with_ar, camera: camera).render)
        expect(rows[1]).to eq('· · · · ▲ ● · · ·')
      end
    end

    context 'when an obstacle is in the viewport' do
      it 'renders ▪ at its position' do
        world_with_obs = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [],
          obstacles:         [Obstacle.new(x: 5, y: 6)]
        )
        rows = content_rows(described_class.new(world: world_with_obs, camera: camera).render)
        expect(rows[0]).to eq('· · · · ▪ · · · ·')
      end
    end

    context 'when rover is at a world edge' do
      let(:edge_rover)  { PlayerRover.new(x: 0, y: 0) }
      let(:edge_camera) { Camera.new(rover: edge_rover, world_size: 20, viewport_width: 9, viewport_height: 3) }
      let(:edge_world)  { World.new(rover: edge_rover, environment: environment, autonomous_rovers: [], obstacles: []) }

      it 'renders blank (not dots) for the fully out-of-world row' do
        rows = content_rows(described_class.new(world: edge_world, camera: edge_camera).render)
        # x_range=-4..4, y_range=-1..1 — row at y=-1 is entirely out of world
        expect(rows[2]).to eq('')
      end
    end
  end
end
