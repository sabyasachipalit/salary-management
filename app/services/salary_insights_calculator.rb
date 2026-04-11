class SalaryInsightsCalculator
  def initialize(country_code:, job_title: nil)
    @country_code = country_code.to_s.upcase
    @job_title = job_title.to_s.squish.presence
  end

  def call
    {
      country: {
        code: country_code,
        name: CountryCatalog.name_for(country_code),
        currency_code: CountryCatalog.currency_for(country_code)
      },
      filters: {
        job_title: job_title
      },
      summary: aggregate_metrics(country_scope),
      job_title_summary: job_title_summary,
      headcount_by_status: headcount_by_status,
      department_breakdown: department_breakdown,
      top_job_titles: top_job_titles
    }
  end

  private

  attr_reader :country_code, :job_title

  def country_scope
    @country_scope ||= Employee.where(country_code: country_code)
  end

  def job_title_scope
    return Employee.none unless job_title

    @job_title_scope ||= country_scope.where(job_title: job_title)
  end

  def aggregate_metrics(scope)
    row = scope.unscope(:order).pick(
      Arel.sql("COUNT(*)"),
      Arel.sql("MIN(annual_salary)"),
      Arel.sql("MAX(annual_salary)"),
      Arel.sql("ROUND(AVG(annual_salary), 2)"),
      Arel.sql("ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_salary)::numeric, 2)"),
      Arel.sql("ROUND(SUM(annual_salary), 2)")
    )

    {
      employee_count: row[0].to_i,
      minimum_salary: decimal_value(row[1]),
      maximum_salary: decimal_value(row[2]),
      average_salary: decimal_value(row[3]),
      median_salary: decimal_value(row[4]),
      total_payroll: decimal_value(row[5])
    }
  end

  def job_title_summary
    return unless job_title

    aggregate_metrics(job_title_scope).merge(job_title: job_title)
  end

  def headcount_by_status
    country_scope.group(:employment_status).order(:employment_status).count.map do |status, employee_count|
      {
        employment_status: status,
        employee_count: employee_count
      }
    end
  end

  def department_breakdown
    country_scope
      .group(:department)
      .order(Arel.sql("COUNT(*) DESC"), :department)
      .pluck(
        :department,
        Arel.sql("COUNT(*)"),
        Arel.sql("ROUND(AVG(annual_salary), 2)"),
        Arel.sql("ROUND(SUM(annual_salary), 2)")
      )
      .map do |department, employee_count, average_salary, total_payroll|
        {
          department: department,
          employee_count: employee_count,
          average_salary: decimal_value(average_salary),
          total_payroll: decimal_value(total_payroll)
        }
      end
  end

  def top_job_titles
    country_scope
      .group(:job_title)
      .order(Arel.sql("COUNT(*) DESC"), :job_title)
      .limit(5)
      .pluck(
        :job_title,
        Arel.sql("COUNT(*)"),
        Arel.sql("ROUND(AVG(annual_salary), 2)")
      )
      .map do |grouped_job_title, employee_count, average_salary|
        {
          job_title: grouped_job_title,
          employee_count: employee_count,
          average_salary: decimal_value(average_salary)
        }
      end
  end

  def decimal_value(value)
    value&.to_f
  end
end