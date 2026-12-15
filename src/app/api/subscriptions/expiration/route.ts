import { timingSafeEqual } from "node:crypto";
import { NextResponse } from "next/server";

import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";
export const maxDuration = 60;

function isAuthorized(request: Request) {
  const secret = process.env.SUBSCRIPTIONS_CRON_SECRET;
  const authorization = request.headers.get("authorization") ?? "";
  const token = authorization.startsWith("Bearer ") ? authorization.slice(7) : "";
  if (!secret) return false;
  const expected = Buffer.from(secret);
  const supplied = Buffer.from(token);
  if (expected.length < 32 || supplied.length !== expected.length) return false;
  return timingSafeEqual(supplied, expected);
}

export async function POST(request: Request) {
  if (!process.env.SUBSCRIPTIONS_CRON_SECRET || Buffer.byteLength(process.env.SUBSCRIPTIONS_CRON_SECRET) < 32) {
    return NextResponse.json(
      { error: "Subscription expiration check is not configured." },
      { status: 503, headers: { "Cache-Control": "no-store" } },
    );
  }
  if (!isAuthorized(request)) {
    return NextResponse.json(
      { error: "Unauthorized." },
      { status: 401, headers: { "Cache-Control": "no-store" } },
    );
  }

  try {
    const now = new Date();

    const result = await prisma.$transaction(async (transaction) => {
      const expiredSubscriptions = await transaction.organizationSubscription.findMany({
        where: {
          expiresAt: { lte: now },
          kind: { in: ["TRIAL", "PAID"] },
        },
        select: {
          organizationId: true,
          expiresAt: true,
          kind: true,
        },
        take: 100,
      });

      let disabledCount = 0;
      const auditErrors: string[] = [];

      for (const subscription of expiredSubscriptions) {
        try {
          await transaction.organizationSubscription.update({
            where: { organizationId: subscription.organizationId },
            data: {
              expiresAt: now,
            },
          });

          await transaction.platformAuditEvent.create({
            data: {
              actorId: "system",
              organizationId: subscription.organizationId,
              action: "subscription.expired_automatically",
              details: {
                kind: subscription.kind,
                expiredAt: now.toISOString(),
              },
            },
          });

          disabledCount++;
        } catch (error) {
          auditErrors.push(`Failed to disable subscription for ${subscription.organizationId}`);
          console.error(`Failed to disable subscription for ${subscription.organizationId}:`, error);
        }
      }

      return { disabled: disabledCount, total: expiredSubscriptions.length, errors: auditErrors.length };
    });

    return NextResponse.json(result, { headers: { "Cache-Control": "no-store" } });
  } catch (error) {
    console.error("Subscription expiration check failed:", error);
    return NextResponse.json(
      { error: "Subscription expiration check could not be completed." },
      { status: 500, headers: { "Cache-Control": "no-store" } },
    );
  }
}
