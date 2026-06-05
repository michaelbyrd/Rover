# frozen_string_literal: true

require 'rover'
require 'renderer'
require 'cli'

RSpec.describe CLI do
  let(:rover)    { instance_double(Rover) }
  let(:renderer) { instance_double(Renderer) }
  let(:input)    { instance_double(IO) }
  subject(:cli)  { described_class.new(rover: rover, renderer: renderer, input: input) }

  describe 'key dispatch' do
    it 'sends move_forward to rover when w is pressed' do
      expect(rover).to receive(:move_forward)
      cli.send(:dispatch, 'w')
    end

    it 'sends move_backward to rover when s is pressed' do
      expect(rover).to receive(:move_backward)
      cli.send(:dispatch, 's')
    end

    it 'sends turn_left to rover when a is pressed' do
      expect(rover).to receive(:turn_left)
      cli.send(:dispatch, 'a')
    end

    it 'sends turn_right to rover when d is pressed' do
      expect(rover).to receive(:turn_right)
      cli.send(:dispatch, 'd')
    end

    it 'ignores unknown keys without messaging rover' do
      expect(rover).not_to receive(:move_forward)
      expect(rover).not_to receive(:move_backward)
      expect(rover).not_to receive(:turn_left)
      expect(rover).not_to receive(:turn_right)
      cli.send(:dispatch, 'x')
    end
  end

  describe '#read_key' do
    it 'reads a single keypress from the injected input' do
      allow(input).to receive(:getch).and_return('w')
      expect(cli.send(:read_key)).to eq('w')
    end
  end
end
