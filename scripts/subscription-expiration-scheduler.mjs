import { timingSafeEqual } from "node:crypto";
import { setTimeout as sleep } from "node:timers/promises";

const secret = process.env.SUBSCRIPTIONS_CRON_SECRET;
if (!secret || Buffer.byteLength(secret) < 32) {
  throw new Error("SUBSCRIPTIONS_CRON_SECRET must be at least 32 bytes.");
}

const base = "http://app:3000";

async function runSubscriptionExpirationCheck() {
  try {
    const response = await fetch(`${base}/api/subscriptions/expiration`, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${secret}`,
        "Content-Type": "application/json",
      },
    });

    if (!response.ok) {
      const text = await response.text();
      throw new Error(`HTTP ${response.status}: ${text}`);
    }

    const result = await response.json();
    return result;
  } catch (error) {
    console.error("Subscription expiration check failed:", error);
    throw error;
  }
}

for (;;) {
  try {
    const result = await runSubscriptionExpirationCheck();
    if (result.disabled || result.error) {
      console.log(`Subscriptions: disabled=${result.disabled ?? 0}, errors=${result.errors ?? 0}.`);
    }
  } catch (error) {
    console.error("Subscription scheduler failed; it will retry.", error);
  }
  await sleep(Math.max(1000, 60_000 - (Date.now() % 60_000)));
}

