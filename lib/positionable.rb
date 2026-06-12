module Positionable
  def position
    [x, y]
  end

  private

  attr_reader :x, :y
end
