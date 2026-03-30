<script setup lang="ts">
import {
  nextTick,
  onBeforeUnmount,
  onMounted,
  ref,
  shallowRef,
  watch,
} from "vue";
import L from "leaflet";
import markerIcon2x from "leaflet/dist/images/marker-icon-2x.png";
import markerIcon from "leaflet/dist/images/marker-icon.png";
import markerShadow from "leaflet/dist/images/marker-shadow.png";

const props = withDefaults(
  defineProps<{
    latitude?: number | null;
    longitude?: number | null;
    visible?: boolean;
    heightClass?: string;
  }>(),
  {
    latitude: null,
    longitude: null,
    visible: true,
    heightClass: "h-72",
  },
);

const emit = defineEmits<{
  "update:latitude": [value: number];
  "update:longitude": [value: number];
}>();

const mapElement = ref<HTMLDivElement | null>(null);
const map = shallowRef<L.Map | null>(null);
const marker = shallowRef<L.Marker | null>(null);
const defaultCenter: L.LatLngExpression = [48.8566, 2.3522];
const defaultZoom = 5;
const focusedZoom = 10;

delete (L.Icon.Default.prototype as L.Icon.Default & { _getIconUrl?: unknown })
  ._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: markerIcon2x,
  iconUrl: markerIcon,
  shadowUrl: markerShadow,
});

function isValidCoordinatePair(
  latitude?: number | null,
  longitude?: number | null,
): latitude is number {
  return (
    typeof latitude === "number" &&
    Number.isFinite(latitude) &&
    latitude >= -90 &&
    latitude <= 90 &&
    typeof longitude === "number" &&
    Number.isFinite(longitude) &&
    longitude >= -180 &&
    longitude <= 180
  );
}

function emitPosition(latitude: number, longitude: number) {
  emit("update:latitude", Number(latitude.toFixed(6)));
  emit("update:longitude", Number(longitude.toFixed(6)));
}

function setMarkerPosition(
  latitude: number,
  longitude: number,
  shouldCenter = false,
) {
  if (!map.value) return;

  const latLng = L.latLng(latitude, longitude);

  if (!marker.value) {
    marker.value = L.marker(latLng, { draggable: true }).addTo(map.value);
    marker.value.on("dragend", () => {
      const position = marker.value?.getLatLng();
      if (!position) return;
      emitPosition(position.lat, position.lng);
    });
  } else {
    marker.value.setLatLng(latLng);
  }

  if (shouldCenter) {
    map.value.setView(latLng, Math.max(map.value.getZoom(), focusedZoom));
  }
}

function clearMarker() {
  if (!marker.value) return;
  marker.value.remove();
  marker.value = null;
}

function syncMarkerFromProps(shouldCenter = false) {
  if (!map.value) return;

  if (isValidCoordinatePair(props.latitude, props.longitude)) {
    setMarkerPosition(props.latitude, props.longitude as number, shouldCenter);
    return;
  }

  clearMarker();
}

async function invalidateMapSize() {
  if (!map.value) return;
  await nextTick();
  window.setTimeout(() => map.value?.invalidateSize(), 0);
}

onMounted(async () => {
  if (!mapElement.value) return;

  map.value = L.map(mapElement.value, {
    center: defaultCenter,
    zoom: defaultZoom,
  });

  L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
    attribution: "&copy; OpenStreetMap contributors",
  }).addTo(map.value);

  map.value.on("click", (event: L.LeafletMouseEvent) => {
    setMarkerPosition(event.latlng.lat, event.latlng.lng);
    emitPosition(event.latlng.lat, event.latlng.lng);
  });

  syncMarkerFromProps(true);
  await invalidateMapSize();
});

watch(
  () => [props.latitude, props.longitude] as const,
  ([latitude, longitude], [previousLatitude, previousLongitude]) => {
    if (!map.value) return;

    const shouldCenter =
      !isValidCoordinatePair(previousLatitude, previousLongitude) &&
      isValidCoordinatePair(latitude, longitude);

    syncMarkerFromProps(shouldCenter);
  },
);

watch(
  () => props.visible,
  async (visible) => {
    if (!visible) return;
    await invalidateMapSize();
    syncMarkerFromProps(true);
  },
);

onBeforeUnmount(() => {
  map.value?.remove();
  map.value = null;
  marker.value = null;
});
</script>

<template>
  <div
    ref="mapElement"
    :class="[
      'w-full overflow-hidden rounded-md border bg-muted/20',
      heightClass,
    ]"
  />
</template>
