# frozen_string_literal: true

require "English"
require "open3"

module MinitestRerunFailed
  class Runner
    attr_reader :config, :failure_tracker

    def initialize
      @config = MinitestRerunFailed.configuration
      @failure_tracker = FailureTracker.new
    end

    def run_tests(pattern = nil)
      test_pattern = pattern || @config.pattern
      files = expand_test_pattern(test_pattern)

      return false if files.empty?

      command = build_test_command(files)
      execute_command(command)
    end

    def rerun_failed_tests
      unless @failure_tracker.has_failures?
        puts "No failed tests to rerun"
        return true
      end

      puts "Rerunning #{@failure_tracker.failure_count} failed test(s)..."

      failed_files = @failure_tracker.failed_test_files
      return false if failed_files.empty?

      command = build_test_command(failed_files)
      execute_command(command)
    end

    def list_failed_tests
      unless @failure_tracker.has_failures?
        puts "No failed tests found"
        return
      end

      puts "Failed tests (#{@failure_tracker.failure_count}):"
      puts

      @failure_tracker.failed_test_methods.each do |method|
        puts "  • #{method}"
      end
    end

    def clear_failures
      @failure_tracker.clear_failures!
      puts "Cleared all failure records"
    end


    private

    def expand_test_pattern(pattern)
      if pattern.is_a?(Array)
        pattern.flat_map { |p| Dir.glob(p) }
      else
        Dir.glob(pattern)
      end.uniq.sort
    end

    def build_test_command(files)
      cmd = ["ruby"]

      # Add load paths - include absolute path to our lib directory  
      lib_path = File.expand_path("../../../lib", __dir__)
      cmd << "-I#{lib_path}:lib:test"

      # Create a temporary plugin file
      plugin_file = create_plugin_file
      cmd << "-r" << plugin_file.path.gsub(/\.rb$/, '')

      # Add minitest autorun
      cmd << "-r" << "minitest/autorun"

      # Add files to test
      cmd.concat(files)

      cmd
    end

    def create_plugin_file
      require 'tempfile'
      
      plugin_file = Tempfile.new(['minitest_rerun_plugin', '.rb'])
      plugin_file.write(<<~RUBY)
        require 'minitest_rerun_failed'
        
        # Store failures globally and save them at exit
        $minitest_failures = []
        
        # Hook into Minitest::Runnable to capture test results
        module Minitest
          class Runnable
            alias_method :original_run, :run
            
            def run
              result = original_run
              
              # Capture this result for our tracker
              $minitest_failures << result
              
              result
            end
          end
        end
        
        # At program exit, process all results with our tracker
        at_exit do
          tracker = MinitestRerunFailed::FailureTracker.new
          
          $minitest_failures.each do |result|
            if result.passed?
              tracker.record_success(result)
            elsif result.failure || result.error? || result.skipped?
              tracker.record_failure(result)
            end
          end
          
          tracker.save_failures
        end
      RUBY
      plugin_file.close
      
      at_exit { plugin_file.unlink }
      plugin_file
    end

    def execute_command(command)
      system(*command)
      exit_code = $CHILD_STATUS.exitstatus

      case exit_code
      when 0
        true
      when 1
        false
      else
        puts "Test execution error (exit code: #{exit_code})"
        false
      end
    end

  end
end
