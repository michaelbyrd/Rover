class Environment
  DEFAULT_SIZE = 20

  attr_reader :size

  def initialize(size: DEFAULT_SIZE)
    @size = size
  end
end
