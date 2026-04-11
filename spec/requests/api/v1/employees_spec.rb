require "rails_helper"

RSpec.describe "Api::V1::Employees", type: :request do
  describe "employee management" do
    it "creates, lists, updates, shows, and deletes an employee" do
      post "/api/v1/employees",
        params: {
          employee: {
            full_name: "Leslie Knope",
            email: "leslie.knope@example.com",
            job_title: "HR Manager",
            department: "People Operations",
            country_code: "US",
            annual_salary: 95_000,
            employment_status: "active",
            hired_on: "2023-06-01"
          }
        }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:created)
      created_employee = json_response.fetch("data")
      employee_id = created_employee.fetch("id")
      expect(created_employee.fetch("country_name")).to eq("United States")

      get "/api/v1/employees",
        params: { country_code: "US", query: "leslie" },
        headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response.dig("meta", "total_count")).to eq(1)
      expect(json_response.fetch("data").first.fetch("id")).to eq(employee_id)

      patch "/api/v1/employees/#{employee_id}",
        params: {
          employee: {
            department: "Human Resources",
            annual_salary: 98_500
          }
        }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response.dig("data", "department")).to eq("Human Resources")

      get "/api/v1/employees/#{employee_id}", headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response.dig("data", "email")).to eq("leslie.knope@example.com")

      delete "/api/v1/employees/#{employee_id}", headers: json_headers

      expect(response).to have_http_status(:no_content)

      get "/api/v1/employees/#{employee_id}", headers: json_headers

      expect(response).to have_http_status(:not_found)
    end

    it "returns validation errors for invalid input" do
      post "/api/v1/employees",
        params: {
          employee: {
            full_name: "",
            email: "invalid-email",
            job_title: "HR Associate",
            department: "People Operations",
            country_code: "US",
            annual_salary: 0,
            hired_on: "2024-01-01"
          }
        }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(json_response.fetch("messages")).to include("Full name can't be blank")
      expect(json_response.fetch("messages")).to include("Email is invalid")
      expect(json_response.fetch("messages")).to include("Annual salary must be greater than 0")
    end

    it "returns supported countries for UI filters" do
      get "/api/v1/reference_data/countries", headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response.fetch("data")).to include(
        {
          "code" => "IN",
          "name" => "India",
          "currency_code" => "INR"
        }
      )
    end
  end
end