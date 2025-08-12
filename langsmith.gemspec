# frozen_string_literal: true

require_relative "lib/langsmith/version"

Gem::Specification.new do |spec|
  spec.name = "langsmithrb"
  spec.version = Langsmith::VERSION
  spec.authors = ["Chris Davis"]
  spec.email = ["chris@example.com"]

  spec.summary = "Ruby client for LangSmith - LLM observability and evaluation platform"
  spec.description = "Ruby client for LangSmith - LLM observability and evaluation platform for LangChain"
  spec.homepage = "https://rubygems.org/gems/langsmithrb"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/cdaviis/langsmithrb"
  spec.metadata["changelog_uri"] = "https://github.com/cdaviis/langsmithrb/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://rubydoc.info/gems/langsmithrb"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "LICENSE.txt", "Rakefile", "README.md"]
  end

  # dependencies
  spec.add_dependency "faraday", "~> 2.7"
  spec.add_dependency "json", "~> 2.6"
  spec.add_dependency "zeitwerk", "~> 2.5"

  # development dependencies
  spec.add_development_dependency "dotenv-rails", "~> 3.1.6"
  spec.add_development_dependency "pry-byebug", "~> 3.11.0"
  spec.add_development_dependency "yard", "~> 0.9.34"
  spec.add_development_dependency "rdiscount", "~> 2.2.7" # for github-flavored markdown in yard
  spec.add_development_dependency "vcr"
  spec.add_development_dependency "webmock"
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "standard", "~> 1.31"
end
