require "rails_helper"
require "rswag/specs"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s
  config.openapi_format = :json

  config.openapi_specs = {
    "v1/openapi.json" => {
      openapi: "3.0.1",
      info: {
        title: "Salary Management API",
        version: "v1",
        description: "Backend APIs for employee management, salary insights, and reference data."
      },
      servers: [
        {
          url: "http://{defaultHost}",
          variables: {
            defaultHost: {
              default: "localhost:3001"
            }
          }
        }
      ],
      components: {
        schemas: {
          country: {
            type: :object,
            required: %w[code name currency_code],
            properties: {
              code: { type: :string, example: "US" },
              name: { type: :string, example: "United States" },
              currency_code: { type: :string, example: "USD" }
            }
          },
          employee: {
            type: :object,
            required: %w[id employee_code full_name email job_title department country_code country_name currency_code annual_salary employment_status hired_on created_at updated_at],
            properties: {
              id: { type: :integer, example: 101 },
              employee_code: { type: :string, example: "EMP-AB12CD34" },
              full_name: { type: :string, example: "Leslie Knope" },
              email: { type: :string, format: :email, example: "leslie.knope@example.com" },
              job_title: { type: :string, example: "HR Manager" },
              department: { type: :string, example: "People Operations" },
              country_code: { type: :string, example: "US" },
              country_name: { type: :string, example: "United States" },
              currency_code: { type: :string, example: "USD" },
              annual_salary: { type: :string, example: "95000.0" },
              employment_status: { type: :string, example: "active", enum: Employee::EMPLOYMENT_STATUSES },
              hired_on: { type: :string, format: :date, example: "2023-06-01" },
              created_at: { type: :string, format: :date_time },
              updated_at: { type: :string, format: :date_time }
            }
          },
          employee_payload: {
            type: :object,
            required: %w[full_name email job_title department country_code annual_salary hired_on],
            properties: {
              full_name: { type: :string, example: "Leslie Knope" },
              email: { type: :string, format: :email, example: "leslie.knope@example.com" },
              job_title: { type: :string, example: "HR Manager" },
              department: { type: :string, example: "People Operations" },
              country_code: { type: :string, example: "US" },
              annual_salary: { type: :number, format: :float, example: 95000.0 },
              employment_status: { type: :string, example: "active", enum: Employee::EMPLOYMENT_STATUSES },
              hired_on: { type: :string, format: :date, example: "2023-06-01" }
            }
          },
          employee_list_response: {
            type: :object,
            required: %w[data meta],
            properties: {
              data: {
                type: :array,
                items: { "$ref" => "#/components/schemas/employee" }
              },
              meta: {
                type: :object,
                required: %w[page per_page total_count total_pages],
                properties: {
                  page: { type: :integer, example: 1 },
                  per_page: { type: :integer, example: 25 },
                  total_count: { type: :integer, example: 1 },
                  total_pages: { type: :integer, example: 1 }
                }
              }
            }
          },
          employee_response: {
            type: :object,
            required: %w[data],
            properties: {
              data: { "$ref" => "#/components/schemas/employee" }
            }
          },
          countries_response: {
            type: :object,
            required: %w[data],
            properties: {
              data: {
                type: :array,
                items: { "$ref" => "#/components/schemas/country" }
              }
            }
          },
          salary_summary: {
            type: :object,
            required: %w[employee_count minimum_salary maximum_salary average_salary median_salary total_payroll],
            properties: {
              employee_count: { type: :integer, example: 3 },
              minimum_salary: { type: :number, format: :float, nullable: true, example: 80000.0 },
              maximum_salary: { type: :number, format: :float, nullable: true, example: 120000.0 },
              average_salary: { type: :number, format: :float, nullable: true, example: 96666.67 },
              median_salary: { type: :number, format: :float, nullable: true, example: 90000.0 },
              total_payroll: { type: :number, format: :float, nullable: true, example: 290000.0 }
            }
          },
          salary_insights_response: {
            type: :object,
            required: %w[data],
            properties: {
              data: {
                type: :object,
                required: %w[country filters summary headcount_by_status department_breakdown top_job_titles],
                properties: {
                  country: { "$ref" => "#/components/schemas/country" },
                  filters: {
                    type: :object,
                    required: %w[job_title],
                    properties: {
                      job_title: { type: :string, nullable: true, example: "HR Manager" }
                    }
                  },
                  summary: { "$ref" => "#/components/schemas/salary_summary" },
                  job_title_summary: {
                    allOf: [
                      { "$ref" => "#/components/schemas/salary_summary" },
                      {
                        type: :object,
                        required: %w[job_title],
                        properties: {
                          job_title: { type: :string, example: "HR Manager" }
                        }
                      }
                    ],
                    nullable: true
                  },
                  headcount_by_status: {
                    type: :array,
                    items: {
                      type: :object,
                      required: %w[employment_status employee_count],
                      properties: {
                        employment_status: { type: :string, example: "active" },
                        employee_count: { type: :integer, example: 2 }
                      }
                    }
                  },
                  department_breakdown: {
                    type: :array,
                    items: {
                      type: :object,
                      required: %w[department employee_count average_salary total_payroll],
                      properties: {
                        department: { type: :string, example: "People Operations" },
                        employee_count: { type: :integer, example: 2 },
                        average_salary: { type: :number, format: :float, nullable: true, example: 100000.0 },
                        total_payroll: { type: :number, format: :float, nullable: true, example: 200000.0 }
                      }
                    }
                  },
                  top_job_titles: {
                    type: :array,
                    items: {
                      type: :object,
                      required: %w[job_title employee_count average_salary],
                      properties: {
                        job_title: { type: :string, example: "HR Manager" },
                        employee_count: { type: :integer, example: 2 },
                        average_salary: { type: :number, format: :float, nullable: true, example: 100000.0 }
                      }
                    }
                  }
                }
              }
            }
          },
          validation_error_response: {
            type: :object,
            required: %w[error messages],
            properties: {
              error: { type: :string, example: "validation_failed" },
              messages: {
                type: :array,
                items: { type: :string },
                example: ["Country code is not supported"]
              }
            }
          },
          not_found_response: {
            type: :object,
            required: %w[error message],
            properties: {
              error: { type: :string, example: "not_found" },
              message: { type: :string, example: "The requested resource could not be found." }
            }
          }
        }
      },
      paths: {}
    }
  }
end