require 'io/console'
require 'tty-cursor'

class CLI
  TICK_INTERVAL = 0.5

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
    input.raw { game_loop }
  end

  private

  attr_reader :world, :renderer, :input, :lines_printed

  def game_loop
    last_tick = Time.now
    loop do
      display
      timeout = [TICK_INTERVAL - (Time.now - last_tick), 0].max
      ready = wait_for_input(timeout)
      if ready
        key = read_key
        break if key == 'q'

        dispatch(key)
      else
        world.tick
        last_tick = Time.now
      end
    end
  end

  def display
    output = [renderer.render, status_line].join("\n")
    if lines_printed
      print "\r"
      print TTY::Cursor.up(lines_printed)
      print "\e[J"
    end
    print "#{output.gsub("\n", "\r\n")}\r\n"
    @lines_printed = output.lines.count + 1
  end

  def status_line
    world.status
  end

  def wait_for_input(timeout)
    IO.select([input], nil, nil, timeout)
  end

  def read_key
    input.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    world.public_send(command) if command
  end
end
