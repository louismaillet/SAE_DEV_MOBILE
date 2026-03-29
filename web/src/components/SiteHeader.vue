<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import { Github } from 'lucide-vue-next'
import { SidebarTrigger } from '@/components/ui/sidebar'
import { Separator } from '@/components/ui/separator'
import { Button } from '@/components/ui/button'

const route = useRoute()

const pageTitle = computed(() => {
  const name = route.name as string
  if (!name) return ''
  const titles: Record<string, string> = {
    airlines: 'Compagnies aériennes',
    airports: 'Aéroports',
    flights: 'Vols',
  }
  return titles[name] ?? name
})
</script>

<template>
  <header class="flex h-(--header-height) shrink-0 items-center gap-2 border-b transition-[width,height] ease-linear group-has-data-[collapsible=icon]/sidebar-wrapper:h-12">
    <div class="flex w-full items-center gap-1 px-4 lg:gap-2 lg:px-6">
      <SidebarTrigger class="-ml-1" />
      <Separator orientation="vertical" class="mx-2 data-[orientation=vertical]:h-4" />
      <h1 class="text-base font-medium">
        {{ pageTitle }}
      </h1>
      <div class="ml-auto flex items-center gap-2">
        <Button variant="ghost" size="sm" class="hidden md:inline-flex" as-child>
          <a href="https://www.shadcn-vue.com/blocks#dashboard-01" target="_blank" rel="noreferrer">
            <Github />
            Source
          </a>
        </Button>
      </div>
    </div>
  </header>
</template>
