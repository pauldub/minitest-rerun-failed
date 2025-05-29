# frozen_string_literal: true

require "pathname"

module MinitestRerunFailed
  module Configuration
    DEFAULT_CONFIG = {
      track_failures: true,
      failure_file: ".minitest-failures.json",
      pattern: "test/**/*_test.rb"
    }.freeze

    def configure
      yield configuration
    end

    def configuration
      @configuration ||= Config.new
    end

    def reset_configuration!
      @configuration = nil
    end

    class Config
      attr_accessor :track_failures, :failure_file, :pattern

      def initialize
        DEFAULT_CONFIG.each do |key, value|
          instance_variable_set("@#{key}", value)
        end
      end

      def failure_file_path
        Pathname.new(@failure_file).expand_path
      end
    end
  end
end
