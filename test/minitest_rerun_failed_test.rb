# frozen_string_literal: true

require "test_helper"

class MinitestRerunFailedTest < Minitest::Test
  def test_version_exists
    refute_nil MinitestRerunFailed::VERSION
    assert_match(/^\d+\.\d+\.\d+/, MinitestRerunFailed::VERSION)
  end

  def test_configuration_extension
    assert_respond_to MinitestRerunFailed, :configure
    assert_respond_to MinitestRerunFailed, :configuration
    assert_respond_to MinitestRerunFailed, :reset_configuration!
  end

  def test_configure_block
    MinitestRerunFailed.configure do |config|
      config.track_failures = false
      config.failure_file = "custom_failures.json"
    end

    refute MinitestRerunFailed.configuration.track_failures
    assert_equal "custom_failures.json", MinitestRerunFailed.configuration.failure_file
  end

  def test_configuration_reset
    MinitestRerunFailed.configure do |config|
      config.track_failures = false
    end

    refute MinitestRerunFailed.configuration.track_failures

    MinitestRerunFailed.reset_configuration!
    assert MinitestRerunFailed.configuration.track_failures
  end

  def test_error_class_exists
    assert_kind_of Class, MinitestRerunFailed::Error
    assert_kind_of StandardError, MinitestRerunFailed::Error.new
  end
end
