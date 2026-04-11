require "test_helper"

class EmployeeTest < ActiveSupport::TestCase
  test "normalizes and validates a supported employee record" do
    employee = build_employee(
      full_name: "  Ada   Lovelace ",
      email: " ADA@example.com ",
      country_code: "in"
    )

    assert employee.valid?
    assert_equal "Ada Lovelace", employee.full_name
    assert_equal "ada@example.com", employee.email
    assert_equal "IN", employee.country_code
    assert_equal "active", employee.employment_status
    assert_match(/\AEMP-/, employee.employee_code)
  end

  test "rejects unsupported countries" do
    employee = build_employee(country_code: "ZZ")

    assert_not employee.valid?
    assert_includes employee.errors[:country_code], "is not included in the list"
  end

  test "filters employees by query and country" do
    matching_employee = create_employee(full_name: "Grace Hopper", country_code: "US")
    create_employee(full_name: "Alan Turing", country_code: "GB")

    filtered_employees = Employee.filtered(query: "grace", country_code: "us")

    assert_equal [matching_employee.id], filtered_employees.pluck(:id)
  end

  private

  def build_employee(overrides = {})
    Employee.new({
      full_name: "Jane Doe",
      email: "jane.doe@example.com",
      job_title: "Software Engineer",
      department: "Engineering",
      country_code: "US",
      annual_salary: 120_000,
      employment_status: "active",
      hired_on: Date.new(2022, 1, 15)
    }.merge(overrides))
  end

  def create_employee(overrides = {})
    employee = build_employee({
      email: "#{SecureRandom.hex(4)}@example.com"
    }.merge(overrides))

    employee.save!
    employee
  end
end