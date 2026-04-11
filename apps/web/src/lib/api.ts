import {
  Country,
  Employee,
  EmployeeFilters,
  EmployeePayload,
  PaginatedEmployees,
  SalaryInsights
} from "@/lib/types";

const API_BASE_URL = process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:3001";

async function apiRequest<T>(path: string, init?: RequestInit): Promise<T> {
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...init,
    headers: {
      "Content-Type": "application/json",
      Accept: "application/json",
      ...(init?.headers ?? {})
    },
    cache: "no-store"
  });

  if (!response.ok) {
    const errorBody = await response.json().catch(() => null);
    const message = errorBody?.messages?.join(", ") ?? errorBody?.message ?? `Request failed with status ${response.status}`;
    throw new Error(message);
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return response.json() as Promise<T>;
}

export function buildEmployeeQuery(filters: Partial<EmployeeFilters>) {
  const params = new URLSearchParams();

  Object.entries(filters).forEach(([key, value]) => {
    if (value === undefined || value === null || value === "") {
      return;
    }

    params.set(key, String(value));
  });

  return params.toString();
}

export async function fetchCountries() {
  const response = await apiRequest<{ data: Country[] }>("/api/v1/reference_data/countries");
  return response.data;
}

export async function fetchEmployees(filters: Partial<EmployeeFilters>) {
  const query = buildEmployeeQuery(filters);
  return apiRequest<PaginatedEmployees>(`/api/v1/employees${query ? `?${query}` : ""}`);
}

export async function createEmployee(payload: EmployeePayload) {
  const response = await apiRequest<{ data: Employee }>("/api/v1/employees", {
    method: "POST",
    body: JSON.stringify({ employee: payload })
  });

  return response.data;
}

export async function updateEmployee(id: number, payload: Partial<EmployeePayload>) {
  const response = await apiRequest<{ data: Employee }>(`/api/v1/employees/${id}`, {
    method: "PATCH",
    body: JSON.stringify({ employee: payload })
  });

  return response.data;
}

export async function deleteEmployee(id: number) {
  await apiRequest<void>(`/api/v1/employees/${id}`, {
    method: "DELETE"
  });
}

export async function fetchSalaryInsights(countryCode: string, jobTitle?: string) {
  const params = new URLSearchParams({ country_code: countryCode });

  if (jobTitle) {
    params.set("job_title", jobTitle);
  }

  const response = await apiRequest<{ data: SalaryInsights }>(`/api/v1/salary_insights?${params.toString()}`);
  return response.data;
}