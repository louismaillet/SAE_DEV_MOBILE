import { defineConfig } from "orval";

export default defineConfig({
  flights: {
    input: {
      target: "./swagger.json",
    },
    output: {
      mode: "tags-split",
      target: "src/api/endpoints",
      schemas: "src/api/model",
      client: "vue-query",
      baseUrl: "/api",
    },
  },
});
