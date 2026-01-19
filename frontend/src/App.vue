<template>
  <div id="app-container" class="app-shell" :class="{ collapsed: isCollapsed }">
    <aside class="sidebar">
      <div class="brand">
        <span class="logo">✈️</span>
        <div class="brand-text">
          <div class="brand-title">MoonSky</div>
          <div class="brand-subtitle">Flight Intelligence</div>
        </div>
        <button class="collapse-btn" @click="isCollapsed = !isCollapsed" :aria-label="isCollapsed ? 'Expand sidebar' : 'Collapse sidebar'">
          {{ isCollapsed ? '»' : '«' }}
        </button>
      </div>

      <nav class="nav">
        <router-link to="/" class="nav-link">Dashboard</router-link>
        <router-link to="/map" class="nav-link">Live Map</router-link>
        <router-link to="/flights" class="nav-link">Flights</router-link>
        <router-link to="/admin" class="nav-link">Admin Tools</router-link>
      </nav>

      <div class="filters">
        <p class="section-title">Global Filters</p>
        <label>
          Region
          <select v-model="filterState.region">
            <option value="all">All Regions</option>
            <option value="north_america">North America</option>
            <option value="europe">Europe</option>
            <option value="asia_pacific">Asia Pacific</option>
          </select>
        </label>
        <label>
          Airline
          <select v-model="filterState.airline">
            <option value="all">All Airlines</option>
            <option value="American">American</option>
            <option value="Delta">Delta</option>
            <option value="United">United</option>
            <option value="British Airways">British Airways</option>
            <option value="Emirates">Emirates</option>
            <option value="Qatar">Qatar</option>
            <option value="Singapore">Singapore</option>
          </select>
        </label>
        <label>
          Aircraft Type
          <select v-model="filterState.aircraftType">
            <option value="all">All Types</option>
            <option value="wide">Wide-body</option>
            <option value="narrow">Narrow-body</option>
            <option value="regional">Regional Jets</option>
          </select>
        </label>
      </div>
    </aside>

    <main class="main-content">
      <router-view />
    </main>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { filterState } from './stores/filters'

const isCollapsed = ref(false)

onMounted(() => {
  console.log('Flight Tracker Application Started')
})
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Inter', system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
  background: #f6f8fa;
  color: #1b1f24;
  height: 100vh;
  overflow: hidden;
}

.app-shell {
  height: 100vh;
  display: grid;
  grid-template-columns: 260px 1fr;
  overflow: hidden;
}

.app-shell.collapsed {
  grid-template-columns: 72px 1fr;
}

.sidebar {
  background: #ffffff;
  border-right: 1px solid #d0d7de;
  padding: 1.6rem 1.3rem;
  display: flex;
  flex-direction: column;
  gap: 1.8rem;
  backdrop-filter: blur(10px);
}

.brand {
  display: flex;
  align-items: center;
  gap: 0.8rem;
}

.brand-text {
  display: grid;
}

.collapse-btn {
  margin-left: auto;
  border: 1px solid #d0d7de;
  background: #ffffff;
  color: #1b1f24;
  border-radius: 8px;
  padding: 0.2rem 0.5rem;
  font-size: 0.85rem;
  cursor: pointer;
}

.collapse-btn:hover {
  background: #eaeff2;
}

.logo {
  font-size: 1.8rem;
}

.brand-title {
  font-size: 1.2rem;
  font-weight: 700;
}

.brand-subtitle {
  font-size: 0.75rem;
  opacity: 0.7;
  letter-spacing: 0.08em;
  text-transform: uppercase;
}

.nav {
  display: grid;
  gap: 0.5rem;
}

.nav-link {
  color: #1b1f24;
  text-decoration: none;
  padding: 0.6rem 0.8rem;
  border-radius: 10px;
  transition: background 0.2s, color 0.2s;
  font-size: 0.9rem;
}

.nav-link:hover {
  background: #eaeff2;
}

.router-link-active {
  background: rgba(9, 105, 218, 0.12);
  color: #0969da;
}

.filters {
  display: grid;
  gap: 0.9rem;
  font-size: 0.8rem;
  color: #57606a;
}

.section-title {
  text-transform: uppercase;
  letter-spacing: 0.12em;
  font-size: 0.7rem;
  color: #57606a;
}

.filters label {
  display: grid;
  gap: 0.4rem;
}

.filters select {
  background: #ffffff;
  border: 1px solid #d0d7de;
  color: #1b1f24;
  padding: 0.5rem 0.6rem;
  border-radius: 8px;
  font-size: 0.85rem;
}

.app-shell.collapsed .brand-text,
.app-shell.collapsed .filters,
.app-shell.collapsed .nav-link {
  display: none;
}

.app-shell.collapsed .nav {
  gap: 0.3rem;
}

.app-shell.collapsed .sidebar {
  padding: 1.2rem 0.6rem;
}

.main-content {
  padding: 1.2rem 1.6rem;
  width: 100%;
  height: 100vh;
  overflow: hidden;
}
</style>
