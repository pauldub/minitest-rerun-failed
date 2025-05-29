# frozen_string_literal: true

require "rails/test_runner"

module MinitestRerunFailed
  # Custom Rails test runner that automatically tracks failures
  class RailsRunner < Rails::TestRunner
    def initialize(*)
      super
      # Set up global failure tracking for this test run
      $minitest_rerun_failures = []
      setup_failure_tracking
    end

    private

    def setup_failure_tracking
      # Hook into Minitest::Runnable to capture test results
      unless Minitest::Runnable.method_defined?(:minitest_rerun_original_run)
        Minitest::Runnable.class_eval do
          alias_method :minitest_rerun_original_run, :run
          
          def run
            result = minitest_rerun_original_run
            
            # Capture this result for our tracker
            $minitest_rerun_failures << result if $minitest_rerun_failures
            
            result
          end
        end
      end
      
      # At program exit, process all results with our tracker
      at_exit do
        save_failures_at_exit
      end
    end

    def save_failures_at_exit
      return unless $minitest_rerun_failures && $minitest_rerun_failures.any?

      tracker = MinitestRerunFailed::FailureTracker.new
      
      $minitest_rerun_failures.each do |result|
        if result.passed?
          tracker.record_success(result)
        elsif result.failure || result.error? || result.skipped?
          tracker.record_failure(result)
        end
      end
      
      tracker.save_failures
    end
  end
end