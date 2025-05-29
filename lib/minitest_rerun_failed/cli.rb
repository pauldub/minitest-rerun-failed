# frozen_string_literal: true

require "thor"

module MinitestRerunFailed
  class CLI < Thor
    include Thor::Actions

    def self.exit_on_failure?
      true
    end

    desc "exec [PATTERN]", "Run tests with failure tracking"
    def exec(pattern = nil)
      runner = Runner.new
      success = runner.run_tests(pattern)
      exit(success ? 0 : 1)
    end

    desc "rerun", "Rerun only failed tests"
    def rerun
      runner = Runner.new
      success = runner.rerun_failed_tests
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


  end
end
