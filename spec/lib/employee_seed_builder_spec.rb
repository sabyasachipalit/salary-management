require "rails_helper"

RSpec.describe EmployeeSeedBuilder, type: :model do
  describe "#each_batch" do
    it "builds deterministic batches for the seed dataset" do
      builder = described_class.new(target_count: 10)

      first_batch = builder.each_batch(batch_size: 4).to_a
      repeated_first_batch = builder.each_batch(batch_size: 4).to_a

      expect(first_batch.size).to eq(3)
      expect(first_batch.sum(&:size)).to eq(10)
      expect(normalize_batches(first_batch)).to eq(normalize_batches(repeated_first_batch))
      expect(first_batch.first.first.fetch(:employee_code)).to eq("EMP-00001")
      expect(first_batch.first.first.fetch(:email)).to match(/\A[a-z]+\.[a-z]+\.1@example\.com\z/)
    end
  end

  def normalize_batches(batches)
    batches.map do |batch|
      batch.map do |record|
        record.except(:created_at, :updated_at)
      end
    end
  end
end