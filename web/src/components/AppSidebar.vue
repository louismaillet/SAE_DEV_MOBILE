<script setup lang="ts">
import { useRoute } from 'vue-router'
import { BookOpen, Building2, CircleHelp, Plane, Send, TowerControl } from 'lucide-vue-next'
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
} from '@/components/ui/sidebar'
import type { SidebarProps } from '@/components/ui/sidebar'

defineProps<SidebarProps>()

const route = useRoute()

const navItems = [
  { title: 'Compagnies aériennes', url: '/airlines', icon: Plane },
  { title: 'Aéroports', url: '/airports', icon: Building2 },
  { title: 'Vols', url: '/flights', icon: TowerControl },
]

const secondaryItems = [
  { title: 'Documentation', url: 'https://www.shadcn-vue.com/blocks#dashboard-01', icon: BookOpen },
  { title: 'Support', url: '#', icon: CircleHelp },
  { title: 'Retour', url: '#', icon: Send },
]
</script>

<template>
  <Sidebar v-bind="$props" collapsible="offcanvas">
    <SidebarHeader>
      <SidebarMenu>
        <SidebarMenuItem>
          <SidebarMenuButton as-child class="data-[slot=sidebar-menu-button]:p-1.5!">
            <a href="#">
              <div class="flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground">
                <Plane class="size-4" />
              </div>
              <div class="grid flex-1 text-left text-sm leading-tight">
                <span class="truncate font-medium">Gestion des vols</span>
                <span class="truncate text-xs">Opérations</span>
              </div>
            </a>
          </SidebarMenuButton>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarHeader>
    <SidebarContent>
      <SidebarGroup>
        <SidebarGroupLabel>Ressources</SidebarGroupLabel>
        <SidebarGroupContent>
          <SidebarMenu>
            <SidebarMenuItem v-for="item in navItems" :key="item.title">
              <SidebarMenuButton
                as-child
                :is-active="route.path === item.url"
              >
                <RouterLink :to="item.url">
                  <component :is="item.icon" />
                  <span>{{ item.title }}</span>
                </RouterLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarGroupContent>
      </SidebarGroup>

      <SidebarGroup class="mt-auto">
        <SidebarGroupContent>
          <SidebarMenu>
            <SidebarMenuItem v-for="item in secondaryItems" :key="item.title">
              <SidebarMenuButton as-child>
                <a :href="item.url" :target="item.url.startsWith('http') ? '_blank' : undefined" :rel="item.url.startsWith('http') ? 'noreferrer' : undefined">
                  <component :is="item.icon" />
                  <span>{{ item.title }}</span>
                </a>
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarGroupContent>
      </SidebarGroup>
    </SidebarContent>
    <SidebarFooter />
  </Sidebar>
</template>
