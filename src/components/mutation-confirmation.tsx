"use client";

import type { FormEvent, ReactNode } from "react";

export function MutationConfirmation({ children }: { children: ReactNode }) {
  function confirmSubmission(event: FormEvent<HTMLDivElement>) {
    if (!(event.target instanceof HTMLFormElement)) return;
    const form = event.target;
    if (form.dataset.confirmation === "skip" || form.getAttribute("method")?.toLowerCase() === "get") return;

    const submitter = (event.nativeEvent as SubmitEvent).submitter;
    const label = submitter instanceof HTMLElement ? submitter.textContent?.trim() : "";
    const message = form.dataset.confirmMessage
      ?? (label ? `Confirm "${label}"? This will save your changes.` : "Confirm saving these changes?");
    if (!window.confirm(message)) {
      event.preventDefault();
      event.stopPropagation();
    }
  }

  return <div onSubmitCapture={confirmSubmission} style={{ display: "contents" }}>{children}</div>;
}
