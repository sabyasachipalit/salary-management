require "test_helper"

class Api::V1::EmployeesFlowTest < ActionDispatch::IntegrationTest
  JSON_HEADERS = { "ACCEPT" => "application/json" }.freeze

  test "creates, lists, updates, shows, and deletes an employee" do
    post "/api/v1/employees", params: {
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
    }, as: :json

    assert_response :created
    created_employee = response.parsed_body.fetch("data")
    employee_id = created_employee.fetch("id")
    assert_equal "United States", created_employee.fetch("country_name")

    get "/api/v1/employees?country_code=US&query=leslie", headers: JSON_HEADERS

    assert_response :success
    employees_payload = response.parsed_body
    assert_equal 1, employees_payload.dig("meta", "total_count")
    assert_equal employee_id, employees_payload.fetch("data").first.fetch("id")

    patch "/api/v1/employees/#{employee_id}", params: {
      employee: {
        department: "Human Resources",
        annual_salary: 98_500
      }
    }, as: :json

    assert_response :success
    assert_equal "Human Resources", response.parsed_body.dig("data", "department")

    get "/api/v1/employees/#{employee_id}", headers: JSON_HEADERS

    assert_response :success
    assert_equal "leslie.knope@example.com", response.parsed_body.dig("data", "email")

    delete "/api/v1/employees/#{employee_id}", headers: JSON_HEADERS

    assert_response :no_content

    get "/api/v1/employees/#{employee_id}", headers: JSON_HEADERS

    assert_response :not_found
  end

  test "returns validation errors for invalid input" do
    post "/api/v1/employees", params: {
      employee: {
        full_name: "",
        email: "invalid-email",
        job_title: "HR Associate",
        department: "People Operations",
        country_code: "US",
        annual_salary: 0,
        hired_on: "2024-01-01"
      }
    }, as: :json

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.fetch("messages"), "Full name can't be blank"
    assert_includes response.parsed_body.fetch("messages"), "Email is invalid"
    assert_includes response.parsed_body.fetch("messages"), "Annual salary must be greater than 0"
  end

  test "returns supported countries for UI filters" do
    get "/api/v1/reference_data/countries", headers: JSON_HEADERS

    assert_response :success
    assert_includes response.parsed_body.fetch("data"), {
      "code" => "IN",
      "name" => "India",
      "currency_code" => "INR"
    }
  end
end