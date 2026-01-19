const airlinePrefixes = {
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

const regions = {
  north_america: {
    name: 'North America',
    latMin: 15,
    latMax: 75,
    lonMin: -170,
    lonMax: -50
  },
  europe: {
    name: 'Europe',
    latMin: 35,
    latMax: 72,
    lonMin: -10,
    lonMax: 40
  },
  asia_pacific: {
    name: 'Asia Pacific',
    latMin: -45,
    latMax: 55,
    lonMin: 60,
    lonMax: 180
  }
}

export function applyFlightFilters(flights, filters) {
  return flights.filter(flight => {
    if (filters.region !== 'all') {
      const region = regions[filters.region]
      if (region && flight.latitude !== null && flight.longitude !== null) {
        const lat = Number(flight.latitude)
        const lon = Number(flight.longitude)
        if (
          lat < region.latMin ||
          lat > region.latMax ||
          lon < region.lonMin ||
          lon > region.lonMax
        ) {
          return false
        }
      }
    }

    if (filters.airline !== 'all') {
      const callsign = (flight.callsign || '').trim()
      const prefix = callsign.slice(0, 3).toUpperCase()
      const airline = airlinePrefixes[prefix] || 'unknown'
      if (airline !== filters.airline) {
        return false
      }
    }

    if (filters.aircraftType !== 'all') {
      const altitude = Number(flight.baro_altitude || 0)
      const speed = Number(flight.velocity || 0)
      const score = altitude + speed * 10
      if (filters.aircraftType === 'wide' && score < 9000) return false
      if (filters.aircraftType === 'narrow' && (score < 5000 || score > 9000)) return false
      if (filters.aircraftType === 'regional' && score > 5000) return false
    }

    return true
  })
}
