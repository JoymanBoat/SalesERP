import type { Prisma } from "@prisma/client";

import type { CustomTaxHistoryEntry, TaxRateHistoryEntry } from "@/lib/tax";

export async function getTaxSchedule(client: Prisma.TransactionClient, organizationId: string): Promise<{
  history: TaxRateHistoryEntry[];
  custom: CustomTaxHistoryEntry[];
}> {
  const [history, custom] = await Promise.all([
    client.taxRateSetting.findMany({
      where: { organizationId },
      select: { component: true, rate: true, effectiveFrom: true },
    }),
    client.customTaxSetting.findMany({
      where: { organizationId },
      orderBy: [{ effectiveFrom: "asc" }, { id: "asc" }],
      select: { id: true, name: true, rate: true, effectiveFrom: true, endsBefore: true },
    }),
  ]);
  return {
    history: history.map((entry) => ({
      component: entry.component, rate: entry.rate.toFixed(2), effectiveFrom: entry.effectiveFrom.toISOString().slice(0, 10),
    })),
    custom: custom.map((entry) => ({
      id: entry.id, name: entry.name, rate: entry.rate.toFixed(2),
      effectiveFrom: entry.effectiveFrom.toISOString().slice(0, 10), endsBefore: entry.endsBefore?.toISOString().slice(0, 10) ?? null,
    })),
  };
}
