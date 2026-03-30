import { createRouter, createWebHistory } from "vue-router";

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: "/",
      redirect: "/airlines",
    },
    {
      path: "/airlines",
      name: "airlines",
      component: () => import("@/pages/airlines/AirlinesPage.vue"),
    },
    {
      path: "/airports",
      name: "airports",
      component: () => import("@/pages/airports/AirportsPage.vue"),
    },
    {
      path: "/flights",
      name: "flights",
      component: () => import("@/pages/flights/FlightsPage.vue"),
    },
  ],
});

export default router;
