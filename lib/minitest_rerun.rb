# frozen_string_literal: true

require_relative "minitest_rerun/version"
require_relative "minitest_rerun/configuration"
require_relative "minitest_rerun/failure_tracker"
require_relative "minitest_rerun/reporter"
require_relative "minitest_rerun/runner"
require_relative "minitest_rerun/cli"

module MinitestRerun
  class Error < StandardError; end
  
  extend Configuration
  
  # Load Rails integration if Rails is available
  begin
    require "rails"
    require_relative "minitest_rerun/railtie"
  rescue LoadError
    # Rails not available, skip loading railtie
  end
end