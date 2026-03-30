import { createApp } from "vue";
import { VueQueryPlugin } from "@tanstack/vue-query";
import App from "./App.vue";
import router from "./router";
import "./assets/index.css";
import "vue-sonner/style.css";
import "leaflet/dist/leaflet.css";

const app = createApp(App);

app.use(router);
app.use(VueQueryPlugin);

app.mount("#app");
