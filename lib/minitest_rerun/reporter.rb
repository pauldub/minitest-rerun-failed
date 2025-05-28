# frozen_string_literal: true

require "minitest"

module MinitestRerun
  class Reporter < Minitest::StatisticsReporter
    def initialize(io = $stdout, options = {})
      super
      @failure_tracker = FailureTracker.new
      @options = options
      @verbose = options[:rerun_verbose] || MinitestRerun.configuration.verbose

      clear_failures_if_requested
    end

    def start
      super
      log_verbose("MinitestRerun reporter started")

      if @options[:rerun_failed]
        log_verbose("Rerun mode: only failed tests will be executed")
      elsif @options[:rerun_record]
        log_verbose("Record mode: test failures will be tracked")
      end
    end

    def record(result)
      super

      return unless should_track_failures?

      if result.passed?
        @failure_tracker.record_success(result)
        log_verbose("Recorded success: #{result.klass}##{result.name}")
      elsif result.failure || result.error? || result.skipped?
        @failure_tracker.record_failure(result)
        log_verbose("Recorded failure: #{result.klass}##{result.name}")
      end
    end

    def report
      super

      return unless should_track_failures?

      @failure_tracker.save_failures

      if @failure_tracker.has_failures?
        print_failure_summary
      elsif MinitestRerun.configuration.clear_on_success && failures.zero?
        @failure_tracker.clear_failures!
        log_verbose("Cleared failures due to successful test run")
      end
    end

    private

    def should_track_failures?
      @options[:rerun_record] ||
        MinitestRerun.configuration.track_failures ||
        @options[:rerun_failed]
    end

    def clear_failures_if_requested
      return unless @options[:rerun_clear]

      @failure_tracker.clear_failures!
      log_verbose("Cleared failure history")
    end

    def print_failure_summary
      return unless @verbose || @options[:rerun_verbose]

      io.puts
      io.puts colorize("Failure Summary:", :cyan)
      io.puts colorize(@failure_tracker.failures_summary, :yellow)

      return unless @failure_tracker.failure_count.positive?

      io.puts
      io.puts colorize("To rerun failed tests:", :cyan)
      io.puts colorize("  minitest-rerun rerun", :green)
    end

    def log_verbose(message)
      return unless @verbose

      io.puts colorize("[MinitestRerun] #{message}", :blue)
    end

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
