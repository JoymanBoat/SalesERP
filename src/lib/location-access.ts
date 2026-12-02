import { MembershipRole, type Prisma } from "@prisma/client";

export async function getCurrentLocationAccess(
  transaction: Prisma.TransactionClient,
  organizationId: string,
  userId: string,
  storeId: string,
) {
  const [member, store] = await Promise.all([
    transaction.organizationMembership.findFirst({
      where: { organizationId, userId },
      select: {
        role: true,
        storeAssignments: { where: { storeId }, select: { storeId: true } },
      },
    }),
    transaction.store.findFirst({
      where: { id: storeId, organizationId, active: true },
      select: { id: true, name: true, type: true },
    }),
  ]);
  if (!member || !store || (member.role !== MembershipRole.OWNER && member.storeAssignments.length === 0)) {
    return null;
  }
  return { member, store };
}
