# frozen_string_literal: true

namespace :test do
  desc "Run tests with failure tracking"
  task :rerun_track => :environment do
    system("#{Rails.root}/bin/rails test -- --rerun-record")
  end

  desc "Rerun only failed tests"
  task :rerun => :environment do
    tracker = MinitestRerun::FailureTracker.new
    
    unless tracker.has_failures?
      puts "No failed tests to rerun"
      next
    end

    puts "Rerunning #{tracker.failure_count} failed test(s)..."
    
    failed_files = tracker.failed_test_files
    if failed_files.any?
      # Run only the failed test files
      system("#{Rails.root}/bin/rails test #{failed_files.join(' ')} -- --rerun-record")
    end
  end

  desc "List currently failing tests"
  task :rerun_failed => :environment do
    runner = MinitestRerun::Runner.new
    runner.list_failed_tests
  end

  desc "Clear test failure history"
  task :rerun_clear => :environment do
    runner = MinitestRerun::Runner.new
    runner.clear_failures
  end
end