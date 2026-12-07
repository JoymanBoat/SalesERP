"use client";

import { useEffect, useState } from "react";

export function ThemeToggle() {
  const [dark, setDark] = useState(false);

  useEffect(() => {
    const saved = window.localStorage.getItem("omnipos-theme");
    const prefersDark = window.matchMedia("(prefers-color-scheme: dark)").matches;
    const enabled = saved ? saved === "dark" : prefersDark;
    document.documentElement.classList.toggle("dark-mode", enabled);
    setDark(enabled);
  }, []);

  function toggle() {
    const enabled = !dark;
    document.documentElement.classList.toggle("dark-mode", enabled);
    window.localStorage.setItem("omnipos-theme", enabled ? "dark" : "light");
    setDark(enabled);
  }

  return <button className="theme-toggle" type="button" onClick={toggle} aria-label={dark ? "Use light mode" : "Use dark mode"}>{dark ? "☀ Light" : "☾ Dark"}</button>;
}
