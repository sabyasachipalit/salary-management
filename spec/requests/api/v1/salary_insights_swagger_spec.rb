require "swagger_helper"

RSpec.describe "Salary Insights API", swagger_doc: "v1/openapi.json", type: :request do
  path "/api/v1/salary_insights" do
    get "Get salary insights" do
      tags "Salary Insights"
      produces "application/json"
      parameter name: :country_code, in: :query, required: true, schema: { type: :string }, description: "Two-letter country code"
      parameter name: :job_title, in: :query, schema: { type: :string }, description: "Optional job title filter"

      response "200", "salary insights returned" do
        schema "$ref" => "#/components/schemas/salary_insights_response"

        before do
          create(:employee, full_name: "Alex Morgan", email: "alex@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 80_000, department: "People Operations")
          create(:employee, full_name: "Jamie Fox", email: "jamie@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 120_000, department: "People Operations", employment_status: "on_leave")
          create(:employee, full_name: "Taylor Reed", email: "taylor@example.com", country_code: "US", job_title: "Recruiter", annual_salary: 90_000, department: "Talent")
        end

        let(:country_code) { "US" }
        let(:job_title) { "HR Manager" }

        run_test!
      end

      response "422", "unsupported country code" do
        schema "$ref" => "#/components/schemas/validation_error_response"

        let(:country_code) { "ZZ" }
        let(:job_title) { nil }

        run_test!
      end
    end
  end
end