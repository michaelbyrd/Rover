require 'io/console'

class CLI
  COMMANDS = {
    'w' => :move_forward,
    's' => :move_backward,
    'a' => :turn_left,
    'd' => :turn_right
  }.freeze

  attr_reader :rover, :renderer

  def initialize(rover:, renderer:)
    @rover = rover
    @renderer = renderer
  end

  def run
    loop do
      display
      input = read_key
      break if input == 'q'
      dispatch(input)
    end
  end

  private

  def display
    system('clear')
    puts renderer.render
    puts status_line
  end

  def status_line
    x, y = rover.position
    "Position: (#{x}, #{y}) | Facing: #{rover.direction}"
  end

  def read_key
    $stdin.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    rover.public_send(command) if command
  end
end
