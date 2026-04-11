import { afterEach, describe, expect, it, vi } from "vitest";
import {
  buildEmployeeQuery,
  createEmployee,
  deleteEmployee,
  fetchCountries,
  fetchEmployees,
  fetchSalaryInsights,
  updateEmployee
} from "@/lib/api";

describe("api client", () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("builds employee query strings without blank filters", () => {
    const query = buildEmployeeQuery({
      query: "leslie",
      country_code: "US",
      job_title: "",
      page: 2,
      per_page: 12
    });

    expect(query).toBe("query=leslie&country_code=US&page=2&per_page=12");
  });

  it("fetches countries from the reference data endpoint", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ data: [{ code: "US", name: "United States", currency_code: "USD" }] }), {
        status: 200,
        headers: { "Content-Type": "application/json" }
      })
    );

    const result = await fetchCountries();

    expect(fetch).toHaveBeenCalledTimes(1);
    const [requestedUrl, requestInit] = vi.mocked(fetch).mock.calls[0]!;

    expect(requestedUrl).toBe("http://localhost:3001/api/v1/reference_data/countries");
    expect(requestInit?.cache).toBe("no-store");
    expect(requestInit?.headers).toBeInstanceOf(Headers);
    expect((requestInit?.headers as Headers).get("Accept")).toBe("application/json");
    expect((requestInit?.headers as Headers).get("Content-Type")).toBeNull();
    expect(result[0]?.code).toBe("US");
  });

  it("fetches employees with query string filters", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ data: [], meta: { page: 1, per_page: 12, total_count: 0, total_pages: 0 } }), {
        status: 200,
        headers: { "Content-Type": "application/json" }
      })
    );

    await fetchEmployees({ country_code: "IN", query: "grace", per_page: 12, page: 1 });

    expect(fetch).toHaveBeenCalledWith(
      "http://localhost:3001/api/v1/employees?country_code=IN&query=grace&per_page=12&page=1",
      expect.any(Object)
    );
  });

  it("sends employee creation payloads in the expected shape", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ data: { id: 1, full_name: "Leslie Knope" } }), {
        status: 201,
        headers: { "Content-Type": "application/json" }
      })
    );

    await createEmployee({
      full_name: "Leslie Knope",
      email: "leslie@example.com",
      job_title: "HR Manager",
      department: "People Operations",
      country_code: "US",
      annual_salary: 95_000,
      employment_status: "active",
      hired_on: "2024-01-01"
    });

    expect(fetch).toHaveBeenCalledWith(
      "http://localhost:3001/api/v1/employees",
      expect.objectContaining({
        method: "POST",
        body: JSON.stringify({
          employee: {
            full_name: "Leslie Knope",
            email: "leslie@example.com",
            job_title: "HR Manager",
            department: "People Operations",
            country_code: "US",
            annual_salary: 95_000,
            employment_status: "active",
            hired_on: "2024-01-01"
          }
        })
      })
    );
  });

  it("updates employee payloads with PATCH", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ data: { id: 9, department: "Human Resources" } }), {
        status: 200,
        headers: { "Content-Type": "application/json" }
      })
    );

    await updateEmployee(9, { department: "Human Resources" });

    expect(fetch).toHaveBeenCalledWith(
      "http://localhost:3001/api/v1/employees/9",
      expect.objectContaining({
        method: "PATCH",
        body: JSON.stringify({ employee: { department: "Human Resources" } })
      })
    );
  });

  it("handles delete endpoints with 204 responses", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(new Response(null, { status: 204 }));

    await expect(deleteEmployee(3)).resolves.toBeUndefined();
    expect(fetch).toHaveBeenCalledWith(
      "http://localhost:3001/api/v1/employees/3",
      expect.objectContaining({ method: "DELETE" })
    );
  });

  it("includes optional job title filters when fetching salary insights", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ data: { summary: { employee_count: 3 } } }), {
        status: 200,
        headers: { "Content-Type": "application/json" }
      })
    );

    await fetchSalaryInsights("US", "HR Manager");

    expect(fetch).toHaveBeenCalledWith(
      "http://localhost:3001/api/v1/salary_insights?country_code=US&job_title=HR+Manager",
      expect.any(Object)
    );
  });

  it("raises joined validation messages from failed responses", async () => {
    vi.spyOn(global, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ messages: ["Email is invalid", "Annual salary must be greater than 0"] }), {
        status: 422,
        headers: { "Content-Type": "application/json" }
      })
    );

    await expect(
      createEmployee({
        full_name: "Invalid Employee",
        email: "invalid",
        job_title: "HR Associate",
        department: "People Operations",
        country_code: "US",
        annual_salary: 0,
        employment_status: "active",
        hired_on: "2024-01-01"
      })
    ).rejects.toThrow("Email is invalid, Annual salary must be greater than 0");
  });
});