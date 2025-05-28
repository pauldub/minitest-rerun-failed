# frozen_string_literal: true

require "test_helper"

class FailureTrackerTest < Minitest::Test
  def setup
    super
    @tracker = MinitestRerun::FailureTracker.new("test_failures.json")
    create_test_file("test/sample_test.rb", "# Sample test file")
  end

  def test_initialize_with_no_existing_file
    assert_equal 0, @tracker.failure_count
    refute @tracker.has_failures?
  end

  def test_record_failure
    result = create_mock_result(
      class_name: "SampleTest",
      method_name: "test_failure",
      passed: false,
      failure_message: "Expected true, got false",
      file: "test/sample_test.rb"
    )

    @tracker.record_failure(result)

    assert @tracker.has_failures?
    assert_equal 1, @tracker.failure_count
    assert_includes @tracker.failed_test_files, "test/sample_test.rb"
    assert_includes @tracker.failed_test_methods, "SampleTest#test_failure"
  end

  def test_record_success_removes_failure
    # First record a failure
    result = create_mock_result(
      class_name: "SampleTest",
      method_name: "test_method",
      passed: false,
      file: "test/sample_test.rb"
    )
    @tracker.record_failure(result)
    assert @tracker.has_failures?

    # Then record success for the same test
    success_result = create_mock_result(
      class_name: "SampleTest",
      method_name: "test_method",
      passed: true,
      file: "test/sample_test.rb"
    )
    @tracker.record_success(success_result)

    refute @tracker.has_failures?
    assert_equal 0, @tracker.failure_count
  end

  def test_save_and_load_failures
    result = create_mock_result(
      class_name: "TestClass",
      method_name: "test_method",
      passed: false,
      file: "test/sample_test.rb"
    )

    @tracker.record_failure(result)
    @tracker.save_failures

    # Create a new tracker instance to test loading
    new_tracker = MinitestRerun::FailureTracker.new("test_failures.json")
    assert new_tracker.has_failures?
    assert_equal 1, new_tracker.failure_count
  end

  def test_clear_failures
    result = create_mock_result(passed: false, file: "test/sample_test.rb")
    @tracker.record_failure(result)
    assert @tracker.has_failures?

    @tracker.clear_failures!
    refute @tracker.has_failures?
    assert_equal 0, @tracker.failure_count
  end

  def test_failures_summary_no_failures
    summary = @tracker.failures_summary
    assert_equal "No failures recorded", summary
  end

  def test_failures_summary_with_failures
    result = create_mock_result(passed: false, file: "test/sample_test.rb")
    @tracker.record_failure(result)

    summary = @tracker.failures_summary
    assert_match(/1 failure\(s\)/, summary)
  end

  def test_failed_test_files_unique
    result1 = create_mock_result(
      method_name: "test_one",
      passed: false,
      file: "test/sample_test.rb"
    )
    result2 = create_mock_result(
      method_name: "test_two",
      passed: false,
      file: "test/sample_test.rb"
    )

    @tracker.record_failure(result1)
    @tracker.record_failure(result2)

    files = @tracker.failed_test_files
    assert_equal 1, files.size
    assert_includes files, "test/sample_test.rb"
  end

  def test_invalid_failure_ignored_when_file_missing
    # Create failure data with non-existent file
    failure_data = {
      "test123" => {
        "id" => "test123",
        "class" => "TestClass",
        "method" => "test_method",
        "file" => "test/nonexistent_test.rb",
        "line" => 10,
        "failure" => "Test failed",
        "timestamp" => Time.now.iso8601,
        "checksum" => "abc123"
      }
    }

    File.write("test_failures.json", JSON.pretty_generate(failure_data))
    
    tracker = MinitestRerun::FailureTracker.new("test_failures.json")
    refute tracker.has_failures?
  end
end