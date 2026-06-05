# frozen_string_literal: true

class Environment
  DEFAULT_SIZE = 10

  attr_reader :size

  def initialize(size: DEFAULT_SIZE)
    @size = size
  end
end
