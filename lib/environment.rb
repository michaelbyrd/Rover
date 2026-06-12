class Environment
  DEFAULT_SIZE = 200

  attr_reader :size

  def initialize(size: DEFAULT_SIZE)
    @size = size
  end
end
