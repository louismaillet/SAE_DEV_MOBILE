<script setup lang="ts">
import { computed, reactive, ref, watch } from "vue";
import { Check, ChevronsUpDown } from "lucide-vue-next";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
} from "@/components/ui/command";
import {
  useGetAirlineListResource,
  useGetAirlineResource,
} from "@/api/endpoints/airlines/airlines";
import {
  useGetAirportListResource,
  useGetAirportResource,
} from "@/api/endpoints/airports/airports";
import type { Airline, Airport, Flight } from "@/api/model";
import { cn } from "@/lib/utils";

const props = defineProps<{
  open: boolean;
  flight?: Flight | null;
  loading?: boolean;
}>();

const emit = defineEmits<{
  "update:open": [value: boolean];
  submit: [
    data: {
      airline_id: number;
      number: string;
      departure_at: string;
      departure_airport_id: number;
      departure_terminal: string;
      arrival_airport_id: number;
      arrival_terminal: string;
      scheduled_arrival_at: string;
    },
  ];
}>();

const form = reactive({
  airline_id: "",
  number: "",
  departure_at: "",
  departure_airport_id: "",
  departure_terminal: "",
  arrival_airport_id: "",
  arrival_terminal: "",
  scheduled_arrival_at: "",
});

const airlineOpen = ref(false);
const departureAirportOpen = ref(false);
const arrivalAirportOpen = ref(false);

const airlineSearch = ref("");
const departureAirportSearch = ref("");
const arrivalAirportSearch = ref("");

const airlineParams = computed(() => ({
  page: 1,
  per_page: 20,
  ...(airlineSearch.value.trim() ? { search: airlineSearch.value.trim() } : {}),
}));

const departureAirportParams = computed(() => ({
  page: 1,
  per_page: 20,
  ...(departureAirportSearch.value.trim()
    ? { search: departureAirportSearch.value.trim() }
    : {}),
}));

const arrivalAirportParams = computed(() => ({
  page: 1,
  per_page: 20,
  ...(arrivalAirportSearch.value.trim()
    ? { search: arrivalAirportSearch.value.trim() }
    : {}),
}));

const { data: airlinesData, isPending: isAirlinesLoading } =
  useGetAirlineListResource(airlineParams, {
    query: {
      enabled: computed(() => props.open && airlineOpen.value),
    },
  });

const { data: departureAirportsData, isPending: isDepartureAirportsLoading } =
  useGetAirportListResource(departureAirportParams, {
    query: {
      enabled: computed(() => props.open && departureAirportOpen.value),
    },
  });

const { data: arrivalAirportsData, isPending: isArrivalAirportsLoading } =
  useGetAirportListResource(arrivalAirportParams, {
    query: {
      enabled: computed(() => props.open && arrivalAirportOpen.value),
    },
  });

const selectedAirlineId = computed(() =>
  form.airline_id ? Number(form.airline_id) : 0,
);
const selectedDepartureAirportId = computed(() =>
  form.departure_airport_id ? Number(form.departure_airport_id) : 0,
);
const selectedArrivalAirportId = computed(() =>
  form.arrival_airport_id ? Number(form.arrival_airport_id) : 0,
);

const { data: selectedAirlineData } = useGetAirlineResource(selectedAirlineId, {
  query: {
    enabled: computed(() => !!form.airline_id),
  },
});

const { data: selectedDepartureAirportData } = useGetAirportResource(
  selectedDepartureAirportId,
  {
    query: {
      enabled: computed(() => !!form.departure_airport_id),
    },
  },
);

const { data: selectedArrivalAirportData } = useGetAirportResource(
  selectedArrivalAirportId,
  {
    query: {
      enabled: computed(() => !!form.arrival_airport_id),
    },
  },
);

const airlines = computed(() => airlinesData.value?.data?.items ?? []);
const departureAirports = computed(
  () => departureAirportsData.value?.data?.items ?? [],
);
const arrivalAirports = computed(
  () => arrivalAirportsData.value?.data?.items ?? [],
);

const selectedAirline = computed<Airline | undefined>(() => {
  return (
    airlines.value.find((item) => String(item.id) === form.airline_id) ??
    selectedAirlineData.value?.data
  );
});

const selectedDepartureAirport = computed<Airport | undefined>(() => {
  return (
    departureAirports.value.find(
      (item) => String(item.id) === form.departure_airport_id,
    ) ?? selectedDepartureAirportData.value?.data
  );
});

const selectedArrivalAirport = computed<Airport | undefined>(() => {
  return (
    arrivalAirports.value.find(
      (item) => String(item.id) === form.arrival_airport_id,
    ) ?? selectedArrivalAirportData.value?.data
  );
});

function toLocalDatetime(iso: string): string {
  if (!iso) return "";
  const d = new Date(iso);
  const pad = (n: number) => n.toString().padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

function onSearchInput(
  target: "airline" | "departure" | "arrival",
  event: Event,
) {
  const value = (event.target as HTMLInputElement | null)?.value ?? "";

  if (target === "airline") airlineSearch.value = value;
  if (target === "departure") departureAirportSearch.value = value;
  if (target === "arrival") arrivalAirportSearch.value = value;
}

watch(
  () => props.open,
  (open) => {
    if (open && props.flight) {
      form.airline_id = String(props.flight.airline_id);
      form.number = props.flight.number;
      form.departure_at = toLocalDatetime(props.flight.departure_at);
      form.departure_airport_id = String(props.flight.departure_airport_id);
      form.departure_terminal = props.flight.departure_terminal;
      form.arrival_airport_id = String(props.flight.arrival_airport_id);
      form.arrival_terminal = props.flight.arrival_terminal;
      form.scheduled_arrival_at = toLocalDatetime(
        props.flight.scheduled_arrival_at,
      );
    } else if (open) {
      form.airline_id = "";
      form.number = "";
      form.departure_at = "";
      form.departure_airport_id = "";
      form.departure_terminal = "";
      form.arrival_airport_id = "";
      form.arrival_terminal = "";
      form.scheduled_arrival_at = "";
    }

    if (!open) {
      airlineOpen.value = false;
      departureAirportOpen.value = false;
      arrivalAirportOpen.value = false;
      airlineSearch.value = "";
      departureAirportSearch.value = "";
      arrivalAirportSearch.value = "";
    }
  },
);

watch(airlineOpen, (open) => {
  if (!open) airlineSearch.value = "";
});

watch(departureAirportOpen, (open) => {
  if (!open) departureAirportSearch.value = "";
});

watch(arrivalAirportOpen, (open) => {
  if (!open) arrivalAirportSearch.value = "";
});

function handleSubmit() {
  emit("submit", {
    airline_id: Number(form.airline_id),
    number: form.number,
    departure_at: new Date(form.departure_at).toISOString(),
    departure_airport_id: Number(form.departure_airport_id),
    departure_terminal: form.departure_terminal,
    arrival_airport_id: Number(form.arrival_airport_id),
    arrival_terminal: form.arrival_terminal,
    scheduled_arrival_at: new Date(form.scheduled_arrival_at).toISOString(),
  });
}
</script>

<template>
  <Dialog :open="open" @update:open="emit('update:open', $event)">
    <DialogContent class="sm:max-w-lg">
      <DialogHeader>
        <DialogTitle>{{
          flight ? "Modifier le vol" : "Créer un vol"
        }}</DialogTitle>
        <DialogDescription>
          {{
            flight
              ? "Mettre à jour les informations du vol."
              : "Ajouter un nouveau vol."
          }}
        </DialogDescription>
      </DialogHeader>

      <form class="grid gap-4" @submit.prevent="handleSubmit">
        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label>Compagnie aérienne</Label>
            <Popover v-model:open="airlineOpen">
              <PopoverTrigger as-child>
                <Button
                  variant="outline"
                  role="combobox"
                  :aria-expanded="airlineOpen"
                  class="w-full justify-between overflow-hidden font-normal"
                >
                  <span class="min-w-0 truncate text-left">
                    {{
                      selectedAirline
                        ? `${selectedAirline.name} (${selectedAirline.icao})`
                        : "Sélectionner une compagnie"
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
                    placeholder="Rechercher des compagnies..."
                    @input="onSearchInput('airline', $event)"
                  />
                  <CommandList>
                    <CommandEmpty>
                      {{
                        isAirlinesLoading
                          ? "Chargement des compagnies..."
                          : "Aucune compagnie trouvée."
                      }}
                    </CommandEmpty>
                    <CommandGroup>
                      <CommandItem
                        v-for="airline in airlines"
                        :key="airline.id"
                        :value="`${airline.name} ${airline.icao}`"
                        @select="
                          () => {
                            form.airline_id = String(airline.id);
                            airlineOpen = false;
                          }
                        "
                      >
                        <Check
                          :class="
                            cn(
                              'mr-2 size-4',
                              form.airline_id === String(airline.id)
                                ? 'opacity-100'
                                : 'opacity-0',
                            )
                          "
                        />
                        <span class="min-w-0 truncate"
                          >{{ airline.name }} ({{ airline.icao }})</span
                        >
                      </CommandItem>
                    </CommandGroup>
                  </CommandList>
                </Command>
              </PopoverContent>
            </Popover>
          </div>

          <div class="grid gap-2">
            <Label for="flight-number">Numéro de vol</Label>
            <Input
              id="flight-number"
              v-model="form.number"
              placeholder="ex. 1234"
              required
            />
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label>Aéroport de départ</Label>
            <Popover v-model:open="departureAirportOpen">
              <PopoverTrigger as-child>
                <Button
                  variant="outline"
                  role="combobox"
                  :aria-expanded="departureAirportOpen"
                  class="w-full justify-between overflow-hidden font-normal"
                >
                  <span class="min-w-0 truncate text-left">
                    {{
                      selectedDepartureAirport
                        ? `${selectedDepartureAirport.iata} - ${selectedDepartureAirport.name}`
                        : "Sélectionner un aéroport"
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
                    placeholder="Rechercher des aéroports..."
                    @input="onSearchInput('departure', $event)"
                  />
                  <CommandList>
                    <CommandEmpty>
                      {{
                        isDepartureAirportsLoading
                          ? "Chargement des aéroports..."
                          : "Aucun aéroport trouvé."
                      }}
                    </CommandEmpty>
                    <CommandGroup>
                      <CommandItem
                        v-for="airport in departureAirports"
                        :key="airport.id"
                        :value="`${airport.iata} ${airport.name} ${airport.city} ${airport.country}`"
                        @select="
                          () => {
                            form.departure_airport_id = String(airport.id);
                            departureAirportOpen = false;
                          }
                        "
                      >
                        <Check
                          :class="
                            cn(
                              'mr-2 size-4',
                              form.departure_airport_id === String(airport.id)
                                ? 'opacity-100'
                                : 'opacity-0',
                            )
                          "
                        />
                        <span class="min-w-0 truncate"
                          >{{ airport.iata }} - {{ airport.name }}</span
                        >
                      </CommandItem>
                    </CommandGroup>
                  </CommandList>
                </Command>
              </PopoverContent>
            </Popover>
          </div>

          <div class="grid gap-2">
            <Label for="dep-terminal">Terminal de départ</Label>
            <Input
              id="dep-terminal"
              v-model="form.departure_terminal"
              placeholder="ex. 2E"
              required
            />
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label>Aéroport d'arrivée</Label>
            <Popover v-model:open="arrivalAirportOpen">
              <PopoverTrigger as-child>
                <Button
                  variant="outline"
                  role="combobox"
                  :aria-expanded="arrivalAirportOpen"
                  class="w-full justify-between overflow-hidden font-normal"
                >
                  <span class="min-w-0 truncate text-left">
                    {{
                      selectedArrivalAirport
                        ? `${selectedArrivalAirport.iata} - ${selectedArrivalAirport.name}`
                        : "Sélectionner un aéroport"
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
                    placeholder="Rechercher des aéroports..."
                    @input="onSearchInput('arrival', $event)"
                  />
                  <CommandList>
                    <CommandEmpty>
                      {{
                        isArrivalAirportsLoading
                          ? "Chargement des aéroports..."
                          : "Aucun aéroport trouvé."
                      }}
                    </CommandEmpty>
                    <CommandGroup>
                      <CommandItem
                        v-for="airport in arrivalAirports"
                        :key="airport.id"
                        :value="`${airport.iata} ${airport.name} ${airport.city} ${airport.country}`"
                        @select="
                          () => {
                            form.arrival_airport_id = String(airport.id);
                            arrivalAirportOpen = false;
                          }
                        "
                      >
                        <Check
                          :class="
                            cn(
                              'mr-2 size-4',
                              form.arrival_airport_id === String(airport.id)
                                ? 'opacity-100'
                                : 'opacity-0',
                            )
                          "
                        />
                        <span class="min-w-0 truncate"
                          >{{ airport.iata }} - {{ airport.name }}</span
                        >
                      </CommandItem>
                    </CommandGroup>
                  </CommandList>
                </Command>
              </PopoverContent>
            </Popover>
          </div>

          <div class="grid gap-2">
            <Label for="arr-terminal">Terminal d'arrivée</Label>
            <Input
              id="arr-terminal"
              v-model="form.arrival_terminal"
              placeholder="ex. 1"
              required
            />
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label for="departure-at">Heure de départ</Label>
            <Input
              id="departure-at"
              v-model="form.departure_at"
              type="datetime-local"
              required
            />
          </div>
          <div class="grid gap-2">
            <Label for="arrival-at">Heure d'arrivée prévue</Label>
            <Input
              id="arrival-at"
              v-model="form.scheduled_arrival_at"
              type="datetime-local"
              required
            />
          </div>
        </div>

        <DialogFooter>
          <Button
            type="button"
            variant="outline"
            @click="emit('update:open', false)"
            >Annuler</Button
          >
          <Button type="submit" :disabled="loading">
            {{ loading ? "Enregistrement..." : flight ? "Modifier" : "Créer" }}
          </Button>
        </DialogFooter>
      </form>
    </DialogContent>
  </Dialog>
</template>
