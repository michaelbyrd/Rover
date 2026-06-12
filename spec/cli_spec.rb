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

  describe '#display' do
    before do
      allow(renderer).to receive(:render).and_return("row1\nrow2\nrow3")
      allow(world).to receive(:status).and_return('status line')
      allow(cli).to receive(:puts)
      allow(cli).to receive(:print)
    end

    it 'starts with lines_printed unset' do
      expect(cli.send(:lines_printed)).to be_nil
    end

    it 'sets lines_printed after the first call' do
      cli.send(:display)
      expect(cli.send(:lines_printed)).to be > 0
    end
  end

  describe '#run' do
    before do
      allow(cli).to receive(:display)
      allow(cli).to receive(:system)
      allow(input).to receive(:raw).and_yield
    end

    let(:input_ready) { [[input], [], []] }

    it 'calls world.tick when wait_for_input times out' do
      allow(cli).to receive(:wait_for_input).and_return(nil, input_ready)
      allow(cli).to receive(:read_key).and_return('q')
      expect(world).to receive(:tick).once
      cli.run
    end

    it 'does not call world.tick when a key is pressed' do
      allow(cli).to receive(:wait_for_input).and_return(input_ready)
      allow(cli).to receive(:read_key).and_return('q')
      expect(world).not_to receive(:tick)
      cli.run
    end
  end
end
