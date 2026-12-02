import { describe, expect, it } from "vitest";

import { parseReportDateRange } from "./reporting";

describe("report date ranges", () => {
  it("uses inclusive business dates with an exclusive end across a daylight-saving change", () => {
    expect(parseReportDateRange("2026-03-08", "2026-03-08", "America/New_York")).toEqual({
      from: "2026-03-08",
      to: "2026-03-08",
      start: new Date("2026-03-08T05:00:00Z"),
      end: new Date("2026-03-09T04:00:00Z"),
    });
  });

  it("rejects missing, invalid and reversed dates", () => {
    for (const [from, to] of [
      ["2026-01-01", undefined],
      ["2026-02-30", "2026-03-01"],
      ["2026-03-02", "2026-03-01"],
      ["2026-01-01", "9999-12-31"],
    ]) {
      expect(parseReportDateRange(from, to, "Africa/Accra")).toHaveProperty("error");
    }
  });
});
