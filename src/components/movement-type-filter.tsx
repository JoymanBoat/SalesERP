"use client";

import { usePathname, useRouter, useSearchParams } from "next/navigation";
import type { InventoryMovementType } from "@prisma/client";

export function MovementTypeFilter({ value, types }: { value: InventoryMovementType | undefined; types: InventoryMovementType[] }) {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  return (
    <select
      id="movement-type"
      name="movementType"
      value={value ?? ""}
      aria-label="Filter movement type"
      onChange={(event) => {
        const params = new URLSearchParams(searchParams.toString());
        if (event.target.value) params.set("movementType", event.target.value);
        else params.delete("movementType");
        params.delete("movementPage");
        router.replace(`${pathname}?${params.toString()}#stock-movement-history`);
      }}
    >
      <option value="">All movement types</option>
      {types.map((type) => <option key={type} value={type}>{type.replaceAll("_", " ")}</option>)}
    </select>
  );
}
