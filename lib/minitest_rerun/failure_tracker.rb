# frozen_string_literal: true

require "json"
require "digest"
require "fileutils"
require "pathname"

module MinitestRerun
  class FailureTracker
    attr_reader :failure_file_path

    def initialize(failure_file_path = nil)
      @failure_file_path = failure_file_path || MinitestRerun.configuration.failure_file_path
      @failures = load_failures
    end

    def record_failure(result)
      test_id = generate_test_id(result)
      failure_info = {
        "id" => test_id,
        "class" => result.class.name,
        "method" => result.name,
        "file" => extract_test_file(result),
        "line" => extract_test_line(result),
        "failure" => extract_failure_message(result),
        "timestamp" => Time.now.iso8601,
        "checksum" => file_checksum(extract_test_file(result))
      }

      @failures[test_id] = failure_info
    end

    def record_success(result)
      test_id = generate_test_id(result)
      @failures.delete(test_id)
    end

    def failed_test_files
      valid_failures.map { |failure| failure["file"] }.uniq.compact
    end

    def failed_test_methods
      valid_failures.map { |failure| "#{failure['class']}##{failure['method']}" }
    end

    def has_failures?
      valid_failures.any?
    end

    def clear_failures!
      @failures.clear
      save_failures
    end

    def save_failures
      return if @failures.empty? && !File.exist?(@failure_file_path)

      if @failures.empty?
        FileUtils.rm_f(@failure_file_path)
      else
        write_failures_atomically(@failures)
      end
    end

    def failure_count
      valid_failures.size
    end

    def failures_summary
      return "No failures recorded" if @failures.empty?

      valid = valid_failures
      stale = @failures.size - valid.size

      summary = "#{valid.size} failure(s)"
      summary += " (#{stale} stale)" if stale > 0
      summary
    end

    private

    def load_failures
      return {} unless File.exist?(@failure_file_path)

      JSON.parse(File.read(@failure_file_path))
    rescue JSON::ParserError, Errno::ENOENT
      {}
    end

    def valid_failures
      @failures.values.select { |failure| valid_failure?(failure) }
    end

    def valid_failure?(failure)
      file_path = failure["file"]
      return false unless file_path && File.exist?(file_path)

      # Check if file has been modified since failure was recorded
      current_checksum = file_checksum(file_path)
      failure["checksum"] == current_checksum
    end

    def generate_test_id(result)
      content = "#{result.class}##{result.name}"
      location = extract_test_location(result)
      Digest::SHA256.hexdigest("#{content}@#{location}")[0..16]
    end

    def extract_test_file(result)
      location = extract_test_location(result)
      return nil unless location

      file_path = location.split(":").first
      normalize_path(file_path)
    end

    def extract_test_line(result)
      location = extract_test_location(result)
      return nil unless location

      location.split(":")[1]&.to_i
    end

    def extract_test_location(result)
      # Try to extract location from source_location
      if result.respond_to?(:source_location) && result.source_location
        return "#{result.source_location[0]}:#{result.source_location[1]}"
      end

      # Fallback to parsing backtrace
      return nil unless result.respond_to?(:backtrace) && result.backtrace

      test_line = result.backtrace.find { |line| line.include?("_test.rb") }
      test_line&.split(":in").first
    end

    def extract_failure_message(result)
      case result
      when Minitest::Failure
        result.message
      when Minitest::UnexpectedError
        "#{result.error.class}: #{result.error.message}"
      else
        result.to_s
      end
    end

    def file_checksum(file_path)
      return nil unless file_path && File.exist?(file_path)

      Digest::SHA256.file(file_path).hexdigest[0..8]
    rescue Errno::ENOENT
      nil
    end

    def normalize_path(path)
      return nil unless path

      # Handle Windows paths and normalize
      normalized = path.tr('\\', '/')
      normalized = normalized.sub(%r{^/cygdrive/(\w)}, '\1:')
      
      # Convert to relative path if possible
      begin
        Pathname.new(normalized).relative_path_from(Pathname.pwd).to_s
      rescue ArgumentError
        normalized
      end
    end

    def write_failures_atomically(failures_data)
      temp_file = "#{@failure_file_path}.tmp"
      
      File.write(temp_file, JSON.pretty_generate(failures_data))
      File.rename(temp_file, @failure_file_path)
    rescue => e
      FileUtils.rm_f(temp_file)
      raise e
    end
  end
end