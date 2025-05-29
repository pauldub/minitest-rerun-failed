# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "minitest_rerun_failed"
require "tmpdir"
require "fileutils"

module Minitest
  class Test
    def setup
      # Create a temporary directory for each test
      @temp_dir = Dir.mktmpdir("minitest_rerun_failed_test")
      @original_dir = Dir.pwd
      Dir.chdir(@temp_dir)

      # Reset configuration for each test
      MinitestRerunFailed.reset_configuration!
    end

    def teardown
      Dir.chdir(@original_dir)
      FileUtils.rm_rf(@temp_dir) if @temp_dir
    end

    private

    def create_test_file(name, content)
      FileUtils.mkdir_p(File.dirname(name))
      File.write(name, content)
    end

    def create_sample_failure_data
      {
        "SampleTest#test_sample_failure" => {
          "id" => "SampleTest#test_sample_failure",
          "class" => "SampleTest",
          "method" => "test_sample_failure",
          "file" => "test/sample_test.rb",
          "line" => 10,
          "failure" => "Expected true, got false",
          "timestamp" => Time.now.iso8601
        }
      }
    end

    def create_mock_result(class_name: "TestClass", method_name: "test_method",
                           passed: true, failure_message: nil, file: "test/test_file.rb", line: 10)
      # Create a mock test class
      test_class = Class.new(Minitest::Test) do
        define_method(method_name) { true }
      end
      test_class.define_singleton_method(:name) { class_name }

      # Create the result
      result = Minitest::Result.from(test_class.new(method_name))

      # Mock source location
      def result.source_location
        [@source_location_file, @source_location_line]
      end
      result.instance_variable_set(:@source_location_file, file)
      result.instance_variable_set(:@source_location_line, line)

      unless passed
        failure = Minitest::Assertion.new(failure_message || "Test failed")
        result.instance_variable_set(:@failures, [failure])
      end

      result
    end
  end
end
