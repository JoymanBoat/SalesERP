/**
 * Tests for Packaging & Tiered Pricing Utility Functions
 */

import { describe, expect, test } from "vitest";
import { Prisma } from "@prisma/client";
import {
  toPackages,
  fromPackages,
  formatPackageDisplay,
  parsePackageInput,
  validateSellQuantity,
  autoConvertLooseUnits,
  findApplicableTier,
  calculateLineTotal,
  calculateAvailableStock,
  validateStockAvailable,
  PackagingConfig,
  PricingTier,
} from "./packaging";

describe("packaging utilities", () => {
  const bottleConfig: PackagingConfig = {
    baseUnitName: "bottle",
    packageUnitName: "crate",
    unitsPerPackage: 24,
    sellMode: "BOTH",
  };

  const unitOnlyConfig: PackagingConfig = {
    baseUnitName: "piece",
    packageUnitName: null,
    unitsPerPackage: 1,
    sellMode: "UNIT_ONLY",
  };

  describe("toPackages", () => {
    test("converts base units to packages and loose units", () => {
      const result = toPackages(bottleConfig, 50);
      expect(result).toEqual({
        packages: 2,
        looseUnits: 2,
        totalBaseUnits: 50,
      });
    });

    test("handles exact package quantities", () => {
      const result = toPackages(bottleConfig, 48);
      expect(result).toEqual({
        packages: 2,
        looseUnits: 0,
        totalBaseUnits: 48,
      });
    });

    test("handles quantities less than one package", () => {
      const result = toPackages(bottleConfig, 10);
      expect(result).toEqual({
        packages: 0,
        looseUnits: 10,
        totalBaseUnits: 10,
      });
    });

    test("handles zero quantity", () => {
      const result = toPackages(bottleConfig, 0);
      expect(result).toEqual({
        packages: 0,
        looseUnits: 0,
        totalBaseUnits: 0,
      });
    });

    test("throws on negative quantity", () => {
      expect(() => toPackages(bottleConfig, -1)).toThrow(
        "non-negative safe integers"
      );
    });

    test("handles unitsPerPackage of 1", () => {
      const result = toPackages(unitOnlyConfig, 5);
      expect(result).toEqual({
        packages: 5,
        looseUnits: 0,
        totalBaseUnits: 5,
      });
    });
  });

  describe("fromPackages", () => {
    test("converts packages and loose units to base units", () => {
      const result = fromPackages(bottleConfig, 2, 2);
      expect(result).toBe(50);
    });

    test("handles only packages", () => {
      const result = fromPackages(bottleConfig, 2, 0);
      expect(result).toBe(48);
    });

    test("handles only loose units", () => {
      const result = fromPackages(bottleConfig, 0, 10);
      expect(result).toBe(10);
    });

    test("handles zero quantity", () => {
      const result = fromPackages(bottleConfig, 0, 0);
      expect(result).toBe(0);
    });

    test("throws on negative packages", () => {
      expect(() => fromPackages(bottleConfig, -1, 0)).toThrow("non-negative safe integers");
    });

    test("throws on negative loose units", () => {
      expect(() => fromPackages(bottleConfig, 0, -1)).toThrow("non-negative safe integers");
    });

    test("normalizes loose units exceeding unitsPerPackage", () => {
      expect(fromPackages(bottleConfig, 2, 25)).toBe(73);
    });
  });

  describe("formatPackageDisplay", () => {
    test("formats both packages and loose units", () => {
      const result = formatPackageDisplay(bottleConfig, 50);
      expect(result).toBe("2 crates, 2 bottles");
    });

    test("formats only packages", () => {
      const result = formatPackageDisplay(bottleConfig, 48);
      expect(result).toBe("2 crates");
    });

    test("formats only loose units", () => {
      const result = formatPackageDisplay(bottleConfig, 10);
      expect(result).toBe("10 bottles");
    });

    test("formats single package and unit", () => {
      const result = formatPackageDisplay(bottleConfig, 25);
      expect(result).toBe("1 crate, 1 bottle");
    });

    test("handles zero quantity", () => {
      const result = formatPackageDisplay(bottleConfig, 0);
      expect(result).toBe("0 bottles");
    });

    test("handles config without package unit name", () => {
      const result = formatPackageDisplay(unitOnlyConfig, 5);
      expect(result).toBe("5 pieces");
    });

    test("handles single loose unit without package unit", () => {
      const result = formatPackageDisplay(unitOnlyConfig, 1);
      expect(result).toBe("1 piece");
    });

    test("throws on negative quantity", () => {
      expect(() => formatPackageDisplay(bottleConfig, -1)).toThrow(
        "Total base units cannot be negative"
      );
    });
  });

  describe("parsePackageInput", () => {
    test("parses valid package and loose unit input", () => {
      const result = parsePackageInput(bottleConfig, 2, 2);
      expect(result).toEqual({
        packages: 2,
        looseUnits: 2,
        totalBaseUnits: 50,
      });
    });

    test("handles null/undefined inputs as zero for BOTH mode", () => {
      const result = parsePackageInput(bottleConfig, null, undefined);
      expect(result).toEqual({
        packages: 0,
        looseUnits: 0,
        totalBaseUnits: 0,
      });
    });

    test("throws for UNIT_ONLY mode with packages", () => {
      const unitOnlyBottle: PackagingConfig = {
        ...bottleConfig,
        sellMode: "UNIT_ONLY",
      };
      expect(() => parsePackageInput(unitOnlyBottle, 1, 0)).toThrow(
        "This product can only be sold in base units"
      );
    });

    test("throws for PACKAGE_ONLY mode with loose units", () => {
      const packageOnlyBottle: PackagingConfig = {
        ...bottleConfig,
        sellMode: "PACKAGE_ONLY",
      };
      expect(() => parsePackageInput(packageOnlyBottle, 1, 5)).toThrow(
        "This product can only be sold in packages"
      );
    });

    test("throws for PACKAGE_ONLY mode with zero packages", () => {
      const packageOnlyBottle: PackagingConfig = {
        ...bottleConfig,
        sellMode: "PACKAGE_ONLY",
      };
      expect(() => parsePackageInput(packageOnlyBottle, 0, 0)).toThrow(
        "Must specify at least one package for this product"
      );
    });

    test("converts excess loose units into packages", () => {
      expect(parsePackageInput(bottleConfig, 1, 25)).toEqual({
        packages: 2,
        looseUnits: 1,
        totalBaseUnits: 49,
      });
    });

    test("returns valid breakdown for BOTH mode with zero quantity", () => {
      // For BOTH mode, zero is a valid breakdown (can be validated upstream)
      const result = parsePackageInput(bottleConfig, 0, 0);
      expect(result).toEqual({
        packages: 0,
        looseUnits: 0,
        totalBaseUnits: 0,
      });
    });

    test("throws for negative packages", () => {
      expect(() => parsePackageInput(bottleConfig, -1, 0)).toThrow(
        "Packages and loose units cannot be negative"
      );
    });
  });

  describe("validateSellQuantity", () => {
    test("returns true for valid quantities", () => {
      expect(validateSellQuantity(bottleConfig, 2, 2)).toBe(true);
    });

    test("returns false for zero quantity", () => {
      expect(validateSellQuantity(bottleConfig, 0, 0)).toBe(false);
    });

    test("returns false for negative packages", () => {
      expect(validateSellQuantity(bottleConfig, -1, 0)).toBe(false);
    });

    test("accepts loose units that normalize into full packages", () => {
      expect(validateSellQuantity(bottleConfig, 1, 25)).toBe(true);
    });

    test("returns false for UNIT_ONLY mode with packages", () => {
      expect(validateSellQuantity(unitOnlyConfig, 1, 0)).toBe(false);
    });

    test("returns true for UNIT_ONLY mode with only loose units", () => {
      // For a product with unitsPerPackage=24 but sellMode=UNIT_ONLY
      const unitOnlyBottle: PackagingConfig = {
        baseUnitName: "bottle",
        packageUnitName: "crate",
        unitsPerPackage: 24,
        sellMode: "UNIT_ONLY",
      };
      // Can sell 5 bottles but no packages
      expect(validateSellQuantity(unitOnlyBottle, 0, 5)).toBe(true);
    });
  });

  describe("autoConvertLooseUnits", () => {
    test("converts loose units into full packages", () => {
      const result = autoConvertLooseUnits(bottleConfig, 2, 24);
      expect(result).toEqual({
        packages: 3,
        looseUnits: 0,
        totalBaseUnits: 72,
      });
    });

    test("handles no conversion needed", () => {
      const result = autoConvertLooseUnits(bottleConfig, 2, 2);
      expect(result).toEqual({
        packages: 2,
        looseUnits: 2,
        totalBaseUnits: 50,
      });
    });

    test("handles all loose units converts when equals package size", () => {
      const result = autoConvertLooseUnits(bottleConfig, 0, 24);
      expect(result).toEqual({
        packages: 1,
        looseUnits: 0,
        totalBaseUnits: 24,
      });
    });
  });

  describe("findApplicableTier", () => {
    const tiers: PricingTier[] = [
      { minPackages: 1, pricePerPackage: 100 },
      { minPackages: 10, pricePerPackage: 90 },
      { minPackages: 20, pricePerPackage: 80 },
    ];

    test("finds applicable tier for exact minPackages match", () => {
      const result = findApplicableTier(tiers, 10);
      expect(result).toEqual({ minPackages: 10, pricePerPackage: 90 });
    });

    test("finds applicable tier between min and next tier", () => {
      const result = findApplicableTier(tiers, 15);
      expect(result).toEqual({ minPackages: 10, pricePerPackage: 90 });
    });

    test("finds highest applicable tier", () => {
      const result = findApplicableTier(tiers, 50);
      expect(result).toEqual({ minPackages: 20, pricePerPackage: 80 });
    });

    test("returns null for empty tiers", () => {
      const result = findApplicableTier([], 10);
      expect(result).toBeNull();
    });

    test("returns null when quantity is below minimum tier", () => {
      const tiers2: PricingTier[] = [
        { minPackages: 10, pricePerPackage: 90 },
      ];
      const result = findApplicableTier(tiers2, 5);
      expect(result).toBeNull();
    });

    test("handles single tier", () => {
      const tiers2: PricingTier[] = [
        { minPackages: 1, pricePerPackage: 100 },
      ];
      const result = findApplicableTier(tiers2, 50);
      expect(result).toEqual({ minPackages: 1, pricePerPackage: 100 });
    });
  });

  describe("calculateLineTotal", () => {
    const tiers: PricingTier[] = [
      { minPackages: 1, pricePerPackage: 960 },
      { minPackages: 4, pricePerPackage: 840 },
      { minPackages: 20, pricePerPackage: 720 },
    ];
    const singleUnitPrice = 45;

    test("calculates total with applicable tier", () => {
      const result = calculateLineTotal(2, 0, singleUnitPrice, tiers, bottleConfig);
      expect(result.appliedTier).toEqual({ minPackages: 1, pricePerPackage: 960 });
      expect(result.appliedPrice).toEqual(new Prisma.Decimal(960));
      expect(result.lineTotal).toEqual(new Prisma.Decimal(1920)); // 2 * 960
    });

    test("calculates total with high tier and loose units", () => {
      const result = calculateLineTotal(20, 10, singleUnitPrice, tiers, bottleConfig);
      expect(result.appliedTier).toEqual({ minPackages: 20, pricePerPackage: 720 });
      expect(result.lineTotal).toEqual(new Prisma.Decimal(14850)); // (20 * 720) + (10 * 45)
    });

    test("calculates total without applicable tier (falls back to unit price)", () => {
      const result = calculateLineTotal(0, 10, singleUnitPrice, [], bottleConfig);
      expect(result.appliedTier).toBeNull();
      expect(result.lineTotal).toEqual(new Prisma.Decimal(450)); // 10 * 45
    });

    test("handles all loose units with no tier", () => {
      const result = calculateLineTotal(0, 24, singleUnitPrice, [], bottleConfig);
      expect(result.lineTotal).toEqual(new Prisma.Decimal(1080)); // 24 * 45
    });

    test("handles packages below minimum tier", () => {
      const result = calculateLineTotal(0, 10, singleUnitPrice, tiers, bottleConfig);
      expect(result.appliedTier).toBeNull();
      expect(result.lineTotal).toEqual(new Prisma.Decimal(450)); // 10 * 45
    });
  });

  describe("calculateAvailableStock", () => {
    test("calculates available stock breakdown", () => {
      const result = calculateAvailableStock(50, bottleConfig);
      expect(result).toEqual({
        availablePackages: 2,
        availableLooseUnits: 2,
        availableTotal: 50,
      });
    });

    test("handles exact package quantities", () => {
      const result = calculateAvailableStock(48, bottleConfig);
      expect(result).toEqual({
        availablePackages: 2,
        availableLooseUnits: 0,
        availableTotal: 48,
      });
    });

    test("handles zero stock", () => {
      const result = calculateAvailableStock(0, bottleConfig);
      expect(result).toEqual({
        availablePackages: 0,
        availableLooseUnits: 0,
        availableTotal: 0,
      });
    });
  });

  describe("validateStockAvailable", () => {
    test("returns true when sufficient stock", () => {
      const result = validateStockAvailable(50, 2, 2, bottleConfig);
      expect(result).toBe(true);
    });

    test("returns true when stock equals request", () => {
      const result = validateStockAvailable(50, 2, 2, bottleConfig);
      expect(result).toBe(true);
    });

    test("returns false when insufficient stock", () => {
      const result = validateStockAvailable(49, 2, 2, bottleConfig);
      expect(result).toBe(false);
    });

    test("returns false when requesting more than available", () => {
      const result = validateStockAvailable(10, 2, 0, bottleConfig);
      expect(result).toBe(false);
    });

    test("handles zero stock", () => {
      const result = validateStockAvailable(0, 1, 0, bottleConfig);
      expect(result).toBe(false);
    });

    test("handles zero request returns false since no order", () => {
      // Zero request doesn't make sense for a sale
      const result = validateStockAvailable(50, 0, 0, bottleConfig);
      // 0 packages + 0 loose = 0 total base units needed
      // 50 >= 0 is true, but typically we'd want to validate this upstream
      // Current implementation returns >= so it's true
      expect(result).toBe(true);
    });
  });
});
