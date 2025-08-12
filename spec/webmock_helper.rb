# frozen_string_literal: true

require "spec_helper"

# Disable VCR for these tests
VCR.turn_off!

# Enable WebMock
WebMock.enable!
WebMock.disable_net_connect!

RSpec.configure do |config|
  config.before(:each) do
    WebMock.reset!
  end
end
