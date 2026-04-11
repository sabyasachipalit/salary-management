"use client";

import { useEffect, useMemo, useState } from "react";
import {
  ActionIcon,
  Badge,
  Button,
  Group,
  Loader,
  Modal,
  NativeSelect,
  Paper,
  SimpleGrid,
  Stack,
  Table,
  Text,
  TextInput,
  Title
} from "@mantine/core";
import { DateInput } from "@mantine/dates";
import { useForm } from "@mantine/form";
import { notifications } from "@mantine/notifications";
import { IconEdit, IconPlus, IconTrash } from "@tabler/icons-react";
import dayjs from "dayjs";
import {
  createEmployee,
  deleteEmployee,
  fetchCountries,
  fetchEmployees,
  fetchSalaryInsights,
  updateEmployee
} from "@/lib/api";
import { formatCurrency, formatDate, titleizeStatus } from "@/lib/formatters";
import { Country, Employee, EmployeeFilters, EmployeePayload, SalaryInsights } from "@/lib/types";

const DEFAULT_FILTERS: EmployeeFilters = {
  query: "",
  country_code: "US",
  job_title: "",
  department: "",
  employment_status: "",
  page: 1,
  per_page: 12
};

type FilterDrafts = Pick<EmployeeFilters, "query" | "job_title" | "department">;

const DEFAULT_FILTER_DRAFTS: FilterDrafts = {
  query: DEFAULT_FILTERS.query,
  job_title: DEFAULT_FILTERS.job_title,
  department: DEFAULT_FILTERS.department
};

const EMPLOYMENT_OPTIONS = [
  { value: "active", label: "Active" },
  { value: "on_leave", label: "On Leave" },
  { value: "terminated", label: "Terminated" }
];

type EmployeeFormValues = {
  full_name: string;
  email: string;
  job_title: string;
  department: string;
  country_code: string;
  annual_salary: string;
  employment_status: string;
  hired_on: Date | null;
};

export function DashboardPage() {
  const [countries, setCountries] = useState<Country[]>([]);
  const [filters, setFilters] = useState<EmployeeFilters>(DEFAULT_FILTERS);
  const [filterDrafts, setFilterDrafts] = useState<FilterDrafts>(DEFAULT_FILTER_DRAFTS);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [meta, setMeta] = useState({ page: 1, per_page: 12, total_count: 0, total_pages: 0 });
  const [insights, setInsights] = useState<SalaryInsights | null>(null);
  const [selectedEmployee, setSelectedEmployee] = useState<Employee | null>(null);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isLoading, setIsLoading] = useState(true);
  const [isSaving, setIsSaving] = useState(false);

  const form = useForm<EmployeeFormValues>({
    initialValues: {
      full_name: "",
      email: "",
      job_title: "",
      department: "",
      country_code: DEFAULT_FILTERS.country_code,
      annual_salary: "",
      employment_status: "active",
      hired_on: new Date()
    },
    validate: {
      full_name: (value) => (value.trim().length < 3 ? "Full name is required" : null),
      email: (value) => (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value) ? null : "Valid email is required"),
      job_title: (value) => (value.trim().length < 2 ? "Job title is required" : null),
      department: (value) => (value.trim().length < 2 ? "Department is required" : null),
      country_code: (value) => (value ? null : "Country is required"),
      annual_salary: (value) => (Number(value) > 0 ? null : "Salary must be greater than zero"),
      hired_on: (value) => (value ? null : "Hire date is required")
    }
  });

  const selectedCountry = useMemo(
    () => countries.find((country) => country.code === filters.country_code) ?? countries[0],
    [countries, filters.country_code]
  );

  useEffect(() => {
    const timeoutId = window.setTimeout(() => {
      setFilters((current) => {
        if (
          current.query === filterDrafts.query &&
          current.job_title === filterDrafts.job_title &&
          current.department === filterDrafts.department
        ) {
          return current;
        }

        return {
          ...current,
          query: filterDrafts.query,
          job_title: filterDrafts.job_title,
          department: filterDrafts.department,
          page: 1
        };
      });
    }, 250);

    return () => {
      window.clearTimeout(timeoutId);
    };
  }, [filterDrafts]);

  useEffect(() => {
    async function loadInitialData() {
      try {
        const fetchedCountries = await fetchCountries();
        setCountries(fetchedCountries);
      } catch (error) {
        notifications.show({
          color: "red",
          title: "Could not load countries",
          message: error instanceof Error ? error.message : "Unknown error"
        });
      }
    }

    void loadInitialData();
  }, []);

  useEffect(() => {
    if (!countries.length) {
      return;
    }

    const abortController = new AbortController();

    async function refreshData() {
      setIsLoading(true);

      try {
        const [employeeResponse, insightsResponse] = await Promise.all([
          fetchEmployees(filters, abortController.signal),
          fetchSalaryInsights(filters.country_code, filters.job_title || undefined, abortController.signal)
        ]);

        setEmployees(employeeResponse.data);
        setMeta(employeeResponse.meta);
        setInsights(insightsResponse);
      } catch (error) {
        if (error instanceof DOMException && error.name === "AbortError") {
          return;
        }

        notifications.show({
          color: "red",
          title: "Dashboard refresh failed",
          message: error instanceof Error ? error.message : "Unknown error"
        });
      } finally {
        setIsLoading(false);
      }
    }

    void refreshData();

    return () => {
      abortController.abort();
    };
  }, [countries.length, filters]);

  function openCreateModal() {
    setSelectedEmployee(null);
    form.setValues({
      full_name: "",
      email: "",
      job_title: "",
      department: "",
      country_code: filters.country_code,
      annual_salary: "",
      employment_status: "active",
      hired_on: new Date()
    });
    form.resetDirty();
    setIsModalOpen(true);
  }

  function openEditModal(employee: Employee) {
    setSelectedEmployee(employee);
    form.setValues({
      full_name: employee.full_name,
      email: employee.email,
      job_title: employee.job_title,
      department: employee.department,
      country_code: employee.country_code,
      annual_salary: String(employee.annual_salary),
      employment_status: employee.employment_status,
      hired_on: new Date(employee.hired_on)
    });
    form.resetDirty();
    setIsModalOpen(true);
  }

  async function handleSubmit(values: EmployeeFormValues) {
    setIsSaving(true);

    const payload: EmployeePayload = {
      full_name: values.full_name.trim(),
      email: values.email.trim(),
      job_title: values.job_title.trim(),
      department: values.department.trim(),
      country_code: values.country_code,
      annual_salary: Number(values.annual_salary),
      employment_status: values.employment_status,
      hired_on: dayjs(values.hired_on).format("YYYY-MM-DD")
    };

    try {
      if (selectedEmployee) {
        await updateEmployee(selectedEmployee.id, payload);
        notifications.show({ color: "teal", title: "Employee updated", message: `${values.full_name} was updated.` });
      } else {
        await createEmployee(payload);
        notifications.show({ color: "teal", title: "Employee created", message: `${values.full_name} was added.` });
      }

      setIsModalOpen(false);
      setFilters((current) => ({ ...current, page: 1, country_code: payload.country_code }));
    } catch (error) {
      notifications.show({
        color: "red",
        title: "Save failed",
        message: error instanceof Error ? error.message : "Unknown error"
      });
    } finally {
      setIsSaving(false);
    }
  }

  async function handleDelete(employee: Employee) {
    const isConfirmed = window.confirm(`Delete ${employee.full_name}?`);
    if (!isConfirmed) {
      return;
    }

    try {
      await deleteEmployee(employee.id);
      notifications.show({ color: "teal", title: "Employee deleted", message: `${employee.full_name} was removed.` });
      setFilters((current) => ({ ...current, page: 1 }));
    } catch (error) {
      notifications.show({
        color: "red",
        title: "Delete failed",
        message: error instanceof Error ? error.message : "Unknown error"
      });
    }
  }

  return (
    <main className="app-shell">
      <section className="hero">
        <div className="hero-card">
          <span className="eyebrow">Salary Management Console</span>
          <h1 className="hero-title">Run headcount changes and pay reviews from one HR workspace.</h1>
          <p className="hero-copy">
            Monitor compensation by country, audit payroll exposure, and keep employee data current without waiting on exports.
          </p>
          <div className="hero-metrics">
            <div className="metric-pill">
              <span className="metric-label">Employees</span>
              <span className="metric-value">{meta.total_count}</span>
            </div>
            <div className="metric-pill">
              <span className="metric-label">Country</span>
              <span className="metric-value">{selectedCountry?.name ?? "-"}</span>
            </div>
            <div className="metric-pill">
              <span className="metric-label">Payroll</span>
              <span className="metric-value">
                {insights ? formatCurrency(insights.summary.total_payroll, insights.country.currency_code) : "-"}
              </span>
            </div>
          </div>
        </div>

        <div className="panel-card">
          <Title order={2} className="panel-title">Compensation pulse</Title>
          <Text className="panel-subtitle">Country-level salary summary with optional role targeting.</Text>
          {isLoading || !insights ? (
            <Group justify="center" py="xl">
              <Loader color="teal" />
            </Group>
          ) : (
            <>
              <div className="stat-grid">
                <div className="stat-card">
                  <Text size="xs" c="dimmed">Average salary</Text>
                  <strong>{formatCurrency(insights.summary.average_salary, insights.country.currency_code)}</strong>
                </div>
                <div className="stat-card">
                  <Text size="xs" c="dimmed">Median salary</Text>
                  <strong>{formatCurrency(insights.summary.median_salary, insights.country.currency_code)}</strong>
                </div>
                <div className="stat-card soft-danger">
                  <Text size="xs" c="dimmed">Minimum salary</Text>
                  <strong>{formatCurrency(insights.summary.minimum_salary, insights.country.currency_code)}</strong>
                </div>
                <div className="stat-card">
                  <Text size="xs" c="dimmed">Maximum salary</Text>
                  <strong>{formatCurrency(insights.summary.maximum_salary, insights.country.currency_code)}</strong>
                </div>
              </div>
              <div className="list-grid">
                {insights.headcount_by_status.map((entry) => (
                  <div className="list-row" key={entry.employment_status}>
                    <span>{titleizeStatus(entry.employment_status)}</span>
                    <span>{entry.employee_count} employees</span>
                  </div>
                ))}
              </div>
            </>
          )}
        </div>
      </section>

      <section className="dashboard-grid">
        <div className="section-stack">
          <Paper className="panel-card">
            <Group justify="space-between" align="flex-end">
              <div>
                <Title order={2} className="panel-title">Employee roster</Title>
                <Text className="panel-subtitle">Search, filter, edit, and prune employee records directly from the grid.</Text>
              </div>
              <Button color="teal" leftSection={<IconPlus size={16} />} onClick={openCreateModal}>
                Add employee
              </Button>
            </Group>

            <div className="toolbar-grid">
              <TextInput
                label="Search"
                placeholder="Name, email, or code"
                value={filterDrafts.query}
                onChange={(event) => {
                  const query = event.currentTarget.value;
                  setFilterDrafts((current) => ({ ...current, query }));
                }}
              />
              <NativeSelect
                label="Country"
                data={countries.map((country) => ({ value: country.code, label: country.name }))}
                value={filters.country_code}
                onChange={(event) => {
                  const countryCode = event.currentTarget.value;
                  setFilters((current) => ({ ...current, country_code: countryCode, page: 1 }));
                }}
              />
              <TextInput
                label="Job title"
                placeholder="Filter by role"
                value={filterDrafts.job_title}
                onChange={(event) => {
                  const jobTitle = event.currentTarget.value;
                  setFilterDrafts((current) => ({ ...current, job_title: jobTitle }));
                }}
              />
              <TextInput
                label="Department"
                placeholder="Filter by team"
                value={filterDrafts.department}
                onChange={(event) => {
                  const department = event.currentTarget.value;
                  setFilterDrafts((current) => ({ ...current, department }));
                }}
              />
              <NativeSelect
                label="Status"
                data={[{ value: "", label: "All statuses" }, ...EMPLOYMENT_OPTIONS]}
                value={filters.employment_status}
                onChange={(event) => {
                  const employmentStatus = event.currentTarget.value;
                  setFilters((current) => ({ ...current, employment_status: employmentStatus, page: 1 }));
                }}
              />
            </div>

            {isLoading ? (
              <Group justify="center" py="xl">
                <Loader color="teal" />
              </Group>
            ) : (
              <>
                <div className="table-scroll">
                  <Table highlightOnHover verticalSpacing="md" horizontalSpacing="md">
                    <Table.Thead>
                      <Table.Tr>
                        <Table.Th>Employee</Table.Th>
                        <Table.Th>Role</Table.Th>
                        <Table.Th>Country</Table.Th>
                        <Table.Th>Salary</Table.Th>
                        <Table.Th>Status</Table.Th>
                        <Table.Th>Hired</Table.Th>
                        <Table.Th />
                      </Table.Tr>
                    </Table.Thead>
                    <Table.Tbody>
                      {employees.map((employee) => (
                        <Table.Tr key={employee.id}>
                          <Table.Td>
                            <Stack gap={2}>
                              <Text fw={700}>{employee.full_name}</Text>
                              <Text size="sm" c="dimmed">{employee.email}</Text>
                              <Text size="xs" c="dimmed">{employee.employee_code}</Text>
                            </Stack>
                          </Table.Td>
                          <Table.Td>
                            <Stack gap={2}>
                              <Text>{employee.job_title}</Text>
                              <Text size="sm" c="dimmed">{employee.department}</Text>
                            </Stack>
                          </Table.Td>
                          <Table.Td>{employee.country_name}</Table.Td>
                          <Table.Td>{formatCurrency(Number(employee.annual_salary), employee.currency_code)}</Table.Td>
                          <Table.Td>
                            <Badge color={employee.employment_status === "terminated" ? "red" : "teal"} variant="light">
                              {titleizeStatus(employee.employment_status)}
                            </Badge>
                          </Table.Td>
                          <Table.Td>{formatDate(employee.hired_on)}</Table.Td>
                          <Table.Td>
                            <Group gap={6} justify="flex-end">
                              <ActionIcon
                                variant="subtle"
                                color="gray"
                                aria-label={`Edit ${employee.full_name}`}
                                onClick={() => openEditModal(employee)}
                              >
                                <IconEdit size={16} />
                              </ActionIcon>
                              <ActionIcon
                                variant="subtle"
                                color="red"
                                aria-label={`Delete ${employee.full_name}`}
                                onClick={() => void handleDelete(employee)}
                              >
                                <IconTrash size={16} />
                              </ActionIcon>
                            </Group>
                          </Table.Td>
                        </Table.Tr>
                      ))}
                    </Table.Tbody>
                  </Table>
                </div>

                <div className="employee-summary">
                  <div className="stat-card">
                    <Text size="xs" c="dimmed">Visible page</Text>
                    <strong>{meta.page}</strong>
                  </div>
                  <div className="stat-card">
                    <Text size="xs" c="dimmed">Page size</Text>
                    <strong>{meta.per_page}</strong>
                  </div>
                  <div className="stat-card">
                    <Text size="xs" c="dimmed">Total pages</Text>
                    <strong>{meta.total_pages}</strong>
                  </div>
                </div>

                <Group justify="space-between" mt="lg">
                  <Button variant="default" disabled={meta.page <= 1} onClick={() => setFilters((current) => ({ ...current, page: current.page - 1 }))}>
                    Previous
                  </Button>
                  <Text size="sm" c="dimmed">Showing page {meta.page} of {Math.max(meta.total_pages, 1)}</Text>
                  <Button color="teal" disabled={meta.page >= meta.total_pages} onClick={() => setFilters((current) => ({ ...current, page: current.page + 1 }))}>
                    Next
                  </Button>
                </Group>
              </>
            )}
          </Paper>
        </div>

        <div className="section-stack">
          <Paper className="panel-card">
            <Title order={2} className="panel-title">Role and department view</Title>
            <Text className="panel-subtitle">Useful slices for compensation reviews and spot-checking payroll concentration.</Text>
            {isLoading || !insights ? (
              <Group justify="center" py="xl">
                <Loader color="teal" />
              </Group>
            ) : (
              <>
                {insights.job_title_summary ? (
                  <div className="stat-card" style={{ marginTop: 16 }}>
                    <Text size="xs" c="dimmed">Average for {insights.job_title_summary.job_title}</Text>
                    <strong>{formatCurrency(insights.job_title_summary.average_salary, insights.country.currency_code)}</strong>
                    <Text size="sm" c="dimmed">{insights.job_title_summary.employee_count} employees in selected country</Text>
                  </div>
                ) : null}

                <div className="list-grid">
                  {insights.department_breakdown.slice(0, 5).map((entry) => (
                    <div className="list-row" key={entry.department}>
                      <span>{entry.department}</span>
                      <span>{formatCurrency(entry.average_salary, insights.country.currency_code)} avg</span>
                    </div>
                  ))}
                </div>

                <div className="list-grid">
                  {insights.top_job_titles.map((entry) => (
                    <div className="list-row" key={entry.job_title}>
                      <span>{entry.job_title}</span>
                      <span>{entry.employee_count} employees</span>
                    </div>
                  ))}
                </div>
              </>
            )}
          </Paper>
        </div>
      </section>

      <Modal
        opened={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        title={selectedEmployee ? "Edit employee" : "Add employee"}
        centered
        size="lg"
      >
        <form onSubmit={form.onSubmit((values) => void handleSubmit(values))}>
          <SimpleGrid cols={{ base: 1, sm: 2 }} spacing="md">
            <TextInput label="Full name" withAsterisk {...form.getInputProps("full_name")} />
            <TextInput label="Email" withAsterisk {...form.getInputProps("email")} />
            <TextInput label="Job title" withAsterisk {...form.getInputProps("job_title")} />
            <TextInput label="Department" withAsterisk {...form.getInputProps("department")} />
            <NativeSelect
              label="Country"
              withAsterisk
              data={countries.map((country) => ({ value: country.code, label: country.name }))}
              {...form.getInputProps("country_code")}
            />
            <TextInput label="Annual salary" withAsterisk {...form.getInputProps("annual_salary")} />
            <NativeSelect label="Employment status" data={EMPLOYMENT_OPTIONS} {...form.getInputProps("employment_status")} />
            <DateInput label="Hired on" withAsterisk valueFormat="YYYY-MM-DD" {...form.getInputProps("hired_on")} />
          </SimpleGrid>
          <Group justify="flex-end" mt="xl">
            <Button variant="default" onClick={() => setIsModalOpen(false)}>Cancel</Button>
            <Button type="submit" color="teal" loading={isSaving}>{selectedEmployee ? "Save changes" : "Create employee"}</Button>
          </Group>
        </form>
      </Modal>
    </main>
  );
}