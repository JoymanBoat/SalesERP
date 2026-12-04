"use client";

import { useEffect, useRef, useState } from "react";

type PackagingValues = {
  baseUnitName?: string;
  packageUnitName?: string | null;
  unitsPerPackage?: number;
  sellMode?: "UNIT_ONLY" | "PACKAGE_ONLY" | "BOTH";
  pricingTiers?: Array<{ minPackages: number; pricePerPackage: string }>;
};

type TierInput = { minPackages: string; pricePerPackage: string };

export function ProductPackagingFields({ initial }: { initial?: PackagingValues }) {
  const fieldRef = useRef<HTMLInputElement>(null);
  const [tiers, setTiers] = useState<TierInput[]>(
    (initial?.pricingTiers ?? []).map((tier) => ({
      minPackages: String(tier.minPackages),
      pricePerPackage: tier.pricePerPackage,
    })),
  );

  useEffect(() => {
    const form = fieldRef.current?.form;
    if (!form) return;
    const resetTiers = () => setTiers([]);
    form.addEventListener("reset", resetTiers);
    return () => form.removeEventListener("reset", resetTiers);
  }, []);

  return (
    <>
      <div className="form-grid">
        <label>Base unit<input name="baseUnitName" required maxLength={40} defaultValue={initial?.baseUnitName ?? "unit"} placeholder="bottle, piece, sachet" /></label>
        <label>Package unit <span className="optional-label">Optional</span><input name="packageUnitName" maxLength={40} defaultValue={initial?.packageUnitName ?? ""} placeholder="crate, carton, box, pack" /></label>
        <label>Units per package<input name="unitsPerPackage" type="number" min="1" max="1000000" step="1" defaultValue={initial?.unitsPerPackage ?? 1} required /></label>
        <label>Sell mode<select name="sellMode" defaultValue={initial?.sellMode ?? "UNIT_ONLY"}>
          <option value="UNIT_ONLY">Base units only</option>
          <option value="PACKAGE_ONLY">Packages only</option>
          <option value="BOTH">Packages and base units</option>
        </select></label>
      </div>
      <fieldset className="product-pricing-tiers">
        <legend>Volume package prices <span className="optional-label">Optional · package quantity thresholds</span></legend>
        <input
          ref={fieldRef}
          type="hidden"
          name="pricingTiers"
          value={JSON.stringify(tiers.map((tier) => ({
            minPackages: Number(tier.minPackages),
            pricePerPackage: tier.pricePerPackage,
          })))}
        />
        {tiers.map((tier, index) => (
          <div className="form-grid" key={index}>
            <label>From packages<input
              type="number"
              min="1"
              max="1000000"
              step="1"
              value={tier.minPackages}
              onChange={(event) => setTiers((current) => current.map((item, itemIndex) =>
                itemIndex === index ? { ...item, minPackages: event.target.value } : item))}
            /></label>
            <label>Price per package · GHS<input
              type="number"
              min="0.01"
              max="9999999999.99"
              step="0.01"
              value={tier.pricePerPackage}
              onChange={(event) => setTiers((current) => current.map((item, itemIndex) =>
                itemIndex === index ? { ...item, pricePerPackage: event.target.value } : item))}
            /></label>
            <button className="button-quiet" type="button" onClick={() => setTiers((current) => current.filter((_, itemIndex) => itemIndex !== index))}>
              Remove tier
            </button>
          </div>
        ))}
        <button className="button-quiet" type="button" onClick={() => setTiers((current) => [...current, { minPackages: "", pricePerPackage: "" }])}>
          Add package price tier
        </button>
      </fieldset>
      <p className="table-secondary">Stock and checkout quantities are stored in base units. Tier prices apply to each full package at the selected volume threshold; loose units use the selling price above.</p>
    </>
  );
}
