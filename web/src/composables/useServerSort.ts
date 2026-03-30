import { computed, h, ref } from "vue";
import type { SortingState } from "@tanstack/vue-table";
import { ChevronDown, ChevronUp, ChevronsUpDown } from "lucide-vue-next";
import { Button } from "@/components/ui/button";

type SortFieldMap = Record<string, string>;

export function useServerSort(sortFieldMap: SortFieldMap = {}) {
  const sorting = ref<SortingState>([]);

  const sortParam = computed(() => {
    const current = sorting.value[0];

    if (!current) return undefined;

    const field = sortFieldMap[current.id] ?? current.id;
    return current.desc ? `-${field}` : field;
  });

  function toggleSort(columnId: string) {
    const current = sorting.value[0];

    if (current?.id !== columnId) {
      sorting.value = [{ id: columnId, desc: false }];
      return;
    }

    if (!current.desc) {
      sorting.value = [{ id: columnId, desc: true }];
      return;
    }

    sorting.value = [];
  }

  function getSortDirection(columnId: string) {
    const current = sorting.value[0];

    if (current?.id !== columnId) return "none";

    return current.desc ? "desc" : "asc";
  }

  function createSortableHeader(label: string, columnId: string) {
    return () => {
      const direction = getSortDirection(columnId);
      const Icon =
        direction === "asc"
          ? ChevronUp
          : direction === "desc"
            ? ChevronDown
            : ChevronsUpDown;

      return h(
        Button,
        {
          type: "button",
          variant: "ghost",
          size: "sm",
          class:
            "h-8 w-full justify-start gap-1 px-0 has-[>svg]:px-0 text-left font-medium hover:bg-transparent",
          onClick: () => toggleSort(columnId),
          "aria-sort":
            direction === "asc"
              ? "ascending"
              : direction === "desc"
                ? "descending"
                : "none",
        },
        {
          default: () => [
            h("span", label),
            h(Icon, { class: "size-4 shrink-0" }),
          ],
        },
      );
    };
  }

  return {
    sorting,
    sortParam,
    toggleSort,
    getSortDirection,
    createSortableHeader,
  };
}
