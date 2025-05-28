# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "minitest_rerun"
require "tmpdir"
require "fileutils"

class Minitest::Test
  def setup
    # Create a temporary directory for each test
    @temp_dir = Dir.mktmpdir("minitest_rerun_test")
    @original_dir = Dir.pwd
    Dir.chdir(@temp_dir)
    
    # Reset configuration for each test
    MinitestRerun.reset_configuration!
  end

  def teardown
    Dir.chdir(@original_dir)
    FileUtils.rm_rf(@temp_dir) if @temp_dir
  end

  private

  def create_test_file(name, content)
    File.write(name, content)
  end

  def create_sample_failure_data
    {
      "abc123" => {
        "id" => "abc123",
        "class" => "SampleTest",
        "method" => "test_sample_failure",
        "file" => "test/sample_test.rb",
        "line" => 10,
        "failure" => "Expected true, got false",
        "timestamp" => Time.now.iso8601,
        "checksum" => "abcd1234"
      }
    }
  end

  def create_mock_result(class_name: "TestClass", method_name: "test_method", 
                         passed: true, failure_message: nil, file: "test/test_file.rb", line: 10)
    result = Minitest::Result.new
    result.instance_variable_set(:@name, method_name)
    result.instance_variable_set(:@klass, class_name)
    result.instance_variable_set(:@source_location, [file, line])
    
    unless passed
      failure = Minitest::Assertion.new(failure_message || "Test failed")
      result.instance_variable_set(:@failures, [failure])
    end
    
    result
  end
end