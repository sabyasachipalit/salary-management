class Employee < ApplicationRecord
  EMPLOYMENT_STATUSES = %w[active on_leave terminated].freeze

  before_validation :normalize_attributes
  before_validation :assign_employee_code, on: :create

  validates :employee_code, presence: true, uniqueness: true
  validates :full_name, :job_title, :department, :country_code, :email, :hired_on, presence: true
  validates :annual_salary, numericality: { greater_than: 0 }
  validates :employment_status, inclusion: { in: EMPLOYMENT_STATUSES }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { case_sensitive: false }
  validates :country_code, inclusion: { in: CountryCatalog.codes }

  scope :ordered, -> { order(created_at: :desc, id: :desc) }

  def self.filtered(filters = {})
    employees = all

    if filters[:query].present?
      search_term = "%#{sanitize_sql_like(filters[:query].strip)}%"
      employees = employees.where(
        "full_name ILIKE :search OR email ILIKE :search OR employee_code ILIKE :search",
        search: search_term
      )
    end

    employees = employees.where(country_code: filters[:country_code].upcase) if filters[:country_code].present?
    employees = employees.where(job_title: filters[:job_title].strip) if filters[:job_title].present?
    employees = employees.where(department: filters[:department].strip) if filters[:department].present?
    employees = employees.where(employment_status: filters[:employment_status]) if filters[:employment_status].present?

    employees
  end

  def as_api_response
    attributes.slice(
      "id",
      "employee_code",
      "full_name",
      "email",
      "job_title",
      "department",
      "country_code",
      "annual_salary",
      "employment_status",
      "hired_on",
      "created_at",
      "updated_at"
    ).merge(
      "country_name" => CountryCatalog.name_for(country_code),
      "currency_code" => CountryCatalog.currency_for(country_code)
    )
  end

  private

  def normalize_attributes
    self.full_name = full_name.to_s.squish.presence
    self.job_title = job_title.to_s.squish.presence
    self.department = department.to_s.squish.presence
    self.country_code = country_code.to_s.strip.upcase.presence
    self.email = email.to_s.strip.downcase.presence
    self.employment_status = employment_status.to_s.presence || "active"
  end

  def assign_employee_code
    return if employee_code.present?

    self.employee_code = loop do
      generated_code = "EMP-#{SecureRandom.alphanumeric(8).upcase}"
      break generated_code unless self.class.exists?(employee_code: generated_code)
    end
  end
end