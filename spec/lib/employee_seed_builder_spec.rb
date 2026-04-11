require "rails_helper"

RSpec.describe EmployeeSeedBuilder, type: :model do
  describe "#each_batch" do
    it "returns an enumerator when no block is given" do
      builder = described_class.new(target_count: 5)

      expect(builder.each_batch(batch_size: 2)).to be_an(Enumerator)
    end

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

    it "ignores blank names in the source files" do
      Dir.mktmpdir do |dir|
        first_names_path = File.join(dir, "first_names.txt")
        last_names_path = File.join(dir, "last_names.txt")

        File.write(first_names_path, "Ada\n\n  Grace  \n")
        File.write(last_names_path, "Lovelace\n\n Hopper \n")

        builder = described_class.new(
          first_names_path: first_names_path,
          last_names_path: last_names_path,
          target_count: 2,
          seed: 123
        )

        records = builder.each_batch(batch_size: 2).to_a.flatten

        expect(records.map { |record| record.fetch(:full_name) }).to all(match(/\A(Ada|Grace) (Lovelace|Hopper)\z/))
      end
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