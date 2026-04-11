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

    it "preserves an existing employee code when provided" do
      employee = build(:employee, employee_code: "EMP-CUSTOM1")

      employee.valid?

      expect(employee.employee_code).to eq("EMP-CUSTOM1")
    end

    it "skips employee code generation when a code is already present" do
      employee = build(:employee, employee_code: "EMP-CUSTOM1")

      expect(SecureRandom).not_to receive(:alphanumeric)

      employee.send(:assign_employee_code)

      expect(employee.employee_code).to eq("EMP-CUSTOM1")
    end

    it "retries employee code generation when a generated code collides" do
      create(:employee, employee_code: "EMP-DUPLICATE")
      employee = build(:employee, employee_code: nil)

      allow(SecureRandom).to receive(:alphanumeric).and_return("duplicate", "freshcode")

      employee.send(:assign_employee_code)

      expect(employee.employee_code).to eq("EMP-FRESHCODE")
    end

    it "serializes API attributes with derived country metadata" do
      employee = create(:employee, country_code: "US", annual_salary: 120_000)

      expect(employee.as_api_response).to include(
        "country_name" => "United States",
        "currency_code" => "USD",
        "annual_salary" => BigDecimal("120000.0")
      )
    end
  end

  describe ".filtered" do
    it "filters employees by query and country" do
      matching_employee = create(:employee, full_name: "Grace Hopper", country_code: "US")
      create(:employee, full_name: "Alan Turing", country_code: "GB")

      filtered_employees = described_class.filtered(query: "grace", country_code: "us")

      expect(filtered_employees.pluck(:id)).to eq([matching_employee.id])
    end

    it "filters by job title, department, and employment status" do
      matching_employee = create(
        :employee,
        job_title: "HR Manager",
        department: "People Operations",
        employment_status: "on_leave"
      )
      create(:employee, job_title: "HR Manager", department: "Finance", employment_status: "on_leave")
      create(:employee, job_title: "Recruiter", department: "People Operations", employment_status: "active")

      filtered_employees = described_class.filtered(
        job_title: "HR Manager",
        department: "People Operations",
        employment_status: "on_leave"
      )

      expect(filtered_employees.pluck(:id)).to eq([matching_employee.id])
    end

    it "returns all employees when blank filters are passed" do
      first_employee = create(:employee)
      second_employee = create(:employee)

      filtered_employees = described_class.filtered(query: "", job_title: nil, department: "")

      expect(filtered_employees.pluck(:id)).to match_array([first_employee.id, second_employee.id])
    end
  end
end