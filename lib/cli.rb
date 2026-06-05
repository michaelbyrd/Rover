# frozen_string_literal: true

require 'io/console'

class CLI
  COMMANDS = {
    'w' => :move_forward,
    's' => :move_backward,
    'a' => :turn_left,
    'd' => :turn_right
  }.freeze

  def initialize(rover:, renderer:, input: $stdin)
    @rover = rover
    @renderer = renderer
    @input = input
  end

  def run
    loop do
      display
      key = read_key
      break if key == 'q'

      dispatch(key)
    end
  end

  private

  attr_reader :rover, :renderer, :input

  def display
    system('clear')
    puts renderer.render
    puts status_line
  end

  def status_line
    rover.status
  end

  def read_key
    input.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    rover.public_send(command) if command
  end
end
