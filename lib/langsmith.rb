# frozen_string_literal: true

require "logger"
require "langsmith/version"

module Langsmith
  class << self
    # @return [Logger]
    attr_accessor :logger
    # @return [Pathname]
    attr_reader :root
    # @return [String]
    attr_accessor :api_key
    # @return [String]
    attr_accessor :api_url
  end

  module Errors
    class BaseError < StandardError; end
    class AuthenticationError < BaseError; end
    class APIError < BaseError; end
    class ResourceNotFoundError < BaseError; end
  end

  module Colorizer
    class << self
      def red(str)
        "\e[31m#{str}\e[0m"
      end

      def green(str)
        "\e[32m#{str}\e[0m"
      end

      def yellow(str)
        "\e[33m#{str}\e[0m"
      end

      def blue(str)
        "\e[34m#{str}\e[0m"
      end

      def colorize_logger_msg(msg, severity)
        return msg unless msg.is_a?(String)

        return red(msg) if severity.to_sym == :ERROR
        return yellow(msg) if severity.to_sym == :WARN
        msg
      end
    end
  end

  LOGGER_OPTIONS = {
    progname: "Langsmith.rb",

    formatter: ->(severity, time, progname, msg) do
      Logger::Formatter.new.call(
        severity,
        time,
        "[#{progname}]",
        Colorizer.colorize_logger_msg(msg, severity)
      )
    end
  }.freeze

  # Default API URL for LangSmith
  DEFAULT_API_URL = "https://api.smith.langchain.com".freeze

  # Set default logger
  self.logger ||= ::Logger.new($stdout, **LOGGER_OPTIONS)
  
  # Set root path
  @root = Pathname.new(__dir__)
  
  # Set default API URL
  @api_url = DEFAULT_API_URL
end

# Load the Langsmith components
require "langsmith/client"
require "langsmith/run"
require "langsmith/dataset"
require "langsmith/evaluation"
require "langsmith/feedback"
require "langsmith/project"
require "langsmith/trace"
