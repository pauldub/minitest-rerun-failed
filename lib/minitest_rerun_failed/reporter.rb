# frozen_string_literal: true

require "minitest"

module MinitestRerunFailed
  class Reporter < Minitest::StatisticsReporter
    def initialize(io = $stdout, options = {})
      super
      @failure_tracker = FailureTracker.new
      @options = options
    end

    def start
      super
    end

    def record(result)
      super

      return unless should_track_failures?

      if result.passed?
        @failure_tracker.record_success(result)
      elsif result.failure || result.error? || result.skipped?
        @failure_tracker.record_failure(result)
      end
    end

    def report
      super

      return unless should_track_failures?

      @failure_tracker.save_failures

      if @failure_tracker.has_failures?
        print_failure_summary
      end
    end

    private

    def should_track_failures?
      MinitestRerunFailed.configuration.track_failures
    end


    def print_failure_summary
      if @failure_tracker.failure_count.positive?
        io.puts "\nTo rerun failed tests: minitest-rerun-failed rerun"
      end
    end
  end
end
