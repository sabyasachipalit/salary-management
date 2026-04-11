require "rails_helper"

RSpec.describe Employee, type: :model do
  describe "validations and normalization" do
    it "normalizes and validates a supported employee record" do
      employee = build(
        :employee,
        full_name: "  Ada   Lovelace ",
        email: " ADA@example.com ",
        country_code: "in",
        employment_status: nil
      )

      expect(employee).to be_valid
      expect(employee.full_name).to eq("Ada Lovelace")
      expect(employee.email).to eq("ada@example.com")
      expect(employee.country_code).to eq("IN")
      expect(employee.employment_status).to eq("active")
      expect(employee.employee_code).to match(/\AEMP-/)
    end

    it "rejects unsupported countries" do
      employee = build(:employee, country_code: "ZZ")

      expect(employee).not_to be_valid
      expect(employee.errors[:country_code]).to include("is not included in the list")
    end
  end

  describe ".filtered" do
    it "filters employees by query and country" do
      matching_employee = create(:employee, full_name: "Grace Hopper", country_code: "US")
      create(:employee, full_name: "Alan Turing", country_code: "GB")

      filtered_employees = described_class.filtered(query: "grace", country_code: "us")

      expect(filtered_employees.pluck(:id)).to eq([matching_employee.id])
    end
  end
end