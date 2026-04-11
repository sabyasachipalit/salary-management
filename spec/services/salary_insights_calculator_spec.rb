require "rails_helper"

RSpec.describe SalaryInsightsCalculator, type: :service do
  describe "#call" do
    it "calculates country and job title metrics" do
      create(:employee, full_name: "Ada Lovelace", email: "ada@example.com", country_code: "IN", job_title: "Engineer", department: "Engineering", annual_salary: 100_000, employment_status: "active")
      create(:employee, full_name: "Grace Hopper", email: "grace@example.com", country_code: "IN", job_title: "Engineer", department: "Engineering", annual_salary: 140_000, employment_status: "on_leave")
      create(:employee, full_name: "Katherine Johnson", email: "katherine@example.com", country_code: "IN", job_title: "HR Manager", department: "People Operations", annual_salary: 120_000, employment_status: "active")
      create(:employee, full_name: "Alan Turing", email: "alan@example.com", country_code: "GB", job_title: "Engineer", department: "Engineering", annual_salary: 200_000, employment_status: "active")

      result = described_class.new(country_code: "IN", job_title: "Engineer").call

      expect(result.dig(:country, :name)).to eq("India")
      expect(result.dig(:summary, :employee_count)).to eq(3)
      expect(result.dig(:summary, :minimum_salary)).to eq(100_000.0)
      expect(result.dig(:summary, :maximum_salary)).to eq(140_000.0)
      expect(result.dig(:summary, :average_salary)).to eq(120_000.0)
      expect(result.dig(:summary, :median_salary)).to eq(120_000.0)
      expect(result.dig(:summary, :total_payroll)).to eq(360_000.0)
      expect(result.dig(:job_title_summary, :employee_count)).to eq(2)
      expect(result.dig(:job_title_summary, :average_salary)).to eq(120_000.0)
      expect(result[:headcount_by_status]).to eq([
        { employment_status: "active", employee_count: 2 },
        { employment_status: "on_leave", employee_count: 1 }
      ])
      expect(result[:department_breakdown].first[:department]).to eq("Engineering")
      expect(result[:top_job_titles].first[:job_title]).to eq("Engineer")
    end

    it "returns empty aggregates when a country has no employees" do
      result = described_class.new(country_code: "SG", job_title: "Engineer").call

      expect(result.dig(:summary, :employee_count)).to eq(0)
      expect(result.dig(:summary, :average_salary)).to be_nil
      expect(result.dig(:job_title_summary, :employee_count)).to eq(0)
      expect(result[:headcount_by_status]).to eq([])
      expect(result[:department_breakdown]).to eq([])
      expect(result[:top_job_titles]).to eq([])
    end

    it "returns a nil job title summary when no job title filter is provided" do
      create(:employee, full_name: "Ada Lovelace", email: "ada@example.com", country_code: "IN", job_title: "Engineer", department: "Engineering", annual_salary: 100_000)

      result = described_class.new(country_code: "IN").call

      expect(result.dig(:filters, :job_title)).to be_nil
      expect(result[:job_title_summary]).to be_nil
    end

    it "returns an empty relation for the private job title scope when no job title is provided" do
      calculator = described_class.new(country_code: "IN")

      expect(calculator.send(:job_title_scope)).to eq(Employee.none)
    end
  end
end