# frozen_string_literal: true

require "yaml"
require "pathname"

module MinitestRerun
  module Configuration
    DEFAULT_CONFIG = {
      track_failures: true,
      failure_file: ".minitest-failures.json",
      clear_on_success: false,
      pattern: "test/**/*_test.rb",
      verbose: false,
      color: "auto",
      max_reruns: 3,
      rerun_sleep: 0.1,
      rails_rake_task: "test"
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
      attr_accessor :track_failures, :failure_file, :clear_on_success,
                    :pattern, :verbose, :color, :max_reruns, :rerun_sleep,
                    :rails_rake_task, :options

      def initialize
        DEFAULT_CONFIG.each do |key, value|
          instance_variable_set("@#{key}", value)
        end
        @options = {}
        load_config_file
        load_environment_variables
      end

      def failure_file_path
        Pathname.new(@failure_file).expand_path
      end

      def color_output?
        case @color
        when "auto"
          $stdout.tty? && ENV["TERM"] != "dumb"
        when "always", true
          true
        else
          false
        end
      end

      private

      def load_config_file
        config_files = [
          ".minitest-rerun.yml",
          File.expand_path("~/.minitest-rerun.yml")
        ]

        config_files.each do |file|
          next unless File.exist?(file)

          config = YAML.load_file(file)
          config.each do |key, value|
            setter = "#{key}="
            send(setter, value) if respond_to?(setter)
          end
          break
        end
      rescue Psych::SyntaxError => e
        warn "Warning: Invalid YAML in configuration file: #{e.message}"
      end

      def load_environment_variables
        ENV.each do |key, value|
          next unless key.start_with?("MINITEST_RERUN_")

          config_key = key.sub("MINITEST_RERUN_", "").downcase
          setter = "#{config_key}="
          
          if respond_to?(setter)
            parsed_value = parse_env_value(value)
            send(setter, parsed_value)
          end
        end
      end

      def parse_env_value(value)
        case value.downcase
        when "true"
          true
        when "false"
          false
        when /^\d+$/
          value.to_i
        when /^\d+\.\d+$/
          value.to_f
        else
          value
        end
      end
    end
  end
end