# frozen_string_literal: true

require "thor"

module MinitestRerun
  class CLI < Thor
    include Thor::Actions

    def self.exit_on_failure?
      true
    end

    desc "exec [PATTERN]", "Run tests with failure tracking"
    method_option :verbose, type: :boolean, default: false, desc: "Verbose output"
    method_option :record, type: :boolean, default: true, desc: "Record test failures"
    def exec(pattern = nil)
      runner = Runner.new
      
      options_hash = {
        verbose: options[:verbose],
        rerun_record: options[:record]
      }
      
      success = runner.run_tests(pattern, options_hash)
      exit(success ? 0 : 1)
    end

    desc "rerun", "Rerun only failed tests"
    method_option :verbose, type: :boolean, default: false, desc: "Verbose output"
    def rerun
      runner = Runner.new
      
      options_hash = {
        verbose: options[:verbose]
      }
      
      success = runner.rerun_failed_tests(options_hash)
      exit(success ? 0 : 1)
    end

    desc "failed", "List currently failing tests"
    def failed
      runner = Runner.new
      runner.list_failed_tests
    end

    desc "clear", "Clear failure history"
    def clear
      runner = Runner.new
      runner.clear_failures
    end

    desc "config", "Display current configuration"
    def config
      runner = Runner.new
      runner.show_config
    end

    desc "version", "Show version"
    def version
      puts "minitest-rerun #{MinitestRerun::VERSION}"
    end

    private

    def colorize(text, color)
      return text unless MinitestRerun.configuration.color_output?

      case color
      when :red
        "\e[31m#{text}\e[0m"
      when :green
        "\e[32m#{text}\e[0m"
      when :yellow
        "\e[33m#{text}\e[0m"
      when :blue
        "\e[34m#{text}\e[0m"
      when :cyan
        "\e[36m#{text}\e[0m"
      else
        text
      end
    end
  end
end