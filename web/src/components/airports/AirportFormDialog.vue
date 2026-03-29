<script setup lang="ts">
import { reactive, watch } from 'vue'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import type { Airport } from '@/api/model'

const props = defineProps<{
  open: boolean
  airport?: Airport | null
  loading?: boolean
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  submit: [data: { name: string; city: string; country: string; iata: string; latitude: number; longitude: number }]
}>()

const form = reactive({
  name: '',
  city: '',
  country: '',
  iata: '',
  latitude: 0,
  longitude: 0,
})

watch(
  () => props.open,
  (open) => {
    if (open && props.airport) {
      form.name = props.airport.name
      form.city = props.airport.city
      form.country = props.airport.country
      form.iata = props.airport.iata
      form.latitude = props.airport.latitude
      form.longitude = props.airport.longitude
    } else if (open) {
      form.name = ''
      form.city = ''
      form.country = ''
      form.iata = ''
      form.latitude = 0
      form.longitude = 0
    }
  },
)

function handleSubmit() {
  emit('submit', {
    name: form.name,
    city: form.city,
    country: form.country,
    iata: form.iata,
    latitude: Number(form.latitude),
    longitude: Number(form.longitude),
  })
}
</script>

<template>
  <Dialog :open="open" @update:open="emit('update:open', $event)">
    <DialogContent class="sm:max-w-lg">
      <DialogHeader>
        <DialogTitle>{{ airport ? 'Modifier l\'aéroport' : 'Créer un aéroport' }}</DialogTitle>
        <DialogDescription>
          {{ airport ? 'Mettre à jour les informations de l\'aéroport.' : 'Ajouter un nouvel aéroport.' }}
        </DialogDescription>
      </DialogHeader>
      <form class="grid gap-4" @submit.prevent="handleSubmit">
        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label for="name">Nom</Label>
            <Input id="name" v-model="form.name" placeholder="Nom de l\'aéroport" required />
          </div>
          <div class="grid gap-2">
            <Label for="iata">Code IATA</Label>
            <Input id="iata" v-model="form.iata" placeholder="ex. CDG" required />
          </div>
        </div>
        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label for="city">Ville</Label>
            <Input id="city" v-model="form.city" placeholder="Ville" required />
          </div>
          <div class="grid gap-2">
            <Label for="country">Pays</Label>
            <Input id="country" v-model="form.country" placeholder="Pays" required />
          </div>
        </div>
        <div class="grid grid-cols-2 gap-4">
          <div class="grid gap-2">
            <Label for="latitude">Latitude</Label>
            <Input id="latitude" v-model="form.latitude" type="number" step="any" required />
          </div>
          <div class="grid gap-2">
            <Label for="longitude">Longitude</Label>
            <Input id="longitude" v-model="form.longitude" type="number" step="any" required />
          </div>
        </div>
        <DialogFooter>
          <Button type="button" variant="outline" @click="emit('update:open', false)">Annuler</Button>
          <Button type="submit" :disabled="loading">
            {{ loading ? 'Enregistrement...' : airport ? 'Modifier' : 'Créer' }}
          </Button>
        </DialogFooter>
      </form>
    </DialogContent>
  </Dialog>
</template>
