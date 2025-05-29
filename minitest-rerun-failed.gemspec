# frozen_string_literal: true

require_relative "lib/minitest_rerun_failed/version"

Gem::Specification.new do |spec|
  spec.name          = "minitest-rerun-failed"
  spec.version       = MinitestRerunFailed::VERSION
  spec.authors       = ["Your Name"]
  spec.email         = ["your.email@example.com"]

  spec.summary       = "Rerun failed Minitest tests with ease"
  spec.description   = "Track and rerun failed Minitest tests with CLI and Rails integration"
  spec.homepage      = "https://github.com/username/minitest-rerun-failed"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata = {
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "documentation_uri" => "https://rubydoc.info/gems/minitest-rerun-failed",
    "source_code_uri" => spec.homepage,
    "rubygems_mfa_required" => "true"
  }

  spec.files         = Dir["lib/**/*", "bin/*", "*.md", "LICENSE.txt"]
  spec.bindir        = "bin"
  spec.executables   = ["minitest-rerun-failed"]
  spec.require_paths = ["lib"]

  spec.add_dependency "minitest", ">= 5.0", "< 6.0"
  spec.add_dependency "thor", "~> 1.0"

  # Optional Rails integration
  spec.add_development_dependency "bundler"
  spec.add_development_dependency "railties", ">= 6.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rubocop", "~> 1.50"
  spec.add_development_dependency "simplecov", "~> 0.22"
  spec.add_development_dependency "yard", "~> 0.9"
end
