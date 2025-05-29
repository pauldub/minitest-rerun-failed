# frozen_string_literal: true

require "rails/railtie"

module MinitestRerunFailed
  class Railtie < Rails::Railtie
    railtie_name :minitest_rerun_failed

    rake_tasks do
      load "minitest_rerun_failed/tasks/rerun.rake"
    end

    generators do
      require "minitest_rerun_failed/generators/install_generator"
    end

    config.before_configuration do
      # Ensure our plugin is loaded in Rails test environment
      if Rails.env.test?
        # Add our lib path to load path if not already there
        lib_path = File.expand_path("../../", __dir__)
        $LOAD_PATH.unshift(lib_path) unless $LOAD_PATH.include?(lib_path)
      end
    end

    # Hook into Rails test runner automatically
    config.after_initialize do
      if Rails.env.test?
        require_relative "rails_runner"
        
        # Replace Rails::TestRunner with our custom runner
        Rails.send(:remove_const, :TestRunner) if defined?(Rails::TestRunner)
        Rails.const_set(:TestRunner, MinitestRerunFailed::RailsRunner)
      end
    end
  end
end
