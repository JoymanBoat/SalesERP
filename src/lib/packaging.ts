/**
 * Packaging & Tiered Pricing Utility Functions
 *
 * This module provides functions for:
 * - Converting between packages and base units
 * - Formatting display strings for warehouse/POS UI
 * - Validating sell quantities against sell modes
 * - Auto-converting loose units into packages
 * - Calculating tiered pricing based on package quantities
 */

import { Prisma } from "@prisma/client";

export interface PackagingConfig {
  baseUnitName: string;
  packageUnitName: string | null;
  unitsPerPackage: number;
  sellMode: "UNIT_ONLY" | "PACKAGE_ONLY" | "BOTH";
}

export interface QuantityBreakdown {
  packages: number;
  looseUnits: number;
  totalBaseUnits: number;
}

export interface PricingTier {
  minPackages: number;
  pricePerPackage: number;
}

/**
 * Convert a total quantity in base units to packages and loose units
 * @example toPackages({ unitsPerPackage: 24 }, 50) => { packages: 2, looseUnits: 2, totalBaseUnits: 50 }
 */
export function toPackages(
  config: Pick<PackagingConfig, "unitsPerPackage">,
  totalBaseUnits: number
): QuantityBreakdown {
  if (
    !Number.isSafeInteger(config.unitsPerPackage) ||
    config.unitsPerPackage < 1 ||
    !Number.isSafeInteger(totalBaseUnits) ||
    totalBaseUnits < 0
  ) {
    throw new RangeError("Package size and total base units must be non-negative safe integers.");
  }

  const packages = Math.floor(totalBaseUnits / config.unitsPerPackage);
  const looseUnits = totalBaseUnits % config.unitsPerPackage;

  return {
    packages,
    looseUnits,
    totalBaseUnits,
  };
}

/**
 * Convert packages and loose units back to total base units
 * @example fromPackages({ unitsPerPackage: 24 }, 2, 2) => 50
 */
export function fromPackages(
  config: Pick<PackagingConfig, "unitsPerPackage">,
  packages: number,
  looseUnits: number
): number {
  if (
    !Number.isSafeInteger(config.unitsPerPackage) ||
    config.unitsPerPackage < 1 ||
    !Number.isSafeInteger(packages) ||
    packages < 0 ||
    !Number.isSafeInteger(looseUnits) ||
    looseUnits < 0
  ) {
    throw new RangeError("Package size, packages, and loose units must be non-negative safe integers.");
  }
  const total = packages * config.unitsPerPackage + looseUnits;
  if (!Number.isSafeInteger(total)) throw new RangeError("Total base units exceed the supported quantity.");
  return total;
}

/**
 * Format quantity for warehouse/POS display
 * @example formatPackageDisplay({ baseUnitName: "bottle", packageUnitName: "crate", unitsPerPackage: 24 }, 50)
 *   => "2 crates, 2 bottles"
 */
export function formatPackageDisplay(
  config: PackagingConfig,
  totalBaseUnits: number
): string {
  if (totalBaseUnits < 0) {
    throw new Error("Total base units cannot be negative");
  }

  const breakdown = toPackages(config, totalBaseUnits);

  if (!config.packageUnitName) {
    // No packaging, just display base units
    return `${breakdown.totalBaseUnits} ${pluralizeUnit(config.baseUnitName, breakdown.totalBaseUnits)}`;
  }

  const parts: string[] = [];

  if (breakdown.packages > 0) {
    parts.push(
      `${breakdown.packages} ${pluralizeUnit(config.packageUnitName, breakdown.packages)}`
    );
  }

  if (breakdown.looseUnits > 0) {
    parts.push(
      `${breakdown.looseUnits} ${pluralizeUnit(config.baseUnitName, breakdown.looseUnits)}`
    );
  }

  if (parts.length === 0) {
    return `0 ${pluralizeUnit(config.baseUnitName, 0)}`;
  }

  return parts.join(", ");
}

/**
 * Parse user input (packages and loose units) with validation against sell mode
 * @throws Error if the parsed quantity is invalid for the sell mode
 */
export function parsePackageInput(
  config: PackagingConfig,
  packages: number | null | undefined,
  looseUnits: number | null | undefined
): QuantityBreakdown {
  const p = packages ?? 0;
  const lu = looseUnits ?? 0;

  if (p < 0 || lu < 0) {
    throw new Error("Packages and loose units cannot be negative");
  }

  if (config.sellMode === "UNIT_ONLY" && p > 0) {
    throw new Error("This product can only be sold in base units");
  }

  if (config.sellMode === "PACKAGE_ONLY" && lu > 0) {
    throw new Error("This product can only be sold in packages");
  }

  if (config.sellMode === "PACKAGE_ONLY" && p === 0) {
    throw new Error("Must specify at least one package for this product");
  }

  if (config.sellMode === "UNIT_ONLY" && p === 0 && lu === 0) {
    throw new Error("Must specify at least one unit for this product");
  }

  if (config.sellMode === "BOTH" && p === 0 && lu === 0) {
    // For BOTH mode with null/undefined inputs, return valid zero breakdown
    // The caller can then handle whether to allow this
    return {
      packages: 0,
      looseUnits: 0,
      totalBaseUnits: 0,
    };
  }

  const totalBaseUnits = fromPackages(config, p, lu);
  if (config.sellMode === "UNIT_ONLY") return { packages: 0, looseUnits: totalBaseUnits, totalBaseUnits };
  return toPackages(config, totalBaseUnits);
}

/**
 * Validate a sell quantity is compatible with the sell mode
 */
export function validateSellQuantity(
  config: PackagingConfig,
  packages: number,
  looseUnits: number
): boolean {
  if (packages < 0 || looseUnits < 0) {
    return false;
  }

  if (config.sellMode === "UNIT_ONLY" && packages > 0) {
    return false;
  }

  if (config.sellMode === "PACKAGE_ONLY" && looseUnits > 0) {
    return false;
  }

  if (packages === 0 && looseUnits === 0) {
    return false;
  }

  return true;
}

/**
 * Auto-convert loose units into full packages for pricing
 * Example: 24 single bottles becomes 1 package + 0 loose units
 */
export function autoConvertLooseUnits(
  config: PackagingConfig,
  packages: number,
  looseUnits: number
): QuantityBreakdown {
  const totalBaseUnits = fromPackages(config, packages, looseUnits);
  return toPackages(config, totalBaseUnits);
}

export function formatQuantityBreakdown(
  packages: number | null | undefined,
  looseUnits: number | null | undefined,
  packageUnitName: string | null,
  baseUnitName: string,
): string {
  if (packages == null || looseUnits == null) return "";
  const parts: string[] = [];
  if (packages > 0 && packageUnitName) {
    parts.push(`${packages} ${pluralizeUnit(packageUnitName, packages)}`);
  }
  if (looseUnits > 0 || parts.length === 0) {
    parts.push(`${looseUnits} ${pluralizeUnit(baseUnitName, looseUnits)}`);
  }
  return parts.join(", ");
}

function pluralizeUnit(unit: string, quantity: number) {
  if (quantity === 1) return unit;
  if (/(s|x|z|ch|sh)$/i.test(unit)) return `${unit}es`;
  if (/[^aeiou]y$/i.test(unit)) return `${unit.slice(0, -1)}ies`;
  return `${unit}s`;
}

/**
 * Find the applicable pricing tier for a given package quantity
 * Tiers should be sorted by minPackages in ascending order
 * @example
 * tiers = [{minPackages: 1, pricePerPackage: 100}, {minPackages: 10, pricePerPackage: 90}]
 * findApplicableTier(tiers, 15) => { minPackages: 10, pricePerPackage: 90 }
 */
export function findApplicableTier(
  tiers: PricingTier[],
  packageQuantity: number
): PricingTier | null {
  if (!tiers || tiers.length === 0) {
    return null;
  }

  // Find the highest tier where minPackages <= packageQuantity
  let applicableTier: PricingTier | null = null;
  for (const tier of tiers) {
    if (tier.minPackages <= packageQuantity) {
      applicableTier = tier;
    } else {
      break; // Since tiers are sorted, we can stop
    }
  }

  return applicableTier;
}

/**
 * Calculate line total for a cart item with tiered pricing
 * @param packageQuantity Number of packages being purchased
 * @param singleUnitPrice Price per single unit (for UNIT_ONLY or partial packages)
 * @param tiers Sorted pricing tiers (should be sorted by minPackages ASC)
 * @param config Packaging configuration
 * @returns { lineTotal, appliedTier, appliedPrice }
 */
export interface LineCalculation {
  lineTotal: Prisma.Decimal | number;
  appliedTier: PricingTier | null;
  appliedPrice: Prisma.Decimal | number;
}

export function calculateLineTotal(
  packages: number,
  looseUnits: number,
  singleUnitPrice: Prisma.Decimal | number,
  tiers: PricingTier[],
  config: PackagingConfig
): LineCalculation {
  const applicableTier = findApplicableTier(tiers, packages);

  let lineTotal: Prisma.Decimal | number;

  if (applicableTier) {
    // Apply tiered pricing for packages
    const tierPrice = new Prisma.Decimal(applicableTier.pricePerPackage);
    const packageTotal = new Prisma.Decimal(packages).times(tierPrice);

    // Add loose units at single unit price
    const singlePrice = new Prisma.Decimal(singleUnitPrice);
    const looseTotal = new Prisma.Decimal(looseUnits).times(singlePrice);

    lineTotal = packageTotal.plus(looseTotal);
  } else {
    // No applicable tier, use single unit price for everything
    const singlePrice = new Prisma.Decimal(singleUnitPrice);
    const totalUnits = packages * config.unitsPerPackage + looseUnits;
    lineTotal = new Prisma.Decimal(totalUnits).times(singlePrice);
  }

  return {
    lineTotal,
    appliedTier: applicableTier,
    appliedPrice: applicableTier
      ? new Prisma.Decimal(applicableTier.pricePerPackage)
      : new Prisma.Decimal(singleUnitPrice),
  };
}

/**
 * Calculate total available stock from reserved or committed inventory
 * This considers packages that can be fulfilled and loose units that might need overflow handling
 */
export function calculateAvailableStock(
  inventory: number,
  config: PackagingConfig
): {
  availablePackages: number;
  availableLooseUnits: number;
  availableTotal: number;
} {
  const breakdown = toPackages(config, inventory);
  return {
    availablePackages: breakdown.packages,
    availableLooseUnits: breakdown.looseUnits,
    availableTotal: inventory,
  };
}

/**
 * Validate sufficient stock exists for a sale
 */
export function validateStockAvailable(
  inventory: number,
  packagesRequested: number,
  looseUnitsRequested: number,
  config: PackagingConfig
): boolean {
  const totalUnitsRequested = fromPackages(
    config,
    packagesRequested,
    looseUnitsRequested
  );
  return inventory >= totalUnitsRequested;
}
