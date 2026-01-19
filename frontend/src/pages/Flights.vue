<template>
  <div class="flights">
    <header class="page-header">
      <div>
        <p class="eyebrow">Live Fleet</p>
        <h1>Active Flights</h1>
        <p class="subtitle">Track real-time aircraft positions and flight performance.</p>
      </div>
      <div class="search-box">
        <input
          v-model="query"
          type="text"
          placeholder="Search callsign, ICAO, country..."
        />
      </div>
    </header>

    <section class="summary-grid">
      <div class="summary-card">
        <span>Total flights</span>
        <strong>{{ formatNumber(visibleFlights.length) }}</strong>
      </div>
      <div class="summary-card">
        <span>In air</span>
        <strong>{{ formatNumber(inAirCount) }}</strong>
      </div>
      <div class="summary-card">
        <span>On ground</span>
        <strong>{{ formatNumber(onGroundCount) }}</strong>
      </div>
      <div class="summary-card">
        <span>Avg speed</span>
        <strong>{{ formatSpeed(avgSpeed) }}</strong>
      </div>
    </section>

    <div class="flights-table">
      <table v-if="filteredFlights.length">
        <thead>
          <tr>
            <th>ICAO24</th>
            <th>Callsign</th>
            <th>Country</th>
            <th>Altitude</th>
            <th>Velocity</th>
            <th>Coordinates</th>
            <th>Status</th>
            <th>Squawk</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="flight in filteredFlights" :key="flight.icao24">
            <td class="mono">{{ flight.icao24 }}</td>
            <td class="mono">{{ flight.callsign || '—' }}</td>
            <td>{{ flight.origin_country }}</td>
            <td>{{ formatAltitude(flight.baro_altitude) }}</td>
            <td>{{ formatSpeed(flight.velocity) }}</td>
            <td>{{ formatCoordinates(flight.latitude, flight.longitude) }}</td>
            <td>
              <span class="status" :class="flight.on_ground ? 'ground' : 'air'">
                {{ flight.on_ground ? 'Ground' : 'Flying' }}
              </span>
            </td>
            <td class="mono">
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
      <p v-else class="no-data">No active flights found.</p>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { getActiveFlights } from '../services/api'
import { formatNumber, formatSpeed, formatAltitude, formatCoordinates } from '../utils/format'
import { filterState } from '../stores/filters'
import { applyFlightFilters } from '../utils/flightFilters'

const flights = ref([])
const query = ref('')

const visibleFlights = computed(() => applyFlightFilters(flights.value, filterState))

const filteredFlights = computed(() => {
  const keyword = query.value.trim().toLowerCase()
  if (!keyword) return visibleFlights.value
  return visibleFlights.value.filter(flight => {
    return (
      String(flight.icao24).toLowerCase().includes(keyword) ||
      String(flight.callsign || '').toLowerCase().includes(keyword) ||
      String(flight.origin_country || '').toLowerCase().includes(keyword)
    )
  })
})

const inAirCount = computed(() => visibleFlights.value.filter(f => !f.on_ground).length)
const onGroundCount = computed(() => visibleFlights.value.filter(f => f.on_ground).length)
const avgSpeed = computed(() => {
  const values = visibleFlights.value.map(f => Number(f.velocity)).filter(v => !Number.isNaN(v))
  if (!values.length) return null
  return values.reduce((acc, v) => acc + v, 0) / values.length
})

const squawkMeta = squawk => {
  if (!squawk) return { className: 'squawk-none', label: 'No squawk reported' }
  if (squawk === '7500') return { className: 'squawk-critical', label: 'Hijacking (7500)' }
  if (squawk === '7600') return { className: 'squawk-warning', label: 'Radio failure (7600)' }
  if (squawk === '7700') return { className: 'squawk-critical', label: 'Emergency (7700)' }
  return { className: 'squawk-normal', label: 'Standard squawk' }
}

onMounted(async () => {
  try {
    const data = await getActiveFlights(2000)
    flights.value = data
  } catch (error) {
    console.error('Error fetching flights:', error)
  }
})
</script>

<style scoped>
.flights {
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

.search-box input {
  padding: 0.85rem 1.2rem;
  border-radius: 999px;
  border: 1px solid #d0d7de;
  background: #ffffff;
  color: #1b1f24;
  min-width: 260px;
  font-size: 0.95rem;
}

.summary-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 1rem;
}

.summary-card {
  background: #ffffff;
  padding: 1rem 1.2rem;
  border-radius: 14px;
  border: 1px solid #d0d7de;
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.summary-card span {
  color: #57606a;
  font-size: 0.85rem;
}

.summary-card strong {
  font-size: 1.4rem;
  color: #1b1f24;
}

.flights-table {
  background: #ffffff;
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid #d0d7de;
  max-height: calc(100vh - 260px);
  display: flex;
  flex-direction: column;
}

.flights-table table {
  width: 100%;
}

.flights-table tbody {
  display: block;
  overflow-y: auto;
  max-height: calc(100vh - 320px);
}

.flights-table thead,
.flights-table tbody tr {
  display: table;
  width: 100%;
  table-layout: fixed;
}

table {
  width: 100%;
  border-collapse: collapse;
}

th {
  background: #f6f8fa;
  color: #57606a;
  padding: 1rem;
  text-align: left;
  font-weight: 600;
  font-size: 0.85rem;
  letter-spacing: 0.05em;
}

td {
  padding: 0.9rem 1rem;
  border-bottom: 1px solid #30363d;
  font-size: 0.92rem;
  color: #1b1f24;
}

tr:hover {
  background: #21262d;
}

tr:hover td {
  color: #f0f6fc;
}

.mono {
  font-family: 'SFMono-Regular', ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
}

.status {
  padding: 0.3rem 0.7rem;
  border-radius: 999px;
  font-size: 0.75rem;
  font-weight: 600;
}

.status.air {
  background: rgba(9, 105, 218, 0.15);
  color: #0969da;
}

.status.ground {
  background: rgba(139, 148, 158, 0.2);
  color: #57606a;
}

.no-data {
  text-align: center;
  color: #57606a;
  padding: 2rem;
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

@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
