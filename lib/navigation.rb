module Navigation
  DIRECTIONS = %i[north east south west].freeze
  DELTAS = {
    north: [ 0,  1],
    east:  [ 1,  0],
    south: [ 0, -1],
    west:  [-1,  0]
  }.freeze
end
