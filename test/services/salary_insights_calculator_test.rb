require "test_helper"

class SalaryInsightsCalculatorTest < ActiveSupport::TestCase
  test "calculates country and job title metrics" do
    create_employee(full_name: "Ada Lovelace", email: "ada@example.com", country_code: "IN", job_title: "Engineer", department: "Engineering", annual_salary: 100_000, employment_status: "active")
    create_employee(full_name: "Grace Hopper", email: "grace@example.com", country_code: "IN", job_title: "Engineer", department: "Engineering", annual_salary: 140_000, employment_status: "on_leave")
    create_employee(full_name: "Katherine Johnson", email: "katherine@example.com", country_code: "IN", job_title: "HR Manager", department: "People Operations", annual_salary: 120_000, employment_status: "active")
    create_employee(full_name: "Alan Turing", email: "alan@example.com", country_code: "GB", job_title: "Engineer", department: "Engineering", annual_salary: 200_000, employment_status: "active")

    result = SalaryInsightsCalculator.new(country_code: "IN", job_title: "Engineer").call

    assert_equal "India", result.dig(:country, :name)
    assert_equal 3, result.dig(:summary, :employee_count)
    assert_equal 100_000.0, result.dig(:summary, :minimum_salary)
    assert_equal 140_000.0, result.dig(:summary, :maximum_salary)
    assert_equal 120_000.0, result.dig(:summary, :average_salary)
    assert_equal 120_000.0, result.dig(:summary, :median_salary)
    assert_equal 360_000.0, result.dig(:summary, :total_payroll)
    assert_equal 2, result.dig(:job_title_summary, :employee_count)
    assert_equal 120_000.0, result.dig(:job_title_summary, :average_salary)
    assert_equal [
      { employment_status: "active", employee_count: 2 },
      { employment_status: "on_leave", employee_count: 1 }
    ], result[:headcount_by_status]
    assert_equal "Engineering", result[:department_breakdown].first[:department]
    assert_equal "Engineer", result[:top_job_titles].first[:job_title]
  end

  test "returns empty aggregates when a country has no employees" do
    result = SalaryInsightsCalculator.new(country_code: "SG", job_title: "Engineer").call

    assert_equal 0, result.dig(:summary, :employee_count)
    assert_nil result.dig(:summary, :average_salary)
    assert_equal 0, result.dig(:job_title_summary, :employee_count)
    assert_equal [], result[:headcount_by_status]
    assert_equal [], result[:department_breakdown]
    assert_equal [], result[:top_job_titles]
  end

  private

  def create_employee(overrides = {})
    Employee.create!({
      full_name: "Jane Doe",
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