# frozen_string_literal: true

require "test_helper"
require "thor/util"

class CLITest < Minitest::Test
  def setup
    super
    @cli = MinitestRerunFailed::CLI.new
  end


  def test_failed_command_with_no_failures
    # Mock runner to return no failures
    runner = Minitest::Mock.new
    runner.expect :list_failed_tests, nil

    MinitestRerunFailed::Runner.stub :new, runner do
      @cli.failed
    end

    runner.verify
  end

  def test_clear_command
    runner = Minitest::Mock.new
    runner.expect :clear_failures, nil

    MinitestRerunFailed::Runner.stub :new, runner do
      @cli.clear
    end

    runner.verify
  end


  def test_cli_inherits_from_thor
    assert_kind_of Thor, @cli
  end

  def test_cli_exit_on_failure
    assert MinitestRerunFailed::CLI.exit_on_failure?
  end

  private

  def capture_io
    original_stdout = $stdout
    original_stderr = $stderr

    $stdout = StringIO.new
    $stderr = StringIO.new

    yield

    [$stdout.string, $stderr.string]
  ensure
    $stdout = original_stdout
    $stderr = original_stderr
  end
end
