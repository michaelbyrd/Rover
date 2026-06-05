require 'rspec'
require 'pry'
require 'pry-byebug'

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
