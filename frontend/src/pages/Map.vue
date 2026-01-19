<template>
  <div class="map-container">
    <header class="page-header">
      <div>
        <p class="eyebrow">Live Airspace</p>
        <h1>Global Flight Map</h1>
        <p class="subtitle">Track live aircraft positions and speed at a glance.</p>
      </div>
      <div class="status-pill">
        <span>Last updated</span>
        <strong>{{ lastUpdated }}</strong>
      </div>
    </header>

    <section class="map-stats">
      <div class="stat">
        <span>Tracked flights</span>
        <strong>{{ formatNumber(visibleFlights.length) }}</strong>
      </div>
      <div class="stat">
        <span>Airborne</span>
        <strong>{{ formatNumber(inAirCount) }}</strong>
      </div>
      <div class="stat">
        <span>Grounded</span>
        <strong>{{ formatNumber(onGroundCount) }}</strong>
      </div>
      <div class="stat">
        <span>Avg speed</span>
        <strong>{{ formatSpeed(avgSpeed) }}</strong>
      </div>
    </section>

    <div id="map" class="map"></div>

    <div class="legend">
      <span class="dot airborne"></span>
      <p>Airborne flights</p>
      <span class="dot grounded"></span>
      <p>Grounded flights</p>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount } from 'vue'
import { getActiveFlights, getFlightTrack } from '../services/api'
import { formatNumber, formatSpeed } from '../utils/format'
import { filterState } from '../stores/filters'
import { applyFlightFilters } from '../utils/flightFilters'

const flights = ref([])
const lastUpdated = ref('—')
const refreshIntervalMs = 15000
let refreshTimer
let mapInstance
let markerLayer
let trackLayer
let leaflet
let activeTrackIcao = null

const visibleFlights = computed(() => applyFlightFilters(flights.value, filterState))

const inAirCount = computed(() => visibleFlights.value.filter(f => !f.on_ground).length)
const onGroundCount = computed(() => visibleFlights.value.filter(f => f.on_ground).length)
const avgSpeed = computed(() => {
  const values = visibleFlights.value.map(f => Number(f.velocity)).filter(v => !Number.isNaN(v))
  if (!values.length) return null
  return values.reduce((acc, v) => acc + v, 0) / values.length
})

const loadLeaflet = () =>
  new Promise(resolve => {
    if (window.L) {
      resolve(window.L)
      return
    }

    const css = document.createElement('link')
    css.rel = 'stylesheet'
    css.href = 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.css'
    document.head.appendChild(css)

    const script = document.createElement('script')
    script.src = 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js'
    script.onload = () => resolve(window.L)
    document.head.appendChild(script)
  })

const renderMarkers = () => {
  if (!leaflet || !markerLayer) return
  markerLayer.clearLayers()

  visibleFlights.value.forEach(flight => {
    if (!flight.latitude || !flight.longitude) return
    const isGrounded = Boolean(flight.on_ground)
    const heading = Number(flight.true_track || 0)
    const color = isGrounded ? '#8b949e' : '#0969da'
    const iconHtml = `
      <div style="
        width: 24px;
        height: 24px;
        transform: rotate(${heading}deg);
        display: flex;
        align-items: center;
        justify-content: center;
      ">
        <svg viewBox="0 0 24 24" width="20" height="20" fill="${color}" aria-hidden="true">
          <path d="M21 16v-2l-8-5V3.5a1.5 1.5 0 0 0-3 0V9l-8 5v2l8-2.5V19l-2 1.5V22l3-1 3 1v-1.5L13 19v-5.5l8 2.5z"/>
        </svg>
      </div>
    `
    const marker = leaflet.marker([flight.latitude, flight.longitude], {
      icon: leaflet.divIcon({
        html: iconHtml,
        className: 'flight-marker',
        iconSize: [24, 24],
        iconAnchor: [12, 12]
      })
    })
    marker.bindPopup(`
      <div style="min-width:180px">
        <strong>${flight.callsign || flight.icao24}</strong><br/>
        ${flight.origin_country || 'Unknown'}<br/>
        Speed: ${formatSpeed(flight.velocity)}<br/>
        Altitude: ${flight.baro_altitude ? `${formatNumber(flight.baro_altitude)} m` : '--'}
      </div>
    `)
    marker.on('click', () => {
      fetchTrackForFlight(flight)
    })
    markerLayer.addLayer(marker)
  })
}

const fetchTrackForFlight = async flight => {
  if (!flight?.icao24) return
  try {
    const timeParam = flight.time_position
      ? Math.floor(new Date(flight.time_position).getTime() / 1000)
      : null
    const trackData = await getFlightTrack(flight.icao24, timeParam)
    activeTrackIcao = flight.icao24
    renderTrack(trackData)
  } catch (error) {
    console.error('Error fetching track:', error)
  }
}

const renderTrack = trackData => {
  if (!leaflet || !trackLayer) return
  trackLayer.clearLayers()
  const path = (trackData.path || [])
    .filter(point => point.length >= 2)
    .map(point => [point[1], point[2]])

  if (!path.length) return

  const polyline = leaflet.polyline(path, {
    color: '#0969da',
    weight: 3,
    opacity: 0.8
  })
  trackLayer.addLayer(polyline)
  mapInstance.fitBounds(polyline.getBounds(), { padding: [40, 40] })
}

const refreshFlights = async () => {
  try {
    const data = await getActiveFlights(2000)
    flights.value = data
    lastUpdated.value = new Date().toLocaleTimeString()
    renderMarkers()
    if (activeTrackIcao) {
      const activeFlight = visibleFlights.value.find(f => f.icao24 === activeTrackIcao)
      if (activeFlight) {
        fetchTrackForFlight(activeFlight)
      }
    }
  } catch (error) {
    console.error('Error fetching flight positions:', error)
  }
}

onMounted(async () => {
  leaflet = await loadLeaflet()
  mapInstance = leaflet.map('map', { preferCanvas: true }).setView([20, 0], 2)
  leaflet
    .tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19
    })
    .addTo(mapInstance)

  markerLayer = leaflet.layerGroup().addTo(mapInstance)
  trackLayer = leaflet.layerGroup().addTo(mapInstance)

  await refreshFlights()
  refreshTimer = setInterval(refreshFlights, refreshIntervalMs)

  setTimeout(() => mapInstance.invalidateSize(), 300)
})

onBeforeUnmount(() => {
  if (refreshTimer) clearInterval(refreshTimer)
  if (mapInstance) mapInstance.remove()
})
</script>

<style scoped>
.map-container {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  gap: 2rem;
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 12px;
  padding: 0.8rem 1rem;
}

.eyebrow {
  text-transform: uppercase;
  letter-spacing: 0.2em;
  font-size: 0.75rem;
  color: #57606a;
}

h1 {
  color: #1b1f24;
  margin: 0.4rem 0;
}

.subtitle {
  color: #57606a;
}

.status-pill {
  display: grid;
  gap: 0.3rem;
  padding: 0.8rem 1.2rem;
  background: #ffffff;
  color: #1b1f24;
  border-radius: 14px;
  font-size: 0.85rem;
  border: 1px solid #d0d7de;
}

.map-stats {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 1rem;
}

.stat {
  background: #ffffff;
  padding: 1rem 1.2rem;
  border-radius: 14px;
  border: 1px solid #d0d7de;
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.stat span {
  color: #57606a;
  font-size: 0.85rem;
}

.stat strong {
  font-size: 1.3rem;
  color: #1b1f24;
}

.map {
  width: 100%;
  height: 620px;
  border-radius: 18px;
  border: 1px solid #d0d7de;
  overflow: hidden;
}

.legend {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  color: #57606a;
  font-size: 0.85rem;
}

.dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  display: inline-block;
}

.dot.airborne {
  background: #0969da;
}

.dot.grounded {
  background: #8b949e;
}

@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
