# MinitestRerun

[![Gem Version](https://badge.fury.io/rb/minitest-rerun.svg)](https://badge.fury.io/rb/minitest-rerun)
[![Build Status](https://github.com/username/minitest-rerun/workflows/CI/badge.svg)](https://github.com/username/minitest-rerun/actions)

Track and rerun failed Minitest tests with ease. Never manually hunt for failing tests again!

## Features

- 🎯 **Smart Failure Tracking**: Automatically tracks failing tests with stable identifiers
- 🔄 **Selective Reruns**: Run only the tests that failed in the previous run
- 🚀 **Zero Configuration**: Works out of the box with sensible defaults
- 🛤️ **Rails Integration**: First-class Rails support with rake tasks and generators
- 🎨 **Beautiful CLI**: Intuitive command-line interface with colored output
- 🔧 **Flexible Configuration**: Customize behavior via config files or environment variables
- 📊 **Detailed Reporting**: See exactly which tests failed and why

## Installation

### Standalone Ruby Projects

Add this line to your application's Gemfile:

```ruby
gem 'minitest-rerun', group: :test
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install minitest-rerun
```

### Rails Projects

Add to your Gemfile:

```ruby
gem 'minitest-rerun', group: :test
```

Run the generator to set up configuration files:

```bash
$ rails generate minitest_rerun:install
```

This creates:
- `config/initializers/minitest_rerun.rb` - Configuration
- `.minitest-rerun.yml` - YAML configuration file

## Usage

### CLI Commands

#### Run tests with failure tracking
```bash
$ minitest-rerun exec
$ minitest-rerun exec "test/models/**/*_test.rb"  # Custom pattern
```

#### Rerun only failed tests
```bash
$ minitest-rerun rerun
```

#### List currently failing tests
```bash
$ minitest-rerun failed
```

#### Clear failure history
```bash
$ minitest-rerun clear
```

#### Show configuration
```bash
$ minitest-rerun config
```

### Rails Integration

If you're using Rails, you get additional rake tasks:

```bash
$ rake test:rerun_track   # Run tests with failure tracking
$ rake test:rerun         # Rerun failed tests
$ rake test:rerun_failed  # List failing tests
$ rake test:rerun_clear   # Clear failure history
```

### Minitest Plugin

MinitestRerun can also be used as a Minitest plugin:

```bash
$ ruby -r minitest/rerun_plugin test/my_test.rb -- --rerun-record
$ ruby -r minitest/rerun_plugin test/my_test.rb -- --rerun-failed
```

### Workflow Example

Here's a typical development workflow:

```bash
# 1. Run your test suite
$ minitest-rerun exec

# Tests run, some fail...
# ✗ 3 tests failed

# 2. Fix the failing tests
$ vim test/models/user_test.rb

# 3. Run only the tests that failed
$ minitest-rerun rerun

# All tests pass!
# ✓ 3 tests passed

# 4. Run the full suite to make sure nothing broke
$ minitest-rerun exec
```

## Configuration

### Configuration File

Create a `.minitest-rerun.yml` file in your project root:

```yaml
# Failure tracking
track_failures: true
failure_file: .minitest-failures.json
clear_on_success: false

# Test execution
pattern: "test/**/*_test.rb"
verbose: false
color: auto

# Rerun behavior
max_reruns: 3
rerun_sleep: 0.1

# Rails specific
rails_rake_task: "test"
```

### Environment Variables

All configuration options can be overridden with environment variables:

```bash
export MINITEST_RERUN_VERBOSE=true
export MINITEST_RERUN_COLOR=always
export MINITEST_RERUN_FAILURE_FILE=custom_failures.json
```

### Programmatic Configuration

```ruby
MinitestRerun.configure do |config|
  config.track_failures = true
  config.verbose = Rails.env.development?
  config.clear_on_success = true
end
```

## Configuration Options

| Option | Default | Description |
|--------|---------|-------------|
| `track_failures` | `true` | Automatically track test failures |
| `failure_file` | `.minitest-failures.json` | File to store failure data |
| `clear_on_success` | `false` | Clear failures when all tests pass |
| `pattern` | `test/**/*_test.rb` | Test file pattern |
| `verbose` | `false` | Enable verbose output |
| `color` | `auto` | Color output (auto/always/never) |
| `max_reruns` | `3` | Maximum reruns for flaky tests |
| `rerun_sleep` | `0.1` | Sleep between reruns |

## How It Works

MinitestRerun uses several strategies to reliably track test failures:

1. **Stable Test IDs**: Generates SHA256-based identifiers for tests that survive file moves and renames
2. **File Checksums**: Tracks file modifications to invalidate stale failure data
3. **Minitest Integration**: Uses Minitest's plugin system for seamless integration
4. **Atomic Operations**: Ensures failure data integrity with atomic file writes

### Failure Data Format

Failures are stored in JSON format with rich metadata:

```json
{
  "a1b2c3d4e5f6g7h8": {
    "id": "a1b2c3d4e5f6g7h8",
    "class": "UserTest",
    "method": "test_validates_email",
    "file": "test/models/user_test.rb",
    "line": 25,
    "failure": "Expected true, got false",
    "timestamp": "2025-01-15T10:30:00Z",
    "checksum": "abc123def"
  }
}
```

## CI Integration

### GitHub Actions

```yaml
name: CI
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true
      - name: Run tests
        run: bundle exec minitest-rerun run
      - name: Rerun failed tests
        if: failure()
        run: bundle exec minitest-rerun rerun
```

### Other CI Systems

MinitestRerun works with any CI system. The key is to:

1. Run tests with tracking: `minitest-rerun run`
2. On failure, optionally rerun failed tests: `minitest-rerun rerun`
3. Archive failure data for debugging

## Troubleshooting

### Tests Not Being Tracked

Ensure you're using one of these methods:
- CLI: `minitest-rerun run`
- Plugin: `ruby -r minitest/rerun_plugin ...`
- Rails: `rake test:rerun_track`

### Stale Failure Data

MinitestRerun automatically detects file changes and ignores stale failures. If you're seeing issues, try:

```bash
$ minitest-rerun clear
```

### Permission Issues

Ensure MinitestRerun can write to your project directory:

```bash
$ touch .minitest-failures.json
$ chmod 644 .minitest-failures.json
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/username/minitest-rerun.

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).