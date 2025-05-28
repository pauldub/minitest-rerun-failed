# frozen_string_literal: true

require "test_helper"

class MinitestRerunTest < Minitest::Test
  def test_version_exists
    refute_nil MinitestRerun::VERSION
    assert_match(/^\d+\.\d+\.\d+/, MinitestRerun::VERSION)
  end

  def test_configuration_extension
    assert_respond_to MinitestRerun, :configure
    assert_respond_to MinitestRerun, :configuration
    assert_respond_to MinitestRerun, :reset_configuration!
  end

  def test_configure_block
    MinitestRerun.configure do |config|
      config.verbose = true
      config.failure_file = "custom_failures.json"
    end

    assert MinitestRerun.configuration.verbose
    assert_equal "custom_failures.json", MinitestRerun.configuration.failure_file
  end

  def test_configuration_reset
    MinitestRerun.configure do |config|
      config.verbose = true
    end

    assert MinitestRerun.configuration.verbose

    MinitestRerun.reset_configuration!
    refute MinitestRerun.configuration.verbose
  end

  def test_error_class_exists
    assert_kind_of Class, MinitestRerun::Error
    assert_kind_of StandardError, MinitestRerun::Error.new
  end
end
