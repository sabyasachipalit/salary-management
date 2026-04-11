import { describe, expect, it } from "vitest";
import { formatCurrency, formatDate, titleizeStatus } from "@/lib/formatters";

describe("formatters", () => {
  it("formats currency values for display", () => {
    expect(formatCurrency(125000, "USD")).toBe("$125,000");
  });

  it("returns a placeholder for missing currency values", () => {
    expect(formatCurrency(null, "USD")).toBe("-");
  });

  it("formats ISO dates into a readable label", () => {
    expect(formatDate("2024-01-15")).toBe("Jan 15, 2024");
  });

  it("titleizes underscore-separated statuses", () => {
    expect(titleizeStatus("on_leave")).toBe("On Leave");
  });
});