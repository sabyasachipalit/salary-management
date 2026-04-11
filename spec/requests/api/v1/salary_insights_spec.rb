require "rails_helper"

RSpec.describe "Api::V1::SalaryInsights", type: :request do
  describe "GET /api/v1/salary_insights" do
    it "returns salary insights for a supported country" do
      create(:employee, full_name: "Alex Morgan", email: "alex@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 80_000, department: "People Operations")
      create(:employee, full_name: "Jamie Fox", email: "jamie@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 120_000, department: "People Operations", employment_status: "on_leave")
      create(:employee, full_name: "Taylor Reed", email: "taylor@example.com", country_code: "US", job_title: "Recruiter", annual_salary: 90_000, department: "Talent")

      get "/api/v1/salary_insights", params: { country_code: "US", job_title: "HR Manager" }, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response.dig("data", "summary", "employee_count")).to eq(3)
      expect(json_response.dig("data", "job_title_summary", "average_salary")).to eq(100000.0)
      expect(json_response.dig("data", "country", "currency_code")).to eq("USD")
      expect(json_response.dig("data", "headcount_by_status").sum { |entry| entry.fetch("employee_count") }).to eq(3)
    end

    it "rejects unsupported country codes" do
      get "/api/v1/salary_insights", params: { country_code: "ZZ" }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(json_response.fetch("messages")).to eq(["Country code is not supported"])
    end
  end
end