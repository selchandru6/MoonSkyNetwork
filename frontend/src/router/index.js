import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '../pages/Dashboard.vue'
import Flights from '../pages/Flights.vue'
import Map from '../pages/Map.vue'
import AdminTools from '../pages/AdminTools.vue'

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
  },
  {
    path: '/admin',
    name: 'AdminTools',
    component: AdminTools
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
