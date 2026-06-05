require 'io/console'

class CLI
  COMMANDS = {
    'w' => :move_player_forward,
    's' => :move_player_backward,
    'a' => :turn_player_left,
    'd' => :turn_player_right
  }.freeze

  def initialize(world:, renderer:, input: $stdin)
    @world    = world
    @renderer = renderer
    @input    = input
  end

  def run
    loop do
      display
      key = read_key
      break if key == 'q'

      dispatch(key)
      world.tick
    end
  end

  private

  attr_reader :world, :renderer, :input

  def display
    system('clear')
    puts renderer.render
    puts status_line
  end

  def status_line
    world.rover.status
  end

  def read_key
    input.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    world.public_send(command) if command
  end
end
