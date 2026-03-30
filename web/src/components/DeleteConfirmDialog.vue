<script setup lang="ts">
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";

defineProps<{
  open: boolean;
  title?: string;
  description?: string;
  loading?: boolean;
}>();

const emit = defineEmits<{
  "update:open": [value: boolean];
  confirm: [];
}>();
</script>

<template>
  <Dialog :open="open" @update:open="emit('update:open', $event)">
    <DialogContent>
      <DialogHeader>
        <DialogTitle>{{ title || "Confirmer la suppression" }}</DialogTitle>
        <DialogDescription>
          {{
            description ||
            "Voulez-vous vraiment supprimer cet élément ? Cette action est irréversible."
          }}
        </DialogDescription>
      </DialogHeader>
      <DialogFooter>
        <Button variant="outline" @click="emit('update:open', false)"
          >Annuler</Button
        >
        <Button
          variant="destructive"
          :disabled="loading"
          @click="emit('confirm')"
        >
          {{ loading ? "Suppression..." : "Supprimer" }}
        </Button>
      </DialogFooter>
    </DialogContent>
  </Dialog>
</template>
