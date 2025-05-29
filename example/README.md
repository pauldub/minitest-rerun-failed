# MinitestRerunFailed Example

This directory contains an example of how to use minitest-rerun-failed.

## Running the Example

1. First, run the test and record failures:
   ```bash
   cd example
   ../bin/minitest-rerun-failed exec test_example.rb
   ```

2. List failed tests:
   ```bash
   ../bin/minitest-rerun-failed failed
   ```

3. Rerun only the failed tests:
   ```bash
   ../bin/minitest-rerun-failed rerun
   ```

4. Clear failure history:
   ```bash
   ../bin/minitest-rerun-failed clear
   ```

## Using with Ruby directly

You can also use the plugin directly with Ruby:

```bash
# Record failures
ruby -I../lib -r minitest/rerun_plugin test_example.rb -- --rerun-record

# Rerun failed tests only
ruby -I../lib -r minitest/rerun_plugin test_example.rb -- --rerun-failed

# With verbose output
ruby -I../lib -r minitest/rerun_plugin test_example.rb -- --rerun-record --rerun-verbose
```

## The Example Test

The `test_example.rb` file contains:
- A test that always passes
- A test that fails on odd seconds (to simulate flaky tests)
- Another test that always passes

This demonstrates how minitest-rerun-failed can help you focus on just the failing tests during development.