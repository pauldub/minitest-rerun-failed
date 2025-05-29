# frozen_string_literal: true

require_relative "minitest_rerun_failed/version"
require_relative "minitest_rerun_failed/configuration"
require_relative "minitest_rerun_failed/failure_tracker"
require_relative "minitest_rerun_failed/reporter"
require_relative "minitest_rerun_failed/runner"
require_relative "minitest_rerun_failed/cli"

module MinitestRerunFailed
  class Error < StandardError; end

  extend Configuration

  # Automatically set up reporter when minitest is available
  begin
    require "minitest"
    
    # Add our reporter when Minitest is ready
    Minitest.after_run do
      # Reporter is added via the runner when needed
    end
  rescue LoadError
    # Minitest not available
  end

  # Load Rails integration if Rails is available
  begin
    require "rails"
    require_relative "minitest_rerun_failed/railtie"
  rescue LoadError
    # Rails not available, skip loading railtie
  end
end
