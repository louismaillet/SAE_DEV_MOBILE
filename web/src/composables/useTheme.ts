import { computed, ref, watch } from "vue";

type Theme = "light" | "dark";

const STORAGE_KEY = "theme";
const theme = ref<Theme>("light");
let initialized = false;

function applyTheme(value: Theme) {
  if (typeof document === "undefined") return;
  document.documentElement.classList.toggle("dark", value === "dark");
}

function getSystemTheme(): Theme {
  if (typeof window === "undefined") return "light";
  return window.matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light";
}

export function useTheme() {
  if (!initialized) {
    const saved =
      typeof window !== "undefined"
        ? window.localStorage.getItem(STORAGE_KEY)
        : null;

    theme.value =
      saved === "dark" || saved === "light" ? saved : getSystemTheme();
    applyTheme(theme.value);

    watch(
      theme,
      (value) => {
        if (typeof window !== "undefined") {
          window.localStorage.setItem(STORAGE_KEY, value);
        }
        applyTheme(value);
      },
      { immediate: true },
    );

    initialized = true;
  }

  const isDark = computed(() => theme.value === "dark");

  function toggleTheme() {
    theme.value = theme.value === "dark" ? "light" : "dark";
  }

  return {
    theme,
    isDark,
    toggleTheme,
  };
}
