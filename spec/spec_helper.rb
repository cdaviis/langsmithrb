# frozen_string_literal: true

require "langsmith"
require "dotenv"
require "vcr"
require "webmock/rspec"

# Load environment variables from .env file
Dotenv.load

# Configure VCR
VCR.configure do |config|
  config.cassette_library_dir = "spec/fixtures/vcr_cassettes"
  config.hook_into :webmock
  config.configure_rspec_metadata!
  
  # Filter out sensitive information
  config.filter_sensitive_data("<LANGSMITH_API_KEY>") { ENV["LANGSMITH_API_KEY"] }
  config.filter_sensitive_data("<LANGSMITH_API_URL>") { ENV["LANGSMITH_API_URL"] || Langsmith::DEFAULT_API_URL }
end

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
