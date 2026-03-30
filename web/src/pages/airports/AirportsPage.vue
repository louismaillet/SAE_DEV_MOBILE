<script setup lang="ts">
import { ref, computed, h, watch } from "vue";
import type { ColumnDef } from "@tanstack/vue-table";
import { FlexRender, getCoreRowModel, useVueTable } from "@tanstack/vue-table";
import { useQueryClient } from "@tanstack/vue-query";
import { toast } from "vue-sonner";
import {
  ChevronLeft,
  ChevronRight,
  ChevronsLeft,
  ChevronsRight,
  EllipsisVertical,
  Plus,
  Search,
  SearchX,
} from "lucide-vue-next";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Skeleton } from "@/components/ui/skeleton";
import AirportFormDialog from "@/components/airports/AirportFormDialog.vue";
import DeleteConfirmDialog from "@/components/DeleteConfirmDialog.vue";
import { useServerSort } from "@/composables/useServerSort";
import {
  useGetAirportListResource,
  usePostAirportListResource,
  usePutAirportResource,
  useDeleteAirportResource,
  getGetAirportListResourceQueryKey,
} from "@/api/endpoints/airports/airports";
import type { Airport } from "@/api/model";

const queryClient = useQueryClient();
const { sorting, sortParam, createSortableHeader } = useServerSort({
  id: "id",
  name: "name",
  iata: "iata",
  city: "city",
  country: "country",
  latitude: "latitude",
  longitude: "longitude",
});

const page = ref(1);
const perPage = ref(20);
const search = ref("");

const params = computed(() => ({
  page: page.value,
  per_page: perPage.value,
  ...(search.value ? { search: search.value } : {}),
  ...(sortParam.value ? { sort: sortParam.value } : {}),
}));

const { data, isPending } = useGetAirportListResource(params);

const airports = computed(() => data.value?.data?.items ?? []);
const pagination = computed(() => data.value?.data?.pagination);
const pageCount = computed(() => pagination.value?.pages ?? 1);
const tableMinHeight = computed(() => `${perPage.value * 57}px`);

// Dialog state
const formOpen = ref(false);
const editingAirport = ref<Airport | null>(null);
const deleteOpen = ref(false);
const deletingAirport = ref<Airport | null>(null);

const createMutation = usePostAirportListResource();
const updateMutation = usePutAirportResource();
const deleteMutation = useDeleteAirportResource();

function openCreate() {
  editingAirport.value = null;
  formOpen.value = true;
}

function openEdit(airport: Airport) {
  editingAirport.value = airport;
  formOpen.value = true;
}

function openDelete(airport: Airport) {
  deletingAirport.value = airport;
  deleteOpen.value = true;
}

async function handleSubmit(formData: {
  name: string;
  city: string;
  country: string;
  iata: string;
  latitude: number;
  longitude: number;
}) {
  try {
    if (editingAirport.value?.id) {
      await updateMutation.mutateAsync({
        airportId: editingAirport.value.id,
        data: formData,
      });
      toast.success("Aéroport mis à jour avec succès");
    } else {
      await createMutation.mutateAsync({ data: formData });
      toast.success("Aéroport créé avec succès");
    }
    formOpen.value = false;
    queryClient.invalidateQueries({
      queryKey: getGetAirportListResourceQueryKey(),
    });
  } catch (e: unknown) {
    toast.error(e instanceof Error ? e.message : "Une erreur est survenue");
  }
}

async function handleDelete() {
  if (!deletingAirport.value?.id) return;
  try {
    await deleteMutation.mutateAsync({ airportId: deletingAirport.value.id });
    toast.success("Aéroport supprimé avec succès");
    deleteOpen.value = false;
    queryClient.invalidateQueries({
      queryKey: getGetAirportListResourceQueryKey(),
    });
  } catch (e: unknown) {
    toast.error(e instanceof Error ? e.message : "Une erreur est survenue");
  }
}

const columns: ColumnDef<Airport>[] = [
  {
    accessorKey: "id",
    header: createSortableHeader("ID", "id"),
    cell: ({ row }) =>
      h("span", { class: "font-medium" }, String(row.getValue("id"))),
    enableHiding: false,
  },
  {
    accessorKey: "name",
    header: createSortableHeader("Nom", "name"),
    cell: ({ row }) => h("span", {}, String(row.getValue("name"))),
    enableHiding: false,
  },
  {
    accessorKey: "iata",
    header: createSortableHeader("IATA", "iata"),
    cell: ({ row }) =>
      h(Badge, { variant: "outline" }, () => String(row.getValue("iata"))),
  },
  {
    accessorKey: "city",
    header: createSortableHeader("Ville", "city"),
    cell: ({ row }) => h("span", {}, String(row.getValue("city"))),
  },
  {
    accessorKey: "country",
    header: createSortableHeader("Pays", "country"),
    cell: ({ row }) => h("span", {}, String(row.getValue("country"))),
  },
  {
    accessorKey: "latitude",
    header: createSortableHeader("Latitude", "latitude"),
    cell: ({ row }) =>
      h(
        "span",
        { class: "font-mono text-xs" },
        String(Number(row.getValue("latitude")).toFixed(4)),
      ),
  },
  {
    accessorKey: "longitude",
    header: createSortableHeader("Longitude", "longitude"),
    cell: ({ row }) =>
      h(
        "span",
        { class: "font-mono text-xs" },
        String(Number(row.getValue("longitude")).toFixed(4)),
      ),
  },
  {
    id: "actions",
    enableSorting: false,
    cell: ({ row }) => {
      const airport = row.original;
      return h("div", { class: "flex justify-end pr-1" }, [
        h(
          DropdownMenu,
          {},
          {
            default: () => [
              h(
                DropdownMenuTrigger,
                { asChild: true },
                {
                  default: () =>
                    h(
                      Button,
                      {
                        variant: "ghost",
                        class: "h-8 w-8 p-0",
                      },
                      {
                        default: () => [
                          h("span", { class: "sr-only" }, "Ouvrir le menu"),
                          h(EllipsisVertical, { class: "h-4 w-4" }),
                        ],
                      },
                    ),
                },
              ),
              h(
                DropdownMenuContent,
                { align: "end" },
                {
                  default: () => [
                    h(
                      DropdownMenuItem,
                      { onClick: () => openEdit(airport) },
                      () => "Modifier",
                    ),
                    h(DropdownMenuSeparator),
                    h(
                      DropdownMenuItem,
                      {
                        class: "text-destructive",
                        onClick: () => openDelete(airport),
                      },
                      () => "Supprimer",
                    ),
                  ],
                },
              ),
            ],
          },
        ),
      ]);
    },
  },
];

const table = useVueTable({
  get data() {
    return airports.value;
  },
  columns,
  getCoreRowModel: getCoreRowModel(),
  manualPagination: true,
  manualSorting: true,
  get pageCount() {
    return pageCount.value;
  },
  state: {
    get sorting() {
      return sorting.value;
    },
    get pagination() {
      return { pageIndex: page.value - 1, pageSize: perPage.value };
    },
  },
});

watch(perPage, () => {
  page.value = 1;
});

watch(sorting, () => {
  page.value = 1;
});
</script>

<template>
  <div class="flex w-full flex-col justify-start gap-6">
    <div class="flex items-center justify-between px-4 lg:px-6">
      <div class="relative">
        <Search
          class="absolute left-2.5 top-2.5 size-4 text-muted-foreground"
        />
        <Input
          v-model="search"
          placeholder="Rechercher des aéroports..."
          class="pl-8 w-[250px]"
          @input="page = 1"
        />
      </div>
      <div class="flex items-center gap-2">
        <Button variant="outline" size="sm" @click="openCreate">
          <Plus />
          <span class="hidden lg:inline">Ajouter un aéroport</span>
        </Button>
      </div>
    </div>

    <div class="relative flex flex-col gap-4 overflow-auto px-4 lg:px-6">
      <div class="overflow-hidden rounded-lg border">
        <Table v-if="isPending || table.getRowModel().rows.length">
          <TableHeader class="bg-muted sticky top-0 z-10">
            <TableRow
              v-for="headerGroup in table.getHeaderGroups()"
              :key="headerGroup.id"
            >
              <TableHead
                v-for="header in headerGroup.headers"
                :key="header.id"
                :col-span="header.colSpan"
              >
                <FlexRender
                  v-if="!header.isPlaceholder"
                  :render="header.column.columnDef.header"
                  :props="header.getContext()"
                />
              </TableHead>
            </TableRow>
          </TableHeader>
          <TableBody :style="{ minHeight: tableMinHeight }">
            <template v-if="isPending">
              <TableRow
                v-for="n in perPage"
                :key="`skeleton-${n}`"
                class="h-14"
              >
                <TableCell v-for="cell in columns.length" :key="cell">
                  <Skeleton class="h-5 w-full" />
                </TableCell>
              </TableRow>
            </template>
            <template v-else>
              <TableRow
                v-for="row in table.getRowModel().rows"
                :key="row.id"
                class="h-14"
              >
                <TableCell v-for="cell in row.getVisibleCells()" :key="cell.id">
                  <FlexRender
                    :render="cell.column.columnDef.cell"
                    :props="cell.getContext()"
                  />
                </TableCell>
              </TableRow>
            </template>
          </TableBody>
        </Table>
        <div
          v-else
          class="text-muted-foreground flex min-h-56 flex-col items-center justify-center gap-3 px-6 text-center"
        >
          <SearchX class="size-8" />
          <p>Aucun aéroport trouvé.</p>
        </div>
      </div>

      <!-- Pagination -->
      <div class="flex items-center justify-between px-4">
        <div class="text-muted-foreground hidden flex-1 text-sm lg:flex">
          {{ pagination?.total ?? 0 }} aéroport(s) au total.
        </div>
        <div class="flex w-full items-center gap-8 lg:w-fit">
          <div class="hidden items-center gap-2 lg:flex">
            <Label for="rows-per-page" class="text-sm font-medium"
              >Lignes par page</Label
            >
            <Select
              :model-value="String(perPage)"
              @update:model-value="
                (v) => {
                  if (v != null) perPage = Number(v);
                }
              "
            >
              <SelectTrigger id="rows-per-page" size="sm" class="w-20">
                <SelectValue :placeholder="String(perPage)" />
              </SelectTrigger>
              <SelectContent side="top">
                <SelectItem
                  v-for="size in [10, 20, 30, 50]"
                  :key="size"
                  :value="String(size)"
                >
                  {{ size }}
                </SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div
            class="flex w-fit items-center justify-center text-sm font-medium"
          >
            Page {{ page }} sur {{ pageCount }}
          </div>
          <div class="ml-auto flex items-center gap-2 lg:ml-0">
            <Button
              variant="outline"
              class="hidden h-8 w-8 p-0 lg:flex"
              :disabled="page <= 1"
              @click="page = 1"
            >
              <span class="sr-only">Aller à la première page</span>
              <ChevronsLeft />
            </Button>
            <Button
              variant="outline"
              class="size-8"
              size="icon"
              :disabled="page <= 1"
              @click="page = page - 1"
            >
              <span class="sr-only">Aller à la page précédente</span>
              <ChevronLeft />
            </Button>
            <Button
              variant="outline"
              class="size-8"
              size="icon"
              :disabled="page >= pageCount"
              @click="page = page + 1"
            >
              <span class="sr-only">Aller à la page suivante</span>
              <ChevronRight />
            </Button>
            <Button
              variant="outline"
              class="hidden size-8 lg:flex"
              size="icon"
              :disabled="page >= pageCount"
              @click="page = pageCount"
            >
              <span class="sr-only">Aller à la dernière page</span>
              <ChevronsRight />
            </Button>
          </div>
        </div>
      </div>
    </div>

    <!-- Dialogs -->
    <AirportFormDialog
      :open="formOpen"
      :airport="editingAirport"
      :loading="
        createMutation.isPending.value || updateMutation.isPending.value
      "
      @update:open="formOpen = $event"
      @submit="handleSubmit"
    />
    <DeleteConfirmDialog
      :open="deleteOpen"
      title="Supprimer l'aéroport"
      description="Voulez-vous vraiment supprimer cet aéroport ? Cette action est irréversible."
      :loading="deleteMutation.isPending.value"
      @update:open="deleteOpen = $event"
      @confirm="handleDelete"
    />
  </div>
</template>
