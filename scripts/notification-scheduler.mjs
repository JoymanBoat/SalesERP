import { setTimeout as sleep } from "node:timers/promises";

import { runScheduledNotifications } from "./local-notifications-client.mjs";

const secret = process.env.NOTIFICATIONS_CRON_SECRET;
if (!secret || Buffer.byteLength(secret) < 32) throw new Error("NOTIFICATIONS_CRON_SECRET must be at least 32 bytes.");
const base = "http://app:3000";

for (;;) {
  try {
    const result = await runScheduledNotifications(base, secret);
    if (result.created || result.sent) console.log(`Notifications: created=${result.created}, sent=${result.sent}.`);
  } catch (error) {
    console.error("Notification scheduler failed; it will retry.", error);
  }
  await sleep(Math.max(1000, 60_000 - (Date.now() % 60_000)));
}
