# frozen_string_literal: true

require "rails/generators/base"

module MinitestRerun
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      desc "Install minitest-rerun configuration files"

      def copy_initializer
        template "initializer.rb", "config/initializers/minitest_rerun.rb"
      end

      def copy_config
        template "config.yml", ".minitest-rerun.yml"
      end

      def show_readme
        readme "README" if behavior == :invoke
      end

      private

      def readme(path)
        say File.read(File.join(source_paths.first, "#{path}.txt"))
      end
    end
  end
end
