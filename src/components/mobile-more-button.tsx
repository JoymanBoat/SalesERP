"use client";

export function MobileMoreButton() {
  return (
    <button className="mobile-bottom-link mobile-more-button" type="button" onClick={() => {
      const menu = document.getElementById("mobile-more") as HTMLDetailsElement | null;
      if (menu) {
        menu.open = true;
        menu.scrollIntoView({ behavior: "smooth", block: "start" });
      }
    }}>
      <span aria-hidden="true">•••</span><small>More</small>
    </button>
  );
}
