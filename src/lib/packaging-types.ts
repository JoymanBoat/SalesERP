export type PackagingTypeKind = "UNIT" | "PACKAGE";
export type PackagingTypeOption = { kind: PackagingTypeKind; name: string; enabled: boolean };
export type PackagingTypeChoices = { units: string[]; packages: string[] };

export const DEFAULT_PACKAGING_TYPES: Record<PackagingTypeKind, readonly string[]> = {
  UNIT: ["unit", "piece", "bottle", "sachet", "can", "bag", "bar", "roll", "tube", "jar"],
  PACKAGE: ["box", "crate", "carton", "pack", "sack", "bag", "bundle", "case", "tray", "pallet"],
};

export function resolvePackagingTypes(overrides: PackagingTypeOption[]): PackagingTypeOption[] {
  const options = new Map<string, PackagingTypeOption>();
  for (const kind of ["UNIT", "PACKAGE"] as const) {
    for (const name of DEFAULT_PACKAGING_TYPES[kind]) {
      options.set(`${kind}:${name}`, { kind, name, enabled: true });
    }
  }
  for (const option of overrides) options.set(`${option.kind}:${option.name}`, option);
  return [...options.values()].sort((a, b) => a.kind.localeCompare(b.kind) || a.name.localeCompare(b.name));
}

export function packagingTypeChoices(overrides: PackagingTypeOption[]): PackagingTypeChoices {
  const options = resolvePackagingTypes(overrides).filter((option) => option.enabled);
  return {
    units: options.filter((option) => option.kind === "UNIT").map((option) => option.name),
    packages: options.filter((option) => option.kind === "PACKAGE").map((option) => option.name),
  };
}
