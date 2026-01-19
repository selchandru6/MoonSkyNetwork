import { reactive } from 'vue'

export const filterState = reactive({
  region: 'all',
  airline: 'all',
  aircraftType: 'all'
})
