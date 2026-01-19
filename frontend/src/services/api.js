import axios from 'axios'

const API_BASE = 'http://127.0.0.1:8000/api/v1'

const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Content-Type': 'application/json'
  }
})

export async function getFlightStats() {
  try {
    const response = await api.get('/stats')
    return response.data || { totalFlights: 0, onGround: 0, inAir: 0 }
  } catch (error) {
    console.error('API Error:', error)
    return { totalFlights: 0, onGround: 0, inAir: 0 }
  }
}

export async function getActiveFlights(limit = 2000) {
  try {
    const response = await api.get('/flights', { params: { limit } })
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export async function getFlightTrack(icao24, time = null) {
  try {
    const response = await api.get(`/tracks/${icao24}`, {
      params: time ? { time } : {}
    })
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getArrivalWaves(airport) {
  try {
    const response = await api.get('/analysis/arrival-waves', { params: { airport } })
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getCongestionTrend(current) {
  try {
    const response = await api.get('/analysis/congestion-trend', { params: { current } })
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getWorkhorseRating(icao24) {
  try {
    const response = await api.get(`/analysis/workhorse/${icao24}`)
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getSystemStatus() {
  try {
    const response = await api.get('/system/status')
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getFlightsAll(begin, end) {
  try {
    const response = await api.get('/opensky/flights/all', { params: { begin, end } })
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export async function getStatesOwn(serials = null) {
  try {
    const response = await api.get('/opensky/states/own', {
      params: serials ? { serials } : {}
    })
    return response.data || {}
  } catch (error) {
    console.error('API Error:', error)
    return {}
  }
}

export async function getFlightsArrival(airport, begin, end) {
  try {
    const response = await api.get('/opensky/flights/arrival', {
      params: { airport, begin, end }
    })
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export async function getFlightsDeparture(airport, begin, end) {
  try {
    const response = await api.get('/opensky/flights/departure', {
      params: { airport, begin, end }
    })
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export async function getFlightsAircraft(icao24, begin, end) {
  try {
    const response = await api.get('/opensky/flights/aircraft', {
      params: { icao24, begin, end }
    })
    return response.data || []
  } catch (error) {
    console.error('API Error:', error)
    return []
  }
}

export default api
