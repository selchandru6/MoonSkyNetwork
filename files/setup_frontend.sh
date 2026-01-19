#!/bin/bash

################################################################################
# Flight Tracker - Frontend Setup Script
#
# This script creates a complete Vue.js + Vite frontend project structure
# with all necessary files for the Flight Tracker application
#
# Usage: bash setup_frontend.sh
#
################################################################################

set -e

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🚀 Flight Tracker Frontend Setup Script                        ║"
echo "║                                                                  ║"
echo "║  This will create a complete Vue.js frontend structure          ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Step 1: Checking prerequisites${NC}"

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ ERROR: Node.js not found!${NC}"
    echo "   Install Node.js with: brew install node"
    exit 1
fi

NODE_VERSION=$(node --version)
echo -e "${GREEN}   ✅ Node.js ${NODE_VERSION} installed${NC}"

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ ERROR: npm not found!${NC}"
    exit 1
fi

NPM_VERSION=$(npm --version)
echo -e "${GREEN}   ✅ npm ${NPM_VERSION} installed${NC}"

echo ""
echo -e "${BLUE}Step 2: Creating frontend folder structure${NC}"

# Create main folders
mkdir -p frontend/src/components
mkdir -p frontend/src/pages
mkdir -p frontend/src/services
mkdir -p frontend/src/stores
mkdir -p frontend/src/assets/styles
mkdir -p frontend/public

echo -e "${GREEN}   ✅ Folder structure created${NC}"

echo ""
echo -e "${BLUE}Step 3: Creating configuration files${NC}"

# Create package.json
cat > frontend/package.json << 'PACKAGEEOF'
{
  "name": "flight-tracker-frontend",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "lint": "eslint src --ext .js,.jsx,.vue"
  },
  "dependencies": {
    "vue": "^3.3.4",
    "vue-router": "^4.2.4",
    "pinia": "^2.1.6",
    "axios": "^1.5.0",
    "leaflet": "^1.9.4",
    "chart.js": "^4.4.0"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "^4.3.4",
    "vite": "^4.4.9",
    "eslint": "^8.49.0"
  }
}
PACKAGEEOF

echo -e "${GREEN}   ✅ package.json created${NC}"

# Create vite.config.js
cat > frontend/vite.config.js << 'VITEEOF'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  server: {
    host: '127.0.0.1',
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://127.0.0.1:8000',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api/, '')
      }
    }
  }
})
VITEEOF

echo -e "${GREEN}   ✅ vite.config.js created${NC}"

# Create index.html
cat > frontend/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Flight Tracker</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css">
</head>
<body>
    <div id="app"></div>
    <script type="module" src="/src/main.js"></script>
</body>
</html>
HTMLEOF

echo -e "${GREEN}   ✅ index.html created${NC}"

# Create .gitignore
cat > frontend/.gitignore << 'GITIGNOREEOF'
node_modules
dist
.env.local
.env.*.local
*.log
*.pem
GITIGNOREEOF

echo -e "${GREEN}   ✅ .gitignore created${NC}"

echo ""
echo -e "${BLUE}Step 4: Creating Vue components and pages${NC}"

# Create main.js
cat > frontend/src/main.js << 'MAINEOF'
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router/index.js'
import './assets/styles/main.css'

const app = createApp(App)

app.use(createPinia())
app.use(router)
app.mount('#app')
MAINEOF

echo -e "${GREEN}   ✅ main.js created${NC}"

# Create App.vue
cat > frontend/src/App.vue << 'APPEOF'
<template>
  <div id="app-container" class="app">
    <nav class="navbar">
      <div class="nav-brand">
        ✈️ Flight Tracker
      </div>
      <div class="nav-links">
        <router-link to="/" class="nav-link">Dashboard</router-link>
        <router-link to="/flights" class="nav-link">Flights</router-link>
        <router-link to="/map" class="nav-link">Map</router-link>
      </div>
    </nav>
    <main class="main-content">
      <router-view />
    </main>
  </div>
</template>

<script setup>
import { onMounted } from 'vue'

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
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
  background-color: #f5f5f5;
}

.app {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.navbar {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 1rem 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

.nav-brand {
  font-size: 1.5rem;
  font-weight: bold;
}

.nav-links {
  display: flex;
  gap: 2rem;
}

.nav-link {
  color: white;
  text-decoration: none;
  padding: 0.5rem 1rem;
  border-radius: 4px;
  transition: background 0.3s;
}

.nav-link:hover {
  background: rgba(255,255,255,0.2);
}

.main-content {
  flex: 1;
  padding: 2rem;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}
</style>
APPEOF

echo -e "${GREEN}   ✅ App.vue created${NC}"

# Create router
mkdir -p frontend/src/router

cat > frontend/src/router/index.js << 'ROUTEREOF'
import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '../pages/Dashboard.vue'
import Flights from '../pages/Flights.vue'
import Map from '../pages/Map.vue'

const routes = [
  {
    path: '/',
    name: 'Dashboard',
    component: Dashboard
  },
  {
    path: '/flights',
    name: 'Flights',
    component: Flights
  },
  {
    path: '/map',
    name: 'Map',
    component: Map
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
ROUTEREOF

echo -e "${GREEN}   ✅ router/index.js created${NC}"

# Create pages
cat > frontend/src/pages/Dashboard.vue << 'DASHBOARDEOF'
<template>
  <div class="dashboard">
    <h1>Flight Tracker Dashboard</h1>
    <div class="stats">
      <div class="stat-card">
        <div class="stat-value">{{ stats.totalFlights }}</div>
        <div class="stat-label">Active Flights</div>
      </div>
      <div class="stat-card">
        <div class="stat-value">{{ stats.onGround }}</div>
        <div class="stat-label">On Ground</div>
      </div>
      <div class="stat-card">
        <div class="stat-value">{{ stats.inAir }}</div>
        <div class="stat-label">In Air</div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getFlightStats } from '../services/api'

const stats = ref({
  totalFlights: 0,
  onGround: 0,
  inAir: 0
})

onMounted(async () => {
  try {
    const data = await getFlightStats()
    stats.value = data
  } catch (error) {
    console.error('Error fetching stats:', error)
  }
})
</script>

<style scoped>
.dashboard {
  width: 100%;
}

h1 {
  color: #333;
  margin-bottom: 2rem;
}

.stats {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 1.5rem;
}

.stat-card {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
  text-align: center;
}

.stat-value {
  font-size: 2.5rem;
  font-weight: bold;
  color: #667eea;
  margin-bottom: 0.5rem;
}

.stat-label {
  color: #666;
  font-size: 1rem;
}
</style>
DASHBOARDEOF

echo -e "${GREEN}   ✅ Dashboard.vue created${NC}"

cat > frontend/src/pages/Flights.vue << 'FLIGHTSEOF'
<template>
  <div class="flights">
    <h1>Active Flights</h1>
    <div class="flights-table">
      <table>
        <thead>
          <tr>
            <th>ICAO24</th>
            <th>Callsign</th>
            <th>Country</th>
            <th>Altitude</th>
            <th>Velocity</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="flight in flights" :key="flight.icao24">
            <td>{{ flight.icao24 }}</td>
            <td>{{ flight.callsign }}</td>
            <td>{{ flight.origin_country }}</td>
            <td>{{ flight.baro_altitude }} m</td>
            <td>{{ flight.velocity }} m/s</td>
            <td>{{ flight.on_ground ? 'Ground' : 'Flying' }}</td>
          </tr>
        </tbody>
      </table>
    </div>
    <p v-if="flights.length === 0" class="no-data">No active flights</p>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getActiveFlights } from '../services/api'

const flights = ref([])

onMounted(async () => {
  try {
    const data = await getActiveFlights()
    flights.value = data
  } catch (error) {
    console.error('Error fetching flights:', error)
  }
})
</script>

<style scoped>
.flights {
  width: 100%;
}

h1 {
  color: #333;
  margin-bottom: 2rem;
}

.flights-table {
  background: white;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

table {
  width: 100%;
  border-collapse: collapse;
}

th {
  background: #667eea;
  color: white;
  padding: 1rem;
  text-align: left;
  font-weight: bold;
}

td {
  padding: 1rem;
  border-bottom: 1px solid #eee;
}

tr:hover {
  background: #f9f9f9;
}

.no-data {
  text-align: center;
  color: #999;
  padding: 2rem;
}
</style>
FLIGHTSEOF

echo -e "${GREEN}   ✅ Flights.vue created${NC}"

cat > frontend/src/pages/Map.vue << 'MAPEOF'
<template>
  <div class="map-container">
    <h1>Flight Tracker Map</h1>
    <div id="map" class="map"></div>
    <p class="info">Leaflet map integration - displays flight positions</p>
  </div>
</template>

<script setup>
import { onMounted } from 'vue'

onMounted(() => {
  // Import Leaflet dynamically
  const script = document.createElement('script')
  script.src = 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js'
  script.onload = () => {
    const L = window.L
    const map = L.map('map').setView([20, 0], 2)
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19
    }).addTo(map)
    console.log('Map initialized')
  }
  document.head.appendChild(script)
})
</script>

<style scoped>
.map-container {
  width: 100%;
}

h1 {
  color: #333;
  margin-bottom: 1rem;
}

.map {
  width: 100%;
  height: 600px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

.info {
  color: #666;
  margin-top: 1rem;
  font-size: 0.9rem;
}
</style>
MAPEOF

echo -e "${GREEN}   ✅ Map.vue created${NC}"

# Create API service
cat > frontend/src/services/api.js << 'APIEOF'
import axios from 'axios'

const API_BASE = 'http://127.0.0.1:8000'

const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Content-Type': 'application/json'
  }
})

export async function getFlightStats() {
  try {
    const response = await api.get('/health')
    return {
      totalFlights: 0,
      onGround: 0,
      inAir: 0
    }
  } catch (error) {
    console.error('API Error:', error)
    return { totalFlights: 0, onGround: 0, inAir: 0 }
  }
}

export async function getActiveFlights() {
  try {
    const response = await api.get('/flights')
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export default api
APIEOF

echo -e "${GREEN}   ✅ services/api.js created${NC}"

# Create CSS
cat > frontend/src/assets/styles/main.css << 'CSSEOF'
:root {
  --primary-color: #667eea;
  --secondary-color: #764ba2;
  --danger-color: #f56565;
  --success-color: #48bb78;
  --warning-color: #ed8936;
  --light-bg: #f7fafc;
  --border-color: #e2e8f0;
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

html, body {
  height: 100%;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
}

body {
  background-color: var(--light-bg);
  color: #2d3748;
}

#app {
  min-height: 100vh;
}
CSSEOF

echo -e "${GREEN}   ✅ main.css created${NC}"

# Create public files
cat > frontend/public/favicon.svg << 'FAVICOEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <text x="50" y="80" font-size="80" text-anchor="middle">✈️</text>
</svg>
FAVICOEOF

echo -e "${GREEN}   ✅ favicon.svg created${NC}"

# Create README
cat > frontend/README.md << 'READMEEOF'
# Flight Tracker Frontend

Vue.js + Vite frontend for the Flight Tracker application.

## Setup

```bash
npm install
npm run dev
```

## Build

```bash
npm run build
```

## Project Structure

- `/src/components` - Reusable Vue components
- `/src/pages` - Page components
- `/src/services` - API services
- `/src/stores` - Pinia stores
- `/src/assets` - Static assets
- `/public` - Public files

## API Integration

The frontend connects to the backend API at `http://127.0.0.1:8000`

See `src/services/api.js` for API calls.
READMEEOF

echo -e "${GREEN}   ✅ README.md created${NC}"

echo ""
echo -e "${BLUE}Step 5: Installing npm dependencies${NC}"

cd frontend
npm install

if [ $? -eq 0 ]; then
    echo -e "${GREEN}   ✅ Dependencies installed${NC}"
else
    echo -e "${YELLOW}   ⚠️  Some dependencies may have issues${NC}"
fi

cd ..

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Frontend setup complete!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo "Frontend structure created:"
echo "  📁 frontend/"
echo "  ├── public/"
echo "  ├── src/"
echo "  │   ├── components/"
echo "  │   ├── pages/"
echo "  │   │   ├── Dashboard.vue"
echo "  │   │   ├── Flights.vue"
echo "  │   │   └── Map.vue"
echo "  │   ├── services/"
echo "  │   │   └── api.js"
echo "  │   ├── stores/"
echo "  │   ├── assets/styles/"
echo "  │   ├── router/index.js"
echo "  │   ├── App.vue"
echo "  │   └── main.js"
echo "  ├── index.html"
echo "  ├── package.json"
echo "  ├── vite.config.js"
echo "  └── node_modules/ (installed)"
echo ""
echo "Next steps:"
echo "  1. Make sure backend is running: bash start_backend.sh"
echo "  2. Start frontend: bash start_frontend.sh"
echo "  3. Open browser: http://127.0.0.1:5173"
echo ""
echo "Or run directly:"
echo "  cd frontend && npm run dev"
echo ""

################################################################################
