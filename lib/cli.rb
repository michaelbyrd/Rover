require 'io/console'
require 'tty-cursor'

class CLI
  COMMANDS = {
    'w' => :move_player_forward,
    's' => :move_player_backward,
    'a' => :turn_player_left,
    'd' => :turn_player_right
  }.freeze

  def initialize(world:, renderer:, input: $stdin)
    @world         = world
    @renderer      = renderer
    @input         = input
    @lines_printed = nil
  end

  def run
    system('clear')
    loop do
      display
      key = read_key
      break if key == 'q'

      dispatch(key)
      world.tick
    end
  end

  private

  attr_reader :world, :renderer, :input, :lines_printed

  def display
    output = [renderer.render, status_line].join("\n")
    if lines_printed
      print TTY::Cursor.up(lines_printed)
      print "\e[J"
    end
    puts output
    @lines_printed = output.lines.count + 1
  end

  def status_line
    world.status
  end

  def read_key
    input.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    world.public_send(command) if command
  end
end
