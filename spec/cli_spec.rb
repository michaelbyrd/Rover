require 'rover'
require 'renderer'
require 'world'
require 'cli'

RSpec.describe CLI do
  let(:world)    { instance_double(World) }
  let(:renderer) { instance_double(Renderer) }
  let(:input)    { instance_double(IO) }
  subject(:cli)  { described_class.new(world: world, renderer: renderer, input: input) }

  describe 'key dispatch' do
    it 'sends move_player_forward to world when w is pressed' do
      expect(world).to receive(:move_player_forward)
      cli.send(:dispatch, 'w')
    end

    it 'sends move_player_backward to world when s is pressed' do
      expect(world).to receive(:move_player_backward)
      cli.send(:dispatch, 's')
    end

    it 'sends turn_player_left to world when a is pressed' do
      expect(world).to receive(:turn_player_left)
      cli.send(:dispatch, 'a')
    end

    it 'sends turn_player_right to world when d is pressed' do
      expect(world).to receive(:turn_player_right)
      cli.send(:dispatch, 'd')
    end

    it 'ignores unknown keys without messaging world' do
      expect(world).not_to receive(:move_player_forward)
      expect(world).not_to receive(:move_player_backward)
      expect(world).not_to receive(:turn_player_left)
      expect(world).not_to receive(:turn_player_right)
      cli.send(:dispatch, 'x')
    end
  end

  describe '#read_key' do
    it 'reads a single keypress from the injected input' do
      allow(input).to receive(:getch).and_return('w')
      expect(cli.send(:read_key)).to eq('w')
    end
  end

  describe '#run' do
    before { allow(cli).to receive(:display) }

    it 'calls world.tick after a recognized keypress' do
      allow(input).to receive(:getch).and_return('w', 'q')
      allow(world).to receive(:move_player_forward)
      expect(world).to receive(:tick).once
      cli.run
    end

    it 'calls world.tick after an unrecognized keypress' do
      allow(input).to receive(:getch).and_return('z', 'q')
      expect(world).to receive(:tick).once
      cli.run
    end

    it 'does not call world.tick when q is pressed' do
      allow(input).to receive(:getch).and_return('q')
      expect(world).not_to receive(:tick)
      cli.run
    end
  end
end
