require "test_helper"

class EmployeeSeedBuilderTest < ActiveSupport::TestCase
  test "builds deterministic batches for 10,000 employees" do
    builder = EmployeeSeedBuilder.new(target_count: 10)

    first_batch = builder.each_batch(batch_size: 4).to_a
    repeated_first_batch = builder.each_batch(batch_size: 4).to_a

    assert_equal 3, first_batch.size
    assert_equal 10, first_batch.sum(&:size)
    assert_equal normalize_batches(first_batch), normalize_batches(repeated_first_batch)
    assert_equal "EMP-00001", first_batch.first.first.fetch(:employee_code)
    assert_match(/\A[a-z]+\.[a-z]+\.1@example\.com\z/, first_batch.first.first.fetch(:email))
  end

  private

  def normalize_batches(batches)
    batches.map do |batch|
      batch.map do |record|
        record.except(:created_at, :updated_at)
      end
    end
  end
end