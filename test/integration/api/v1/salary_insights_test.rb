require "test_helper"

class Api::V1::SalaryInsightsTest < ActionDispatch::IntegrationTest
  JSON_HEADERS = { "ACCEPT" => "application/json" }.freeze

  test "returns salary insights for a supported country" do
    create_employee(full_name: "Alex Morgan", email: "alex@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 80_000, department: "People Operations")
    create_employee(full_name: "Jamie Fox", email: "jamie@example.com", country_code: "US", job_title: "HR Manager", annual_salary: 120_000, department: "People Operations", employment_status: "on_leave")
    create_employee(full_name: "Taylor Reed", email: "taylor@example.com", country_code: "US", job_title: "Recruiter", annual_salary: 90_000, department: "Talent")

    get "/api/v1/salary_insights?country_code=US&job_title=HR%20Manager", headers: JSON_HEADERS

    assert_response :success
    assert_equal 3, response.parsed_body.dig("data", "summary", "employee_count")
    assert_equal 100000.0, response.parsed_body.dig("data", "job_title_summary", "average_salary")
    assert_equal "USD", response.parsed_body.dig("data", "country", "currency_code")
    assert_equal 3, response.parsed_body.dig("data", "headcount_by_status").sum { |entry| entry.fetch("employee_count") }
  end

  test "rejects unsupported country codes" do
    get "/api/v1/salary_insights?country_code=ZZ", headers: JSON_HEADERS

    assert_response :unprocessable_entity
    assert_equal ["Country code is not supported"], response.parsed_body.fetch("messages")
  end

  private

  def create_employee(overrides = {})
    Employee.create!({
      full_name: "Jamie Doe",
      email: "#{SecureRandom.hex(4)}@example.com",
      job_title: "Software Engineer",
      department: "Engineering",
      country_code: "US",
      annual_salary: 120_000,
      employment_status: "active",
      hired_on: Date.new(2022, 1, 15)
    }.merge(overrides))
  end
end