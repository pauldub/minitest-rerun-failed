# frozen_string_literal: true

require "open3"

module MinitestRerun
  class Runner
    attr_reader :config, :failure_tracker

    def initialize
      @config = MinitestRerun.configuration
      @failure_tracker = FailureTracker.new
    end

    def run_tests(pattern = nil, options = {})
      test_pattern = pattern || @config.pattern
      files = expand_test_pattern(test_pattern)
      
      return false if files.empty?

      command = build_test_command(files, options)
      execute_command(command)
    end

    def rerun_failed_tests(options = {})
      unless @failure_tracker.has_failures?
        puts colorize("No failed tests to rerun", :green)
        return true
      end

      puts colorize("Rerunning #{@failure_tracker.failure_count} failed test(s)...", :cyan)
      
      failed_files = @failure_tracker.failed_test_files
      return false if failed_files.empty?

      command = build_test_command(failed_files, options.merge(rerun_failed: true))
      execute_command(command)
    end

    def list_failed_tests
      unless @failure_tracker.has_failures?
        puts colorize("No failed tests found", :green)
        return
      end

      puts colorize("Failed tests (#{@failure_tracker.failure_count}):", :yellow)
      puts
      
      @failure_tracker.failed_test_methods.each do |method|
        puts colorize("  • #{method}", :red)
      end
    end

    def clear_failures
      @failure_tracker.clear_failures!
      puts colorize("Cleared all failure records", :green)
    end

    def show_config
      puts colorize("MinitestRerun Configuration:", :cyan)
      puts
      
      config_items = [
        ["Track failures", @config.track_failures],
        ["Failure file", @config.failure_file],
        ["Clear on success", @config.clear_on_success],
        ["Test pattern", @config.pattern],
        ["Verbose output", @config.verbose],
        ["Color output", @config.color],
        ["Max reruns", @config.max_reruns],
        ["Rerun sleep", @config.rerun_sleep]
      ]

      config_items.each do |name, value|
        puts "  #{name.ljust(20)}: #{colorize(value.to_s, :green)}"
      end

      puts
      puts colorize("Failure summary:", :cyan)
      puts "  #{@failure_tracker.failures_summary}"
    end

    private

    def expand_test_pattern(pattern)
      if pattern.is_a?(Array)
        pattern.flat_map { |p| Dir.glob(p) }
      else
        Dir.glob(pattern)
      end.uniq.sort
    end

    def build_test_command(files, options = {})
      cmd = ["ruby"]
      
      # Add minitest plugin argument
      cmd << "-Ilib:test"
      
      # Add require statements
      cmd << "-r" << "minitest/autorun"
      
      if options[:rerun_failed] || options[:rerun_record]
        cmd << "-r" << "minitest/rerun_plugin"
      end

      # Add minitest options
      minitest_args = []
      
      if options[:rerun_failed]
        minitest_args << "--rerun-failed"
      end
      
      if options[:rerun_record] || @config.track_failures
        minitest_args << "--rerun-record"
      end
      
      if options[:verbose] || @config.verbose
        minitest_args << "--verbose"
      end

      # Add files to test
      cmd.concat(files)
      
      # Add minitest arguments after --
      unless minitest_args.empty?
        cmd << "--"
        cmd.concat(minitest_args)
      end

      cmd
    end

    def execute_command(command)
      puts colorize("Running: #{command.join(' ')}", :blue) if @config.verbose

      system(*command)
      exit_code = $?.exitstatus

      case exit_code
      when 0
        puts colorize("Tests passed!", :green) if @config.verbose
        true
      when 1
        puts colorize("Tests failed", :red) if @config.verbose
        false
      else
        puts colorize("Test execution error (exit code: #{exit_code})", :red)
        false
      end
    end

    def colorize(text, color)
      return text unless @config.color_output?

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