# Example test file to demonstrate minitest-rerun-failed functionality
require "minitest/autorun"

class ExampleTest < Minitest::Test
  def test_always_passes
    assert_equal 2, 1 + 1
  end

  def test_sometimes_fails
    # This test will fail on odd seconds, pass on even seconds
    assert Time.now.sec.even?, "Test failed because current second (#{Time.now.sec}) is odd"
  end

  def test_another_passing
    assert [1, 2, 3].include?(2)
  end
end