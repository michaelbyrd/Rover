$LOAD_PATH.unshift(File.join(File.dirname(__FILE__), '..', 'lib'))

require 'colorize'
require 'rspec'
require 'pry'
require 'pry-byebug'

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before(:suite) { String.disable_colorization(true) }
end
