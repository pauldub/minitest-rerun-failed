# frozen_string_literal: true

# MinitestRerunFailed configuration
MinitestRerunFailed.configure do |config|
  # Track test failures automatically
  config.track_failures = true

  # File to store failure information
  config.failure_file = ".minitest-failures.json"

  # Clear failures when all tests pass
  config.clear_on_success = false

  # Enable verbose output
  config.verbose = false

  # Color output (auto, always, never)
  config.color = "auto"

  # Maximum number of reruns for a test
  config.max_reruns = 3

  # Sleep duration between reruns
  config.rerun_sleep = 0.1
end
