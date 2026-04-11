FactoryBot.define do
  factory :employee do
    sequence(:full_name) { |n| "Employee #{n}" }
    sequence(:email) { |n| "employee#{n}@example.com" }
    job_title { "Software Engineer" }
    department { "Engineering" }
    country_code { "US" }
    annual_salary { 120_000 }
    employment_status { "active" }
    hired_on { Date.new(2022, 1, 15) }
  end
end