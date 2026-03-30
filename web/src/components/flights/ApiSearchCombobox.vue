<script setup lang="ts">
import type { MaybeRef, Ref } from "vue";
import { computed, onBeforeUnmount, ref, watch } from "vue";
import { Check, ChevronsUpDown } from "lucide-vue-next";
import { Button } from "@/components/ui/button";
import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
} from "@/components/ui/command";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { cn } from "@/lib/utils";

type SearchableItem = {
  id: number | string;
};

type ListParams = {
  page: number;
  per_page: number;
  search?: string;
};

type ListHook = (
  params: MaybeRef<ListParams>,
  options: { query: { enabled: MaybeRef<boolean> } },
) => {
  data: Ref<{ data?: { items?: SearchableItem[] } } | undefined>;
  isPending: Ref<boolean>;
};

type DetailHook = (
  id: MaybeRef<number>,
  options: { query: { enabled: MaybeRef<boolean> } },
) => {
  data: Ref<{ data?: SearchableItem } | undefined>;
};

const props = withDefaults(
  defineProps<{
    modelValue: string;
    dialogOpen: boolean;
    selectionPlaceholder: string;
    searchPlaceholder: string;
    emptyText: string;
    loadingText: string;
    debounceMs?: number;
    perPage?: number;
    listHook: ListHook;
    detailHook: DetailHook;
    itemLabel: (item: any) => string;
    itemValue: (item: any) => string;
    itemSearchValue?: (item: any) => string;
  }>(),
  {
    debounceMs: 300,
    perPage: 20,
    itemSearchValue: undefined,
  },
);

const emit = defineEmits<{
  "update:modelValue": [value: string];
}>();

const open = ref(false);
const search = ref("");
const debouncedSearch = ref("");

let searchTimeout: ReturnType<typeof setTimeout> | undefined;

const params = computed(() => ({
  page: 1,
  per_page: props.perPage,
  ...(debouncedSearch.value.trim()
    ? { search: debouncedSearch.value.trim() }
    : {}),
}));

const { data: listData, isPending } = props.listHook(params, {
  query: {
    enabled: computed(() => props.dialogOpen && open.value),
  },
});

const selectedId = computed(() =>
  props.modelValue ? Number(props.modelValue) : 0,
);

const { data: selectedData } = props.detailHook(selectedId, {
  query: {
    enabled: computed(() => !!props.modelValue),
  },
});

const items = computed(() => listData.value?.data?.items ?? []);

const selectedItem = computed(() => {
  return (
    items.value.find((item) => String(item.id) === props.modelValue) ??
    selectedData.value?.data
  );
});

function resetSearch() {
  search.value = "";
  debouncedSearch.value = "";

  if (searchTimeout) {
    clearTimeout(searchTimeout);
    searchTimeout = undefined;
  }
}

function onSearchInput(event: Event) {
  search.value = (event.target as HTMLInputElement | null)?.value ?? "";
}

function handleSelect(item: SearchableItem) {
  emit("update:modelValue", String(item.id));
  open.value = false;
}

function getItemSearchValue(item: SearchableItem) {
  return props.itemSearchValue?.(item) ?? props.itemLabel(item);
}

watch(search, (value) => {
  if (searchTimeout) clearTimeout(searchTimeout);

  if (props.debounceMs <= 0) {
    debouncedSearch.value = value;
    return;
  }

  searchTimeout = setTimeout(() => {
    debouncedSearch.value = value;
  }, props.debounceMs);
});

watch(open, (isOpen) => {
  if (!isOpen) resetSearch();
});

watch(
  () => props.dialogOpen,
  (isDialogOpen) => {
    if (!isDialogOpen) {
      open.value = false;
      resetSearch();
    }
  },
);

onBeforeUnmount(() => {
  if (searchTimeout) clearTimeout(searchTimeout);
});
</script>

<template>
  <Popover v-model:open="open">
    <PopoverTrigger as-child>
      <Button
        variant="outline"
        role="combobox"
        :aria-expanded="open"
        class="w-full justify-between overflow-hidden font-normal"
      >
        <span class="min-w-0 truncate text-left">
          {{
            selectedItem ? itemLabel(selectedItem) : selectionPlaceholder
          }}
        </span>
        <ChevronsUpDown class="ml-2 size-4 shrink-0 opacity-50" />
      </Button>
    </PopoverTrigger>
    <PopoverContent
      class="w-[var(--reka-popover-trigger-width)] p-0"
      align="start"
    >
      <Command>
        <CommandInput
          :placeholder="searchPlaceholder"
          @input="onSearchInput"
        />
        <CommandList>
          <CommandEmpty>
            {{ isPending ? loadingText : emptyText }}
          </CommandEmpty>
          <CommandGroup>
            <CommandItem
              v-for="item in items"
              :key="item.id"
              :value="getItemSearchValue(item)"
              @select="handleSelect(item)"
            >
              <Check
                :class="
                  cn(
                    'mr-2 size-4',
                    modelValue === String(item.id) ? 'opacity-100' : 'opacity-0',
                  )
                "
              />
              <span class="min-w-0 truncate">{{ itemValue(item) }}</span>
            </CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>
    </PopoverContent>
  </Popover>
</template>
