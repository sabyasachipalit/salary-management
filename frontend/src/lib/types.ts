export type Country = {
  code: string;
  name: string;
  currency_code: string;
};

export type Employee = {
  id: number;
  employee_code: string;
  full_name: string;
  email: string;
  job_title: string;
  department: string;
  country_code: string;
  country_name: string;
  currency_code: string;
  annual_salary: string | number;
  employment_status: string;
  hired_on: string;
  created_at: string;
  updated_at: string;
};

export type PaginatedEmployees = {
  data: Employee[];
  meta: {
    page: number;
    per_page: number;
    total_count: number;
    total_pages: number;
  };
};

export type SalarySummary = {
  employee_count: number;
  minimum_salary: number | null;
  maximum_salary: number | null;
  average_salary: number | null;
  median_salary: number | null;
  total_payroll: number | null;
};

export type SalaryInsights = {
  country: {
    code: string;
    name: string;
    currency_code: string;
  };
  filters: {
    job_title: string | null;
  };
  summary: SalarySummary;
  job_title_summary?: SalarySummary & { job_title: string };
  headcount_by_status: Array<{
    employment_status: string;
    employee_count: number;
  }>;
  department_breakdown: Array<{
    department: string;
    employee_count: number;
    average_salary: number | null;
    total_payroll: number | null;
  }>;
  top_job_titles: Array<{
    job_title: string;
    employee_count: number;
    average_salary: number | null;
  }>;
};

export type EmployeePayload = {
  full_name: string;
  email: string;
  job_title: string;
  department: string;
  country_code: string;
  annual_salary: number;
  employment_status: string;
  hired_on: string;
};

export type EmployeeFilters = {
  query: string;
  country_code: string;
  job_title: string;
  department: string;
  employment_status: string;
  page: number;
  per_page: number;
};