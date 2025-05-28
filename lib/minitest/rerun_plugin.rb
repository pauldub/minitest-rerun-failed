# frozen_string_literal: true

require "minitest"
require_relative "../minitest_rerun"

module Minitest
  def self.plugin_rerun_init(options)
    MinitestRerun.configuration.options = options
    
    if options[:rerun_failed] || options[:rerun_record]
      reporter = MinitestRerun::Reporter.new(options[:io], options)
      Minitest.reporter << reporter
    end
  end

  def self.plugin_rerun_options(opts, options)
    opts.on("--rerun-failed", "Rerun only previously failed tests") do
      options[:rerun_failed] = true
    end
    
    opts.on("--rerun-record", "Record test failures for future reruns") do
      options[:rerun_record] = true
    end
    
    opts.on("--rerun-clear", "Clear failure history before running tests") do
      options[:rerun_clear] = true
    end
    
    opts.on("--rerun-verbose", "Verbose output for rerun operations") do
      options[:rerun_verbose] = true
    end
  end
end