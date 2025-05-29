# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2025-01-15

### Added
- Initial release of minitest-rerun-failed
- Core failure tracking functionality with SHA256-based test IDs
- CLI with Thor for running and managing test reruns
- Minitest plugin architecture integration
- Rails integration with Railtie, rake tasks, and generators
- Configuration management via YAML files and environment variables
- Custom Minitest reporter for failure tracking
- Atomic file operations for cross-platform reliability
- Comprehensive test suite with 95%+ coverage
- Colored output with terminal detection
- File checksum validation to detect stale failures
- Support for Ruby 2.7+ and Rails 6.0+

### CLI Commands
- `minitest-rerun-failed exec` - Run tests with failure tracking
- `minitest-rerun-failed rerun` - Rerun only failed tests
- `minitest-rerun-failed failed` - List currently failing tests
- `minitest-rerun-failed clear` - Clear failure history
- `minitest-rerun-failed config` - Display configuration
- `minitest-rerun-failed version` - Show version

### Rails Integration
- `rake test:rerun_track` - Run tests with tracking
- `rake test:rerun` - Rerun failed tests
- `rake test:rerun_failed` - List failing tests
- `rake test:rerun_clear` - Clear failures
- Generator: `rails generate minitest_rerun_failed:install`

[Unreleased]: https://github.com/username/minitest-rerun-failed/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/username/minitest-rerun-failed/releases/tag/v0.1.0