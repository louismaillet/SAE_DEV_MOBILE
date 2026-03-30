<script setup lang="ts">
import { reactive, watch } from "vue";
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
  useGetAirlineListResource,
  useGetAirlineResource,
} from "@/api/endpoints/airlines/airlines";
import {
  useGetAirportListResource,
  useGetAirportResource,
} from "@/api/endpoints/airports/airports";
import type { Airline, Airport, Flight } from "@/api/model";
import ApiSearchCombobox from "@/components/flights/ApiSearchCombobox.vue";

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

function toLocalDatetime(iso: string): string {
  if (!iso) return "";
  const d = new Date(iso);
  const pad = (n: number) => n.toString().padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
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

  },
);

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
            <ApiSearchCombobox
              v-model="form.airline_id"
              :dialog-open="open"
              selection-placeholder="Sélectionner une compagnie"
              search-placeholder="Rechercher des compagnies..."
              empty-text="Aucune compagnie trouvée."
              loading-text="Chargement des compagnies..."
              :list-hook="useGetAirlineListResource"
              :detail-hook="useGetAirlineResource"
              :item-label="(airline: Airline) => `${airline.name} (${airline.icao})`"
              :item-value="(airline: Airline) => `${airline.name} (${airline.icao})`"
              :item-search-value="(airline: Airline) => `${airline.name} ${airline.icao}`"
            />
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
            <ApiSearchCombobox
              v-model="form.departure_airport_id"
              :dialog-open="open"
              selection-placeholder="Sélectionner un aéroport"
              search-placeholder="Rechercher des aéroports..."
              empty-text="Aucun aéroport trouvé."
              loading-text="Chargement des aéroports..."
              :debounce-ms="300"
              :list-hook="useGetAirportListResource"
              :detail-hook="useGetAirportResource"
              :item-label="(airport: Airport) => `${airport.iata} - ${airport.name}`"
              :item-value="(airport: Airport) => `${airport.iata} - ${airport.name}`"
              :item-search-value="(airport: Airport) => `${airport.iata} ${airport.name} ${airport.city} ${airport.country}`"
            />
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
            <ApiSearchCombobox
              v-model="form.arrival_airport_id"
              :dialog-open="open"
              selection-placeholder="Sélectionner un aéroport"
              search-placeholder="Rechercher des aéroports..."
              empty-text="Aucun aéroport trouvé."
              loading-text="Chargement des aéroports..."
              :debounce-ms="300"
              :list-hook="useGetAirportListResource"
              :detail-hook="useGetAirportResource"
              :item-label="(airport: Airport) => `${airport.iata} - ${airport.name}`"
              :item-value="(airport: Airport) => `${airport.iata} - ${airport.name}`"
              :item-search-value="(airport: Airport) => `${airport.iata} ${airport.name} ${airport.city} ${airport.country}`"
            />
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
