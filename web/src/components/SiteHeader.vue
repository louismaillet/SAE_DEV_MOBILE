<script setup lang="ts">
import { computed } from "vue";
import { useRoute } from "vue-router";
import { Github, Moon, Sun } from "lucide-vue-next";
import { SidebarTrigger } from "@/components/ui/sidebar";
import { Separator } from "@/components/ui/separator";
import { Button } from "@/components/ui/button";
import { useTheme } from "@/composables/useTheme";

const route = useRoute();
const { isDark, toggleTheme } = useTheme();

const pageTitle = computed(() => {
  const name = route.name as string;
  if (!name) return "";
  const titles: Record<string, string> = {
    airlines: "Compagnies aériennes",
    airports: "Aéroports",
    flights: "Vols",
  };
  return titles[name] ?? name;
});
</script>

<template>
  <header
    class="flex h-(--header-height) shrink-0 items-center gap-2 border-b transition-[width,height] ease-linear group-has-data-[collapsible=icon]/sidebar-wrapper:h-12"
  >
    <div class="flex w-full items-center gap-1 px-4 lg:gap-2 lg:px-6">
      <SidebarTrigger class="-ml-1" />
      <Separator
        orientation="vertical"
        class="mx-2 data-[orientation=vertical]:h-4"
      />
      <h1 class="text-base font-medium">
        {{ pageTitle }}
      </h1>
      <div class="ml-auto flex items-center gap-2">
        <Button variant="ghost" size="icon" @click="toggleTheme">
          <Sun v-if="isDark" class="size-4" />
          <Moon v-else class="size-4" />
          <span class="sr-only">Changer le thème</span>
        </Button>
      </div>
    </div>
  </header>
</template>
