# frozen_string_literal: true

require "test_helper"

class SimpleIntegrationTest < Minitest::Test
  def test_basic_failure_tracking_workflow
    # Test the complete workflow: record failure, rerun, clear
    tracker = MinitestRerunFailed::FailureTracker.new
    
    # Start with no failures
    refute tracker.has_failures?
    
    # Record a failure
    result = create_mock_result(
      class_name: "SampleTest",
      method_name: "test_failure",
      passed: false,
      failure_message: "Expected true, got false",
      file: "test/sample_test.rb"
    )
    
    tracker.record_failure(result)
    
    # Verify failure was recorded
    assert tracker.has_failures?
    assert_equal 1, tracker.failure_count
    assert_includes tracker.failed_test_files, "test/sample_test.rb"
    assert_includes tracker.failed_test_methods, "SampleTest#test_failure"
    
    # Save and reload
    tracker.save_failures
    new_tracker = MinitestRerunFailed::FailureTracker.new
    assert new_tracker.has_failures?
    assert_equal 1, new_tracker.failure_count
    
    # Record success for the same test
    success_result = create_mock_result(
      class_name: "SampleTest", 
      method_name: "test_failure",
      passed: true,
      file: "test/sample_test.rb"
    )
    
    new_tracker.record_success(success_result)
    refute new_tracker.has_failures?
    
    # Clear failures
    new_tracker.clear_failures!
    refute new_tracker.has_failures?
  end
  
  def test_cli_functionality
    # Test CLI commands work
    cli = MinitestRerunFailed::CLI.new
    
    # Test failed command with no failures
    out, _err = capture_io do
      cli.failed
    end
    assert_match(/No failed tests found/, out)
    
    # Test clear command
    out, _err = capture_io do
      cli.clear
    end
    assert_match(/Cleared all failure records/, out)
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