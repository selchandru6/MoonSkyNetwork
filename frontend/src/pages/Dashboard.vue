<template>
  <div class="dashboard-shell">
    <header class="ticker">
      <div class="ticker-item">
        <span>Active</span>
        <strong>{{ formatNumber(activeCount) }}</strong>
      </div>
      <div class="ticker-item">
        <span>In Air</span>
        <strong>{{ formatNumber(inAirDisplay) }}</strong>
      </div>
      <div class="ticker-item">
        <span>On Ground</span>
        <strong>{{ formatNumber(onGroundDisplay) }}</strong>
      </div>
      <div class="ticker-item">
        <span>Avg Speed</span>
        <strong>{{ formatSpeed(avgSpeed) }}</strong>
      </div>
      <div class="ticker-item">
        <span>Avg Alt</span>
        <strong>{{ formatAltitude(avgAltitude) }}</strong>
      </div>
      <div class="ticker-item status">
        <span>Live</span>
        <strong>{{ lastUpdated }}</strong>
      </div>
    </header>

    <div class="content-grid">
      <section class="table-panel">
        <div class="panel-header">
          <div>
            <h1>Live Flights</h1>
            <p class="subtle">Click a flight for contextual details.</p>
          </div>
          <div class="table-meta">
            <span>{{ formatNumber(filteredFlights.length) }} flights</span>
          </div>
        </div>

        <div class="table-wrapper">
          <table>
            <colgroup>
              <col style="width: 90px;">
              <col style="width: 120px;">
              <col style="width: 90px;">
              <col style="width: 160px;">
              <col style="width: 90px;">
              <col style="width: 110px;">
              <col style="width: 140px;">
              <col v-if="showSquawk" style="width: 90px;">
            </colgroup>
            <thead>
              <tr>
                <th>Status</th>
                <th>Callsign</th>
                <th>ICAO24</th>
                <th>Country</th>
                <th>Speed</th>
                <th>Altitude</th>
                <th>Progress</th>
                <th v-if="showSquawk">Squawk</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="flight in filteredFlights"
                :key="flight.icao24"
                :class="{ active: flight.icao24 === selectedIcao }"
                @click="selectFlight(flight)"
              >
                <td class="status-cell">
                  <span class="status-wrap">
                    <span class="status-dot" :class="flight.on_ground ? 'ground' : 'air'"></span>
                    <span class="status-label">{{ flight.on_ground ? 'Ground' : 'Air' }}</span>
                  </span>
                </td>
                <td class="mono">{{ flight.callsign || '—' }}</td>
                <td class="mono">{{ flight.icao24 }}</td>
                <td>{{ flight.origin_country }}</td>
                <td>{{ formatSpeed(flight.velocity) }}</td>
                <td>{{ formatAltitude(flight.baro_altitude) }}</td>
                <td>
                  <div class="progress">
                    <div class="bar" :style="progressFillStyle(flight)"></div>
                  </div>
                </td>
                <td v-if="showSquawk" class="mono">
                  <span
                    class="squawk"
                    :class="squawkMeta(flight.squawk).className"
                    :title="squawkMeta(flight.squawk).label"
                  >
                    {{ flight.squawk || '--' }}
                  </span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <aside class="detail-panel">
        <div class="detail-header">
          <h2>Flight Context</h2>
          <span class="subtle">Route & telemetry</span>
        </div>

        <div v-if="!selectedFlight" class="empty-state">
          Select a flight to see details.
        </div>

        <div v-else class="detail-body">
          <div class="detail-card">
            <div>
              <span class="label">Callsign</span>
              <strong class="mono">{{ selectedFlight.callsign || '—' }}</strong>
            </div>
            <div>
              <span class="label">ICAO24</span>
              <strong class="mono">{{ selectedFlight.icao24 }}</strong>
            </div>
            <div>
              <span class="label">Origin</span>
              <strong>{{ selectedFlight.origin_country }}</strong>
            </div>
            <div>
              <span class="label">Speed</span>
              <strong>{{ formatSpeed(selectedFlight.velocity) }}</strong>
            </div>
            <div>
              <span class="label">Altitude</span>
              <strong>{{ formatAltitude(selectedFlight.baro_altitude) }}</strong>
            </div>
            <div>
              <span class="label">Track</span>
              <strong>{{ trackStatus }}</strong>
            </div>
            <div>
              <span class="label">Sustainability</span>
              <strong>{{ sustainabilityLabel }}</strong>
            </div>
          </div>

          <div class="mini-map" id="flight-detail-map"></div>
          <div class="detail-footer">
            <span>Updated</span>
        <strong>{{ lastUpdated }}</strong>
          </div>
        </div>
      </aside>
    </div>

    <div class="insight-grid">
      <section class="panel compact">
        <div class="panel-header">
          <h2>Congestion King</h2>
          <span class="subtle">Top 5 by density</span>
        </div>
        <ol class="leaderboard">
          <li v-for="row in topCountries" :key="row.country">
            <span>{{ row.country }}</span>
            <strong>{{ formatNumber(row.count) }}</strong>
          </li>
        </ol>
        <p class="footnote">Did you know? The US East Coast and Central Europe often trade places for #1.</p>
      </section>

      <section class="panel compact">
        <div class="panel-header">
          <h2>Carbon Watchdog</h2>
          <span class="subtle">Greenest airlines (proxy)</span>
        </div>
        <ol class="leaderboard">
          <li v-for="row in greenestAirlines" :key="row.airline">
            <span>{{ row.airline }}</span>
            <strong>{{ row.score }}</strong>
          </li>
        </ol>
        <p class="footnote">Proxy score based on altitude efficiency and speed stability.</p>
      </section>

      <section class="panel compact">
        <div class="panel-header">
          <h2>Live Records</h2>
          <span class="subtle">Speed vs altitude</span>
        </div>
        <div class="record-row">
          <span>Speed Record</span>
          <strong>{{ speedRecord }}</strong>
        </div>
        <div class="record-row">
          <span>High Flyer</span>
          <strong>{{ altitudeRecord }}</strong>
        </div>
      </section>

      <section class="panel compact">
        <div class="panel-header">
          <h2>Global Commute</h2>
          <span class="subtle">Flow estimate</span>
        </div>
        <div class="record-row">
          <span>Eastbound</span>
          <strong>{{ formatNumber(eastboundPercent) }}%</strong>
        </div>
        <div class="record-row">
          <span>Westbound</span>
          <strong>{{ formatNumber(westboundPercent) }}%</strong>
        </div>
        <p class="footnote">Heading-based estimate (no route plan data available).</p>
      </section>

      <section class="panel compact">
        <div class="panel-header">
          <h2>Regional Traffic</h2>
          <span class="subtle">Top countries by volume</span>
        </div>
        <div class="bar-list">
          <div v-for="row in regionalTraffic" :key="row.country" class="bar-row">
            <span>{{ row.country }}</span>
            <div class="bar-track">
              <div class="bar-fill" :style="{ width: `${row.percent}%` }"></div>
            </div>
            <strong>{{ formatNumber(row.count) }}</strong>
          </div>
        </div>
      </section>
    </div>

    <footer class="global-ticker">
      <div>
        <span>Active Flights</span>
        <strong>{{ formatNumber(activeCount) }}</strong>
      </div>
      <div>
        <span>Congestion Trend</span>
        <strong>{{ congestionLabel }}</strong>
      </div>
      <div>
        <span>Climb Master</span>
        <strong>{{ climbMaster }}</strong>
      </div>
      <div>
        <span>API Status</span>
        <strong class="status-pill" :class="apiStatusClass">{{ apiStatusLabel }}</strong>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue'
import { getFlightStats, getActiveFlights, getFlightTrack, getCongestionTrend, getSystemStatus } from '../services/api'
import { formatNumber, formatSpeed, formatAltitude } from '../utils/format'
import { filterState } from '../stores/filters'
import { applyFlightFilters } from '../utils/flightFilters'

const stats = ref({
  totalFlights: 0,
  onGround: 0,
  inAir: 0,
  timestamp: null
})
const flights = ref([])
const selectedIcao = ref(null)
const refreshIntervalMs = 15000
let refreshTimer
let leaflet
let detailMap
let markerLayer
let trackLayer
const trackStatus = ref('—')
const congestion = ref({ percent: 0, direction: 'flat' })
const systemStatus = ref({})

const visibleFlights = computed(() => applyFlightFilters(flights.value, filterState))

const activeCount = computed(() => {
  return stats.value.totalFlights || visibleFlights.value.length
})

const inAirDisplay = computed(() => {
  return stats.value.inAir || visibleFlights.value.filter(f => !f.on_ground).length
})

const onGroundDisplay = computed(() => {
  return stats.value.onGround || visibleFlights.value.filter(f => f.on_ground).length
})

const congestionLabel = computed(() => {
  if (!congestion.value) return '—'
  const sign = congestion.value.percent > 0 ? '+' : ''
  return `${sign}${congestion.value.percent}%`
})

const climbMaster = computed(() => {
  const candidate = [...visibleFlights.value]
    .filter(f => f.vertical_rate !== null && f.vertical_rate !== undefined)
    .sort((a, b) => Number(b.vertical_rate) - Number(a.vertical_rate))[0]
  if (!candidate) return '—'
  return `${candidate.callsign || candidate.icao24} ${Number(candidate.vertical_rate).toFixed(1)} m/s`
})

const apiStatusLabel = computed(() => {
  if (!systemStatus.value || !systemStatus.value.last_success_at) {
    return 'Offline'
  }
  if (systemStatus.value.rate_limited_until) {
    return 'Rate Limited'
  }
  return 'Online'
})

const apiStatusClass = computed(() => {
  if (apiStatusLabel.value === 'Online') return 'online'
  if (apiStatusLabel.value === 'Rate Limited') return 'limited'
  return 'offline'
})

const avgSpeed = computed(() => {
  const values = visibleFlights.value.map(f => Number(f.velocity)).filter(v => !Number.isNaN(v))
  if (!values.length) return null
  return values.reduce((acc, v) => acc + v, 0) / values.length
})

const avgAltitude = computed(() => {
  const values = visibleFlights.value.map(f => Number(f.baro_altitude)).filter(v => !Number.isNaN(v))
  if (!values.length) return null
  return values.reduce((acc, v) => acc + v, 0) / values.length
})

const maxAltitude = computed(() => {
  const values = visibleFlights.value.map(f => Number(f.baro_altitude)).filter(v => !Number.isNaN(v))
  if (!values.length) return null
  return Math.max(...values)
})

const lastUpdated = computed(() => {
  if (!stats.value.timestamp) return '—'
  return new Date(stats.value.timestamp).toLocaleString()
})

const filteredFlights = computed(() => visibleFlights.value.slice(0, 2000))

const selectedFlight = computed(() => {
  return visibleFlights.value.find(f => f.icao24 === selectedIcao.value)
})

const showSquawk = computed(() => {
  return visibleFlights.value.some(flight => flight.squawk)
})

const progressPercent = flight => {
  const maxAlt = maxAltitude.value || 0
  if (!maxAlt || !flight.baro_altitude) return 0
  return Math.min(100, Math.round((Number(flight.baro_altitude) / maxAlt) * 100))
}

const topCountries = computed(() => {
  const counts = new Map()
  visibleFlights.value.forEach(flight => {
    const country = flight.origin_country || 'Unknown'
    counts.set(country, (counts.get(country) || 0) + 1)
  })
  return Array.from(counts.entries())
    .sort((a, b) => b[1] - a[1])
    .slice(0, 5)
    .map(([country, count]) => ({ country, count }))
})

const regionalTraffic = computed(() => {
  const total = flights.value.length || 1
  return topCountries.value.map(row => ({
    ...row,
    percent: Math.max(5, Math.round((row.count / total) * 100))
  }))
})

const airlineMap = {
  AAL: 'American',
  DAL: 'Delta',
  UAL: 'United',
  BAW: 'British Airways',
  AFR: 'Air France',
  KLM: 'KLM',
  UAE: 'Emirates',
  QTR: 'Qatar',
  ETH: 'Ethiopian',
  SIA: 'Singapore',
  ANA: 'ANA',
  JAL: 'JAL',
  SWA: 'Southwest',
  RYR: 'Ryanair'
}

const greenestAirlines = computed(() => {
  const scores = new Map()
  const counts = new Map()
  visibleFlights.value.forEach(flight => {
    const callsign = (flight.callsign || '').trim()
    const prefix = callsign.slice(0, 3).toUpperCase()
    const airline = airlineMap[prefix] || (prefix ? `${prefix} Ops` : 'Unknown')
    const altitude = Number(flight.baro_altitude || 0)
    const speed = Number(flight.velocity || 0)
    const efficiency = Math.max(0, altitude / 12000) * 0.7 + Math.max(0, 1 - Math.abs(speed - 220) / 220) * 0.3
    scores.set(airline, (scores.get(airline) || 0) + efficiency)
    counts.set(airline, (counts.get(airline) || 0) + 1)
  })
  return Array.from(scores.entries())
    .map(([airline, score]) => ({
      airline,
      score: (score / (counts.get(airline) || 1)).toFixed(2)
    }))
    .sort((a, b) => Number(b.score) - Number(a.score))
    .slice(0, 5)
})

const speedRecord = computed(() => {
  const candidate = [...visibleFlights.value]
    .filter(f => f.velocity)
    .sort((a, b) => Number(b.velocity) - Number(a.velocity))[0]
  if (!candidate) return '—'
  const knots = Number(candidate.velocity) * 1.94384
  return `${candidate.callsign || candidate.icao24} ${formatNumber(knots.toFixed(0))} kt`
})

const altitudeRecord = computed(() => {
  const candidate = [...visibleFlights.value]
    .filter(f => f.baro_altitude)
    .sort((a, b) => Number(b.baro_altitude) - Number(a.baro_altitude))[0]
  if (!candidate) return '—'
  return `${candidate.callsign || candidate.icao24} ${formatAltitude(candidate.baro_altitude)}`
})

const eastboundPercent = computed(() => {
  const east = visibleFlights.value.filter(f => {
    const heading = Number(f.true_track)
    return heading >= 45 && heading <= 135
  }).length
  return visibleFlights.value.length ? Math.round((east / visibleFlights.value.length) * 100) : 0
})

const westboundPercent = computed(() => {
  const west = visibleFlights.value.filter(f => {
    const heading = Number(f.true_track)
    return heading >= 225 && heading <= 315
  }).length
  return visibleFlights.value.length ? Math.round((west / visibleFlights.value.length) * 100) : 0
})

const progressFillStyle = flight => {
  const percent = progressPercent(flight)
  let color = '#0969da'
  if (percent >= 33 && percent < 75) color = '#3fb950'
  if (percent >= 75) color = '#1a7f37'
  return { width: `${percent}%`, background: color }
}

const squawkMeta = squawk => {
  if (!squawk) return { className: 'squawk-none', label: 'No squawk reported' }
  if (squawk === '7500') return { className: 'squawk-critical', label: 'Hijacking (7500)' }
  if (squawk === '7600') return { className: 'squawk-warning', label: 'Radio failure (7600)' }
  if (squawk === '7700') return { className: 'squawk-critical', label: 'Emergency (7700)' }
  return { className: 'squawk-normal', label: 'Standard squawk' }
}

const selectFlight = flight => {
  selectedIcao.value = flight.icao24
}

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

const initDetailMap = async () => {
  leaflet = await loadLeaflet()
  detailMap = leaflet.map('flight-detail-map', {
    zoomControl: false,
    attributionControl: false
  }).setView([20, 0], 2)

  leaflet
    .tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', {
      maxZoom: 19
    })
    .addTo(detailMap)

  markerLayer = leaflet.layerGroup().addTo(detailMap)
  trackLayer = leaflet.layerGroup().addTo(detailMap)
}

const updateDetailMap = async flight => {
  if (!detailMap || !leaflet || !flight?.latitude || !flight?.longitude) return
  markerLayer.clearLayers()
  trackLayer.clearLayers()

  const marker = leaflet.circleMarker([flight.latitude, flight.longitude], {
    radius: 5,
    color: '#00d1ff',
    fillColor: '#00d1ff',
    fillOpacity: 0.9
  })
  markerLayer.addLayer(marker)
  detailMap.setView([flight.latitude, flight.longitude], 5)

  try {
    trackStatus.value = 'Loading...'
    const timeParam = flight.time_position
      ? Math.floor(new Date(flight.time_position).getTime() / 1000)
      : null
    const trackData = await getFlightTrack(flight.icao24, timeParam)
    const path = (trackData.path || [])
      .filter(point => point.length >= 2)
      .map(point => [point[1], point[2]])
    if (path.length) {
      const polyline = leaflet.polyline(path, {
        color: '#00d1ff',
        weight: 2,
        opacity: 0.7
      })
      trackLayer.addLayer(polyline)
      detailMap.fitBounds(polyline.getBounds(), { padding: [20, 20] })
      trackStatus.value = `${path.length} points`
    } else {
      trackStatus.value = 'No track'
    }
  } catch (error) {
    trackStatus.value = 'Track error'
  }
}

const sustainabilityLabel = computed(() => {
  const flight = selectedFlight.value
  if (!flight || flight.baro_altitude === null || flight.baro_altitude === undefined) {
    return '—'
  }
  const altitude = Number(flight.baro_altitude)
  if (altitude > 9000) return 'High efficiency'
  if (altitude > 5000) return 'Moderate efficiency'
  return 'Low efficiency'
})

const refreshData = async () => {
  try {
    const [statsData, flightsData] = await Promise.all([
      getFlightStats(),
      getActiveFlights(2000)
    ])
    stats.value = statsData
    flights.value = flightsData
    congestion.value = await getCongestionTrend(activeCount.value)
    systemStatus.value = await getSystemStatus()
    if (!selectedIcao.value && flightsData.length) {
      selectedIcao.value = flightsData[0].icao24
    }
  } catch (error) {
    console.error('Error fetching dashboard data:', error)
  }
}

watch(selectedFlight, flight => {
  if (flight) {
    updateDetailMap(flight)
  }
})

watch(visibleFlights, list => {
  if (!list.length) {
    selectedIcao.value = null
    return
  }
  if (!selectedIcao.value || !list.find(f => f.icao24 === selectedIcao.value)) {
    selectedIcao.value = list[0].icao24
  }
})

onMounted(async () => {
  await refreshData()
  await initDetailMap()
  if (selectedFlight.value) {
    updateDetailMap(selectedFlight.value)
  }
  refreshTimer = setInterval(refreshData, refreshIntervalMs)
})

onBeforeUnmount(() => {
  if (refreshTimer) clearInterval(refreshTimer)
  if (detailMap) detailMap.remove()
})
</script>

<style scoped>
.dashboard-shell {
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
  height: 100%;
  min-height: 0;
}

.ticker {
  display: flex;
  gap: 1.2rem;
  padding: 0.7rem 0.9rem;
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 12px;
}

.ticker-item {
  display: grid;
  gap: 0.2rem;
  min-width: 110px;
}

.ticker-item span {
  font-size: 0.7rem;
  text-transform: uppercase;
  letter-spacing: 0.14em;
  color: #57606a;
}

.ticker-item strong {
  font-size: 1.1rem;
  color: #1b1f24;
}

.ticker-item.status strong {
  color: #0969da;
  font-weight: 700;
}

.content-grid {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 320px;
  gap: 0.8rem;
  flex: 1;
  min-height: 0;
}

.table-panel {
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 14px;
  padding: 0.9rem;
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  min-height: 0;
}

.panel-header h1 {
  font-size: 1.1rem;
  margin-bottom: 0.2rem;
  color: #1b1f24;
}

.subtle {
  font-size: 0.85rem;
  color: #57606a;
}

.table-meta {
  font-size: 0.8rem;
  color: #57606a;
}

.table-wrapper {
  overflow-y: auto;
  flex: 1;
  min-height: 0;
}

table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.78rem;
  table-layout: fixed;
}

thead {
  text-transform: uppercase;
  letter-spacing: 0.12em;
  font-size: 0.68rem;
  color: #57606a;
  font-weight: 700;
  background: #f6f8fa;
}

thead th {
  position: sticky;
  top: 0;
  background: #f6f8fa;
  z-index: 1;
}

th,
td {
  padding: 0.6rem 0.4rem;
  border-bottom: 1px solid #30363d;
  color: #1b1f24;
  vertical-align: middle;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

tbody tr:nth-child(odd) {
  background: transparent;
}

tbody tr:hover {
  background: #21262d;
}

tbody tr:hover td {
  color: #f0f6fc;
}

tbody tr.active {
  outline: 1px solid #0969da;
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  display: inline-block;
  box-shadow: 0 0 6px currentColor;
}

.status-cell {
  white-space: nowrap;
}

.status-wrap {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  min-width: 70px;
}

.status-label {
  font-size: 0.68rem;
  color: #57606a;
  text-transform: uppercase;
  letter-spacing: 0.08em;
}

.status-dot.air {
  color: #0969da;
}

.status-dot.ground {
  color: #fbbf24;
}

.mono {
  font-family: 'SFMono-Regular', ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
}

.progress {
  height: 6px;
  background: #eaeff2;
  border-radius: 999px;
  overflow: hidden;
}

.progress .bar {
  height: 100%;
  background: #0969da;
  border-radius: 999px;
}

.detail-panel {
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 14px;
  padding: 0.9rem;
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
  min-height: 0;
  overflow: hidden;
}

.insight-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 0.8rem;
  height: 220px;
}

.panel.compact {
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 12px;
  padding: 0.8rem;
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
}

.leaderboard {
  list-style: none;
  display: grid;
  gap: 0.4rem;
  padding: 0;
  margin: 0;
  font-size: 0.8rem;
}

.leaderboard li {
  display: flex;
  justify-content: space-between;
  color: #1b1f24;
}

.record-row {
  display: flex;
  justify-content: space-between;
  font-size: 0.85rem;
  color: #1b1f24;
}

.footnote {
  font-size: 0.7rem;
  color: #57606a;
}

.detail-header {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
}

.detail-header h2 {
  font-size: 1rem;
  color: #1b1f24;
}

.detail-body {
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
}

.detail-card {
  display: grid;
  gap: 0.6rem;
}

.label {
  font-size: 0.7rem;
  color: #57606a;
  text-transform: uppercase;
  letter-spacing: 0.1em;
}

.mini-map {
  height: 180px;
  border-radius: 12px;
  overflow: hidden;
  border: 1px solid #d0d7de;
}

.detail-footer {
  font-size: 0.75rem;
  display: flex;
  justify-content: space-between;
  color: #57606a;
}

.empty-state {
  padding: 1.5rem;
  text-align: center;
  color: #57606a;
  border: 1px dashed #d0d7de;
  border-radius: 10px;
}

.squawk {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 44px;
  padding: 0.2rem 0.4rem;
  border-radius: 6px;
  font-size: 0.72rem;
  border: 1px solid #d0d7de;
}

.squawk-normal {
  background: #eaeff2;
  color: #1b1f24;
}

.squawk-warning {
  background: rgba(217, 130, 43, 0.15);
  color: #8a4b00;
  border-color: rgba(217, 130, 43, 0.4);
}

.squawk-critical {
  background: rgba(207, 34, 46, 0.12);
  color: #cf222e;
  border-color: rgba(207, 34, 46, 0.4);
}

.squawk-none {
  background: #f6f8fa;
  color: #57606a;
}

.bar-list {
  display: grid;
  gap: 0.4rem;
}

.bar-row {
  display: grid;
  grid-template-columns: 1fr 1.5fr auto;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.78rem;
  color: #1b1f24;
}

.bar-track {
  height: 6px;
  background: #eaeff2;
  border-radius: 999px;
  overflow: hidden;
}

.bar-fill {
  height: 100%;
  background: #0969da;
}

.global-ticker {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1rem;
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 12px;
  padding: 0.6rem 1rem;
  font-size: 0.85rem;
  color: #57606a;
}

.global-ticker strong {
  color: #1b1f24;
  margin-left: 0.4rem;
}

.status-pill {
  display: inline-flex;
  align-items: center;
  padding: 0.15rem 0.5rem;
  border-radius: 999px;
  font-size: 0.7rem;
  border: 1px solid #d0d7de;
  margin-left: 0.4rem;
}

.status-pill.online {
  background: rgba(26, 127, 55, 0.12);
  color: #1a7f37;
}

.status-pill.limited {
  background: rgba(191, 135, 0, 0.12);
  color: #8a4b00;
}

.status-pill.offline {
  background: rgba(207, 34, 46, 0.12);
  color: #cf222e;
}

@media (max-width: 1200px) {
  .content-grid {
    grid-template-columns: 1fr;
  }
}
</style>
