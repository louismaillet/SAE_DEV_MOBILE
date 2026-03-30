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
} from "lucide-vue-next";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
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
import FlightFormDialog from "@/components/flights/FlightFormDialog.vue";
import DeleteConfirmDialog from "@/components/DeleteConfirmDialog.vue";
import { useServerSort } from "@/composables/useServerSort";
import {
  useGetFlightListResource,
  usePostFlightListResource,
  usePutFlightResource,
  useDeleteFlightResource,
  getGetFlightListResourceQueryKey,
} from "@/api/endpoints/flights/flights";
import type { Flight } from "@/api/model";

const queryClient = useQueryClient();
const { sorting, sortParam, createSortableHeader } = useServerSort({
  flight: "number",
  departure: "departure_airport_id",
  arrival: "arrival_airport_id",
  departure_time: "departure_at",
  arrival_time: "scheduled_arrival_at",
});

const page = ref(1);
const perPage = ref(20);

const params = computed(() => ({
  page: page.value,
  per_page: perPage.value,
  ...(sortParam.value ? { sort: sortParam.value } : {}),
}));

const { data, isPending } = useGetFlightListResource(params);

const flights = computed(() => data.value?.data?.items ?? []);
const pagination = computed(() => data.value?.data?.pagination);
const pageCount = computed(() => pagination.value?.pages ?? 1);
const tableMinHeight = computed(() => `${perPage.value * 57}px`);

// Dialog state
const formOpen = ref(false);
const editingFlight = ref<Flight | null>(null);
const deleteOpen = ref(false);
const deletingFlight = ref<Flight | null>(null);

const createMutation = usePostFlightListResource();
const updateMutation = usePutFlightResource();
const deleteMutation = useDeleteFlightResource();

function openCreate() {
  editingFlight.value = null;
  formOpen.value = true;
}

function openEdit(flight: Flight) {
  editingFlight.value = flight;
  formOpen.value = true;
}

function openDelete(flight: Flight) {
  deletingFlight.value = flight;
  deleteOpen.value = true;
}

function formatDate(iso: string) {
  if (!iso) return "-";
  return new Date(iso).toLocaleString();
}

async function handleSubmit(formData: {
  airline_id: number;
  number: string;
  departure_at: string;
  departure_airport_id: number;
  departure_terminal: string;
  arrival_airport_id: number;
  arrival_terminal: string;
  scheduled_arrival_at: string;
}) {
  try {
    if (editingFlight.value) {
      await updateMutation.mutateAsync({
        airlineId: editingFlight.value.airline_id,
        number: editingFlight.value.number,
        departureAt: editingFlight.value.departure_at,
        data: formData,
      });
      toast.success("Vol mis à jour avec succès");
    } else {
      await createMutation.mutateAsync({ data: formData });
      toast.success("Vol créé avec succès");
    }
    formOpen.value = false;
    queryClient.invalidateQueries({
      queryKey: getGetFlightListResourceQueryKey(),
    });
  } catch (e: unknown) {
    toast.error(e instanceof Error ? e.message : "Une erreur est survenue");
  }
}

async function handleDelete() {
  if (!deletingFlight.value) return;
  try {
    await deleteMutation.mutateAsync({
      airlineId: deletingFlight.value.airline_id,
      number: deletingFlight.value.number,
      departureAt: deletingFlight.value.departure_at,
    });
    toast.success("Vol supprimé avec succès");
    deleteOpen.value = false;
    queryClient.invalidateQueries({
      queryKey: getGetFlightListResourceQueryKey(),
    });
  } catch (e: unknown) {
    toast.error(e instanceof Error ? e.message : "Une erreur est survenue");
  }
}

const columns: ColumnDef<Flight>[] = [
  {
    id: "flight",
    header: createSortableHeader("Vol", "flight"),
    cell: ({ row }) => {
      const flight = row.original;
      const airlineIcao =
        flight.departure_airport?.iata ?? `#${flight.departure_airport_id}`;
      return h("div", { class: "flex items-center gap-2" }, [
        h(Badge, { variant: "outline" }, () => airlineIcao),
        h("span", { class: "text-muted-foreground" }, flight.number),
      ]);
    },
    enableHiding: false,
  },
  {
    id: "departure",
    header: createSortableHeader("Départ", "departure"),
    cell: ({ row }) => {
      const flight = row.original;
      return h("div", {}, [
        h(
          "p",
          { class: "font-medium" },
          flight.departure_airport?.name ??
            `Aéroport n°${flight.departure_airport_id}`,
        ),
        h(
          "p",
          { class: "text-sm text-muted-foreground" },
          `Terminal ${flight.departure_terminal}`,
        ),
      ]);
    },
  },
  {
    id: "arrival",
    header: createSortableHeader("Arrivée", "arrival"),
    cell: ({ row }) => {
      const flight = row.original;
      return h("div", {}, [
        h(
          "p",
          { class: "font-medium" },
          flight.arrival_airport?.name ??
            `Aéroport n°${flight.arrival_airport_id}`,
        ),
        h(
          "p",
          { class: "text-sm text-muted-foreground" },
          `Terminal ${flight.arrival_terminal}`,
        ),
      ]);
    },
  },
  {
    id: "departure_time",
    header: createSortableHeader("Heure de départ", "departure_time"),
    cell: ({ row }) =>
      h("span", { class: "text-sm" }, formatDate(row.original.departure_at)),
  },
  {
    id: "arrival_time",
    header: createSortableHeader("Heure d’arrivée", "arrival_time"),
    cell: ({ row }) =>
      h(
        "span",
        { class: "text-sm" },
        formatDate(row.original.scheduled_arrival_at),
      ),
  },
  {
    id: "actions",
    enableSorting: false,
    cell: ({ row }) => {
      const flight = row.original;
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
                      { onClick: () => openEdit(flight) },
                      () => "Modifier",
                    ),
                    h(DropdownMenuSeparator),
                    h(
                      DropdownMenuItem,
                      {
                        class: "text-destructive",
                        onClick: () => openDelete(flight),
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
    return flights.value;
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
      <div />
      <div class="flex items-center gap-2">
        <Button variant="outline" size="sm" @click="openCreate">
          <Plus />
          <span class="hidden lg:inline">Ajouter un vol</span>
        </Button>
      </div>
    </div>

    <div class="relative flex flex-col gap-4 overflow-auto px-4 lg:px-6">
      <div class="overflow-hidden rounded-lg border">
        <Table>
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
            <template v-else-if="table.getRowModel().rows.length">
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
            <template v-else>
              <TableRow>
                <TableCell
                  :col-span="columns.length"
                  class="text-center"
                  :style="{ height: tableMinHeight }"
                >
                  Aucun résultat.
                </TableCell>
              </TableRow>
            </template>
          </TableBody>
        </Table>
      </div>

      <!-- Pagination -->
      <div class="flex items-center justify-between px-4">
        <div class="text-muted-foreground hidden flex-1 text-sm lg:flex">
          {{ pagination?.total ?? 0 }} vol(s) au total.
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
    <FlightFormDialog
      :open="formOpen"
      :flight="editingFlight"
      :loading="
        createMutation.isPending.value || updateMutation.isPending.value
      "
      @update:open="formOpen = $event"
      @submit="handleSubmit"
    />
    <DeleteConfirmDialog
      :open="deleteOpen"
      title="Supprimer le vol"
      description="Voulez-vous vraiment supprimer ce vol ? Cette action est irréversible."
      :loading="deleteMutation.isPending.value"
      @update:open="deleteOpen = $event"
      @confirm="handleDelete"
    />
  </div>
</template>
