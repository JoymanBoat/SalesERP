import { describe, expect, it } from "vitest";

import { packagingTypeChoices, resolvePackagingTypes } from "./packaging-types";

describe("packaging type choices", () => {
  it("provides common defaults to new businesses", () => {
    const choices = packagingTypeChoices([]);
    expect(choices.units).toEqual(expect.arrayContaining(["unit", "bottle", "piece", "sachet", "can"]));
    expect(choices.packages).toEqual(expect.arrayContaining(["crate", "carton", "box", "pack", "sack"]));
  });

  it("applies organization overrides without removing disabled types from settings", () => {
    const overrides = [
      { kind: "UNIT" as const, name: "bottle", enabled: false },
      { kind: "PACKAGE" as const, name: "hamper", enabled: true },
    ];
    expect(packagingTypeChoices(overrides).units).not.toContain("bottle");
    expect(packagingTypeChoices(overrides).packages).toContain("hamper");
    expect(resolvePackagingTypes(overrides)).toContainEqual({ kind: "UNIT", name: "bottle", enabled: false });
  });
});
