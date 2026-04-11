require "rails_helper"

RSpec.describe Api::V1::EmployeesController, type: :controller do
  describe "#employee_params" do
    it "permits top-level attributes when the employee wrapper is absent" do
      allow(controller).to receive(:params).and_return(
        ActionController::Parameters.new(
          full_name: "April Ludgate",
          email: "april.ludgate@example.com",
          job_title: "Coordinator",
          department: "Operations",
          country_code: "US",
          annual_salary: 70_000,
          employment_status: "active",
          hired_on: "2024-01-05"
        )
      )

      permitted_params = controller.send(:employee_params)

      expect(permitted_params.to_h).to include(
        "full_name" => "April Ludgate",
        "email" => "april.ludgate@example.com",
        "job_title" => "Coordinator",
        "department" => "Operations",
        "country_code" => "US",
        "annual_salary" => 70_000,
        "employment_status" => "active",
        "hired_on" => "2024-01-05"
      )
    end
  end
end