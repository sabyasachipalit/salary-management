require "rails_helper"

RSpec.describe CountryCatalog do
  describe ".all" do
    it "returns all configured countries with codes" do
      expect(described_class.all).to include(
        code: "US",
        name: "United States",
        currency_code: "USD"
      )
    end
  end

  describe ".codes" do
    it "returns the supported country codes" do
      expect(described_class.codes).to include("US", "IN", "GB")
    end
  end

  describe ".name_for and .currency_for" do
    it "returns details for supported codes" do
      expect(described_class.name_for("us")).to eq("United States")
      expect(described_class.currency_for("us")).to eq("USD")
    end

    it "returns nil for blank or unsupported codes" do
      expect(described_class.details_for(nil)).to be_nil
      expect(described_class.details_for("")).to be_nil
      expect(described_class.name_for("ZZ")).to be_nil
      expect(described_class.currency_for("ZZ")).to be_nil
    end
  end
end