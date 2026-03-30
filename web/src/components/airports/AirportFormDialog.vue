<script setup lang="ts">
import { computed, reactive, watch } from "vue";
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
import OsmLocationPicker from "@/components/maps/OsmLocationPicker.vue";
import type { Airport } from "@/api/model";

const props = defineProps<{
  open: boolean;
  airport?: Airport | null;
  loading?: boolean;
}>();

const emit = defineEmits<{
  "update:open": [value: boolean];
  submit: [
    data: {
      name: string;
      city: string;
      country: string;
      iata: string;
      latitude: number;
      longitude: number;
    },
  ];
}>();

const form = reactive({
  name: "",
  city: "",
  country: "",
  iata: "",
  latitude: 0,
  longitude: 0,
});

const hasSelectedPosition = computed(
  () =>
    !!props.airport ||
    Number(form.latitude) !== 0 ||
    Number(form.longitude) !== 0,
);

watch(
  () => props.open,
  (open) => {
    if (open && props.airport) {
      form.name = props.airport.name;
      form.city = props.airport.city;
      form.country = props.airport.country;
      form.iata = props.airport.iata;
      form.latitude = props.airport.latitude;
      form.longitude = props.airport.longitude;
    } else if (open) {
      form.name = "";
      form.city = "";
      form.country = "";
      form.iata = "";
      form.latitude = 0;
      form.longitude = 0;
    }
  },
);

function handleSubmit() {
  emit("submit", {
    name: form.name,
    city: form.city,
    country: form.country,
    iata: form.iata,
    latitude: Number(form.latitude),
    longitude: Number(form.longitude),
  });
}
</script>

<template>
  <Dialog :open="open" @update:open="emit('update:open', $event)">
    <DialogContent class="max-h-[90vh] overflow-y-auto sm:max-w-2xl">
      <DialogHeader>
        <DialogTitle>{{
          airport ? "Modifier l'aéroport" : "Créer un aéroport"
        }}</DialogTitle>
        <DialogDescription>
          {{
            airport
              ? "Mettre à jour les informations de l'aéroport."
              : "Ajouter un nouvel aéroport."
          }}
        </DialogDescription>
      </DialogHeader>
      <form class="grid gap-4" @submit.prevent="handleSubmit">
        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div class="grid gap-2">
            <Label for="name">Nom</Label>
            <Input
              id="name"
              v-model="form.name"
              placeholder="Nom de l\'aéroport"
              required
            />
          </div>
          <div class="grid gap-2">
            <Label for="iata">Code IATA</Label>
            <Input
              id="iata"
              v-model="form.iata"
              placeholder="ex. CDG"
              required
            />
          </div>
        </div>
        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div class="grid gap-2">
            <Label for="city">Ville</Label>
            <Input id="city" v-model="form.city" placeholder="Ville" required />
          </div>
          <div class="grid gap-2">
            <Label for="country">Pays</Label>
            <Input
              id="country"
              v-model="form.country"
              placeholder="Pays"
              required
            />
          </div>
        </div>
        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div class="grid gap-2">
            <Label for="latitude">Latitude</Label>
            <Input
              id="latitude"
              v-model.number="form.latitude"
              type="number"
              step="any"
              required
            />
          </div>
          <div class="grid gap-2">
            <Label for="longitude">Longitude</Label>
            <Input
              id="longitude"
              v-model.number="form.longitude"
              type="number"
              step="any"
              required
            />
          </div>
        </div>
        <div class="grid gap-2">
          <div class="flex items-center justify-between gap-2">
            <Label>Position sur la carte</Label>
            <span class="text-muted-foreground text-xs"
              >Cliquez sur la carte ou déplacez le marqueur.</span
            >
          </div>
          <OsmLocationPicker
            :visible="open"
            :latitude="hasSelectedPosition ? Number(form.latitude) : null"
            :longitude="hasSelectedPosition ? Number(form.longitude) : null"
            @update:latitude="form.latitude = $event"
            @update:longitude="form.longitude = $event"
          />
        </div>
        <DialogFooter>
          <Button
            type="button"
            variant="outline"
            @click="emit('update:open', false)"
            >Annuler</Button
          >
          <Button type="submit" :disabled="loading">
            {{ loading ? "Enregistrement..." : airport ? "Modifier" : "Créer" }}
          </Button>
        </DialogFooter>
      </form>
    </DialogContent>
  </Dialog>
</template>
