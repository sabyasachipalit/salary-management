require "swagger_helper"

RSpec.describe "Employees API", swagger_doc: "v1/openapi.json", type: :request do
  path "/api/v1/employees" do
    get "List employees" do
      tags "Employees"
      produces "application/json"
      parameter name: :query, in: :query, schema: { type: :string }, description: "Search by full name, email, or employee code"
      parameter name: :country_code, in: :query, schema: { type: :string }, description: "Two-letter country code filter"
      parameter name: :job_title, in: :query, schema: { type: :string }
      parameter name: :department, in: :query, schema: { type: :string }
      parameter name: :employment_status, in: :query, schema: { type: :string, enum: Employee::EMPLOYMENT_STATUSES }
      parameter name: :page, in: :query, schema: { type: :integer, minimum: 1 }
      parameter name: :per_page, in: :query, schema: { type: :integer, minimum: 1, maximum: 100 }

      response "200", "employees listed" do
        schema "$ref" => "#/components/schemas/employee_list_response"

        before do
          create(:employee, full_name: "Leslie Knope", email: "leslie.knope@example.com", country_code: "US")
        end

        let(:country_code) { "US" }
        let(:query) { "leslie" }
        let(:job_title) { nil }
        let(:department) { nil }
        let(:employment_status) { nil }
        let(:page) { 1 }
        let(:per_page) { 25 }

        run_test!
      end
    end

    post "Create employee" do
      tags "Employees"
      consumes "application/json"
      produces "application/json"
      parameter name: :employee, in: :body, schema: {
        type: :object,
        required: %w[employee],
        properties: {
          employee: { "$ref" => "#/components/schemas/employee_payload" }
        }
      }

      response "201", "employee created" do
        schema "$ref" => "#/components/schemas/employee_response"

        let(:employee) do
          {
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
          }
        end

        run_test!
      end

      response "422", "validation error" do
        schema "$ref" => "#/components/schemas/validation_error_response"

        let(:employee) do
          {
            employee: {
              full_name: "",
              email: "invalid-email",
              job_title: "HR Associate",
              department: "People Operations",
              country_code: "US",
              annual_salary: 0,
              hired_on: "2024-01-01"
            }
          }
        end

        run_test!
      end
    end
  end

  path "/api/v1/employees/{id}" do
    parameter name: :id, in: :path, schema: { type: :integer }, description: "Employee id"

    get "Show employee" do
      tags "Employees"
      produces "application/json"

      response "200", "employee found" do
        schema "$ref" => "#/components/schemas/employee_response"

        let(:id) { create(:employee, full_name: "Leslie Knope", email: "leslie.knope@example.com").id }

        run_test!
      end

      response "404", "employee missing" do
        schema "$ref" => "#/components/schemas/not_found_response"
        let(:id) { -1 }

        run_test!
      end
    end

    patch "Update employee" do
      tags "Employees"
      consumes "application/json"
      produces "application/json"
      parameter name: :employee, in: :body, schema: {
        type: :object,
        required: %w[employee],
        properties: {
          employee: {
            type: :object,
            properties: {
              department: { type: :string, example: "Human Resources" },
              annual_salary: { type: :number, format: :float, example: 98_500.0 },
              employment_status: { type: :string, enum: Employee::EMPLOYMENT_STATUSES }
            }
          }
        }
      }

      response "200", "employee updated" do
        schema "$ref" => "#/components/schemas/employee_response"

        let(:existing_employee) { create(:employee, full_name: "Leslie Knope", email: "leslie.knope@example.com") }
        let(:id) { existing_employee.id }
        let(:employee) do
          {
            employee: {
              department: "Human Resources",
              annual_salary: 98_500
            }
          }
        end

        run_test!
      end

      response "422", "validation error" do
        schema "$ref" => "#/components/schemas/validation_error_response"

        let(:existing_employee) { create(:employee, full_name: "Leslie Knope", email: "leslie.knope@example.com") }
        let(:id) { existing_employee.id }
        let(:employee) do
          {
            employee: {
              annual_salary: 0
            }
          }
        end

        run_test!
      end
    end

    delete "Delete employee" do
      tags "Employees"

      response "204", "employee deleted" do
        let(:id) { create(:employee, full_name: "Leslie Knope", email: "leslie.knope@example.com").id }

        run_test!
      end
    end
  end

  path "/api/v1/reference_data/countries" do
    get "List supported countries" do
      tags "Reference Data"
      produces "application/json"

      response "200", "countries listed" do
        schema "$ref" => "#/components/schemas/countries_response"

        run_test!
      end
    end
  end
end