<template>
  <div class="admin-tools">
    <header class="page-header">
      <div>
        <p class="eyebrow">Admin</p>
        <h1>OpenSky Tools</h1>
        <p class="subtitle">Run authenticated OpenSky endpoints and inspect responses.</p>
      </div>
      <div class="quick-actions">
        <button class="secondary" @click="setLast2Hours">Last 2 Hours</button>
        <button class="secondary" @click="setLast24Hours">Last 24 Hours</button>
      </div>
    </header>

    <section class="grid">
      <div class="panel">
        <h2>Flights in Time Interval</h2>
        <div class="field-grid">
          <label>
            Begin (epoch seconds)
            <input v-model="flightsAll.begin" type="number" placeholder="e.g. 1517227200" />
          </label>
          <label>
            End (epoch seconds)
            <input v-model="flightsAll.end" type="number" placeholder="e.g. 1517230800" />
          </label>
        </div>
        <button @click="runFlightsAll">Run</button>
      </div>

      <div class="panel">
        <h2>States Own</h2>
        <label>
          Serials (comma-separated)
          <input v-model="statesOwn.serials" placeholder="123456,98765" />
        </label>
        <button @click="runStatesOwn">Run</button>
      </div>

      <div class="panel">
        <h2>Arrivals by Airport</h2>
        <div class="field-grid">
          <label>
            Airport ICAO
            <input v-model="arrivals.airport" placeholder="EDDF" />
          </label>
          <label>
            Begin (epoch seconds)
            <input v-model="arrivals.begin" type="number" />
          </label>
          <label>
            End (epoch seconds)
            <input v-model="arrivals.end" type="number" />
          </label>
        </div>
        <button @click="runArrivals">Run</button>
      </div>

      <div class="panel">
        <h2>Departures by Airport</h2>
        <div class="field-grid">
          <label>
            Airport ICAO
            <input v-model="departures.airport" placeholder="EDDF" />
          </label>
          <label>
            Begin (epoch seconds)
            <input v-model="departures.begin" type="number" />
          </label>
          <label>
            End (epoch seconds)
            <input v-model="departures.end" type="number" />
          </label>
        </div>
        <button @click="runDepartures">Run</button>
      </div>

      <div class="panel">
        <h2>Flights by Aircraft</h2>
        <div class="field-grid">
          <label>
            ICAO24
            <input v-model="aircraft.icao24" placeholder="3c675a" />
          </label>
          <label>
            Begin (epoch seconds)
            <input v-model="aircraft.begin" type="number" />
          </label>
          <label>
            End (epoch seconds)
            <input v-model="aircraft.end" type="number" />
          </label>
        </div>
        <button @click="runAircraft">Run</button>
      </div>
    </section>

    <section class="output">
      <div class="panel">
        <div class="output-header">
          <h2>Response</h2>
          <span>{{ status }}</span>
        </div>
        <pre>{{ formattedResponse }}</pre>
      </div>
    </section>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import {
  getFlightsAll,
  getStatesOwn,
  getFlightsArrival,
  getFlightsDeparture,
  getFlightsAircraft
} from '../services/api'

const response = ref(null)
const status = ref('Idle')

const flightsAll = ref({ begin: '', end: '' })
const statesOwn = ref({ serials: '' })
const arrivals = ref({ airport: '', begin: '', end: '' })
const departures = ref({ airport: '', begin: '', end: '' })
const aircraft = ref({ icao24: '', begin: '', end: '' })

const formattedResponse = computed(() => {
  if (!response.value) return 'No response yet.'
  return JSON.stringify(response.value, null, 2)
})

const setLast2Hours = () => {
  const end = Math.floor(Date.now() / 1000)
  const begin = end - 2 * 60 * 60
  flightsAll.value.begin = begin
  flightsAll.value.end = end
}

const setLast24Hours = () => {
  const end = Math.floor(Date.now() / 1000)
  const begin = end - 24 * 60 * 60
  flightsAll.value.begin = begin
  flightsAll.value.end = end
}

const runFlightsAll = async () => {
  status.value = 'Loading /flights/all...'
  response.value = await getFlightsAll(Number(flightsAll.value.begin), Number(flightsAll.value.end))
  status.value = 'Done'
}

const runStatesOwn = async () => {
  status.value = 'Loading /states/own...'
  const serials = statesOwn.value.serials
    ? statesOwn.value.serials.split(',').map(s => Number(s.trim())).filter(Boolean)
    : null
  response.value = await getStatesOwn(serials)
  status.value = 'Done'
}

const runArrivals = async () => {
  status.value = 'Loading /flights/arrival...'
  response.value = await getFlightsArrival(
    arrivals.value.airport,
    Number(arrivals.value.begin),
    Number(arrivals.value.end)
  )
  status.value = 'Done'
}

const runDepartures = async () => {
  status.value = 'Loading /flights/departure...'
  response.value = await getFlightsDeparture(
    departures.value.airport,
    Number(departures.value.begin),
    Number(departures.value.end)
  )
  status.value = 'Done'
}

const runAircraft = async () => {
  status.value = 'Loading /flights/aircraft...'
  response.value = await getFlightsAircraft(
    aircraft.value.icao24,
    Number(aircraft.value.begin),
    Number(aircraft.value.end)
  )
  status.value = 'Done'
}
</script>

<style scoped>
.admin-tools {
  display: flex;
  flex-direction: column;
  gap: 1rem;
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

.quick-actions {
  display: flex;
  gap: 0.5rem;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  gap: 0.8rem;
}

.panel {
  background: #ffffff;
  border: 1px solid #d0d7de;
  border-radius: 12px;
  padding: 0.8rem;
  display: grid;
  gap: 0.6rem;
}

.field-grid {
  display: grid;
  gap: 0.6rem;
}

label {
  display: grid;
  gap: 0.4rem;
  color: #57606a;
  font-size: 0.8rem;
}

input {
  border: 1px solid #d0d7de;
  border-radius: 8px;
  padding: 0.45rem 0.6rem;
  color: #1b1f24;
}

button {
  border: 1px solid #d0d7de;
  background: #ffffff;
  color: #1b1f24;
  border-radius: 8px;
  padding: 0.4rem 0.6rem;
  cursor: pointer;
}

button:hover {
  background: #eaeff2;
}

.secondary {
  background: #eaeff2;
}

.output pre {
  max-height: 280px;
  overflow: auto;
  background: #f6f8fa;
  border: 1px solid #d0d7de;
  padding: 0.6rem;
  border-radius: 8px;
  font-size: 0.75rem;
}

.output-header {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  color: #57606a;
}
</style>
