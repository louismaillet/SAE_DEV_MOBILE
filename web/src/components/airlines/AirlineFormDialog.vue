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
import type { Airline } from "@/api/model";

const props = defineProps<{
  open: boolean;
  airline?: Airline | null;
  loading?: boolean;
}>();

const emit = defineEmits<{
  "update:open": [value: boolean];
  submit: [data: { name: string; icao: string }];
}>();

const form = reactive({
  name: "",
  icao: "",
});

watch(
  () => props.open,
  (open) => {
    if (open && props.airline) {
      form.name = props.airline.name;
      form.icao = props.airline.icao;
    } else if (open) {
      form.name = "";
      form.icao = "";
    }
  },
);

function handleSubmit() {
  emit("submit", { name: form.name, icao: form.icao });
}
</script>

<template>
  <Dialog :open="open" @update:open="emit('update:open', $event)">
    <DialogContent>
      <DialogHeader>
        <DialogTitle>{{
          airline
            ? "Modifier la compagnie aérienne"
            : "Créer une compagnie aérienne"
        }}</DialogTitle>
        <DialogDescription>
          {{
            airline
              ? "Mettre à jour les informations de la compagnie aérienne."
              : "Ajouter une nouvelle compagnie aérienne."
          }}
        </DialogDescription>
      </DialogHeader>
      <form class="grid gap-4" @submit.prevent="handleSubmit">
        <div class="grid gap-2">
          <Label for="name">Nom</Label>
          <Input
            id="name"
            v-model="form.name"
            placeholder="Nom de la compagnie"
            required
          />
        </div>
        <div class="grid gap-2">
          <Label for="icao">Code OACI</Label>
          <Input id="icao" v-model="form.icao" placeholder="ex. AFR" required />
        </div>
        <DialogFooter>
          <Button
            type="button"
            variant="outline"
            @click="emit('update:open', false)"
            >Annuler</Button
          >
          <Button type="submit" :disabled="loading">
            {{ loading ? "Enregistrement..." : airline ? "Modifier" : "Créer" }}
          </Button>
        </DialogFooter>
      </form>
    </DialogContent>
  </Dialog>
</template>
