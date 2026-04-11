class EmployeeSeedBuilder
  TARGET_COUNT = 10_000
  BATCH_SIZE = 1_000

  JOB_PROFILES = [
    { job_title: "Software Engineer", department: "Engineering", base_salary: 95_000, weight: 24 },
    { job_title: "Senior Software Engineer", department: "Engineering", base_salary: 135_000, weight: 15 },
    { job_title: "Product Manager", department: "Product", base_salary: 120_000, weight: 10 },
    { job_title: "Designer", department: "Design", base_salary: 88_000, weight: 7 },
    { job_title: "Data Analyst", department: "Analytics", base_salary: 84_000, weight: 9 },
    { job_title: "Finance Manager", department: "Finance", base_salary: 110_000, weight: 8 },
    { job_title: "HR Manager", department: "People Operations", base_salary: 92_000, weight: 9 },
    { job_title: "Recruiter", department: "Talent", base_salary: 72_000, weight: 8 },
    { job_title: "Customer Support Lead", department: "Support", base_salary: 68_000, weight: 6 },
    { job_title: "Operations Manager", department: "Operations", base_salary: 98_000, weight: 4 }
  ].freeze

  COUNTRY_WEIGHTS = [
    { code: "US", weight: 24 },
    { code: "IN", weight: 22 },
    { code: "GB", weight: 12 },
    { code: "DE", weight: 11 },
    { code: "CA", weight: 10 },
    { code: "SG", weight: 8 },
    { code: "AU", weight: 6 },
    { code: "NL", weight: 7 }
  ].freeze

  EMPLOYMENT_STATUS_WEIGHTS = [
    { status: "active", weight: 87 },
    { status: "on_leave", weight: 8 },
    { status: "terminated", weight: 5 }
  ].freeze

  COUNTRY_SALARY_MULTIPLIERS = {
    "AU" => 1.05,
    "CA" => 0.92,
    "DE" => 0.89,
    "GB" => 0.94,
    "IN" => 0.38,
    "NL" => 0.91,
    "SG" => 1.02,
    "US" => 1.0
  }.freeze

  attr_reader :target_count

  def initialize(
    first_names_path: Rails.root.join("db/seeds/first_names.txt"),
    last_names_path: Rails.root.join("db/seeds/last_names.txt"),
    target_count: TARGET_COUNT,
    seed: 20260411
  )
    @first_names_path = first_names_path
    @last_names_path = last_names_path
    @target_count = target_count
    @seed = seed
  end

  def each_batch(batch_size: BATCH_SIZE)
    return enum_for(:each_batch, batch_size:) unless block_given?

    random = Random.new(@seed)
    first_names = load_names(@first_names_path)
    last_names = load_names(@last_names_path)
    timestamp = Time.zone.now
    current_batch = []

    target_count.times do |index|
      current_batch << build_record(
        index: index,
        random: random,
        first_names: first_names,
        last_names: last_names,
        timestamp: timestamp
      )

      next unless current_batch.size >= batch_size

      yield current_batch
      current_batch = []
    end

    yield current_batch if current_batch.any?
  end

  private

  def build_record(index:, random:, first_names:, last_names:, timestamp:)
    country_code = weighted_pick(COUNTRY_WEIGHTS, random).fetch(:code)
    job_profile = weighted_pick(JOB_PROFILES, random)
    employment_status = weighted_pick(EMPLOYMENT_STATUS_WEIGHTS, random).fetch(:status)
    first_name = first_names[index % first_names.length]
    last_name_offset = (index / first_names.length) + random.rand(last_names.length)
    last_name = last_names[last_name_offset % last_names.length]
    full_name = "#{first_name} #{last_name}"
    annual_salary = build_salary(job_profile:, country_code:, random:)
    employee_number = index + 1

    {
      employee_code: format("EMP-%05d", employee_number),
      full_name: full_name,
      email: build_email(first_name:, last_name:, employee_number:),
      job_title: job_profile.fetch(:job_title),
      department: job_profile.fetch(:department),
      country_code: country_code,
      annual_salary: annual_salary,
      employment_status: employment_status,
      hired_on: build_hired_on(random),
      created_at: timestamp,
      updated_at: timestamp
    }
  end

  def build_email(first_name:, last_name:, employee_number:)
    "#{first_name.downcase}.#{last_name.downcase}.#{employee_number}@example.com"
  end

  def build_hired_on(random)
    Date.new(2016, 1, 1) + random.rand(0..3650)
  end

  def build_salary(job_profile:, country_code:, random:)
    salary_multiplier = COUNTRY_SALARY_MULTIPLIERS.fetch(country_code)
    variance = 0.85 + random.rand * 0.30
    (job_profile.fetch(:base_salary) * salary_multiplier * variance).round(2)
  end

  def load_names(path)
    File.readlines(path, chomp: true).filter_map do |name|
      stripped_name = name.strip
      stripped_name if stripped_name.present?
    end
  end

  def weighted_pick(weighted_items, random)
    total_weight = weighted_items.sum { |item| item.fetch(:weight) }
    target_weight = random.rand(total_weight)
    running_weight = 0

    weighted_items.find do |item|
      running_weight += item.fetch(:weight)
      running_weight > target_weight
    end
  end
end