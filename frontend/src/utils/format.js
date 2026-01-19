const numberFormatter = new Intl.NumberFormat('en-US')

export function formatNumber(value) {
  if (value === null || value === undefined || Number.isNaN(value)) {
    return '--'
  }
  return numberFormatter.format(Number(value))
}

export function formatSpeed(value) {
  if (value === null || value === undefined || Number.isNaN(value)) {
    return '--'
  }
  return `${numberFormatter.format(Number(value).toFixed(0))} m/s`
}

export function formatAltitude(value) {
  if (value === null || value === undefined || Number.isNaN(value)) {
    return '--'
  }
  return `${numberFormatter.format(Number(value).toFixed(0))} m`
}

export function formatCoordinates(lat, lon) {
  if (lat === null || lon === null || lat === undefined || lon === undefined) {
    return '--'
  }
  return `${Number(lat).toFixed(3)}, ${Number(lon).toFixed(3)}`
}
