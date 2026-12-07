import apiClient from '../utils/api'

export interface City {
  id: number
  name: string
  country?: string
  province?: string
  description?: string
}

export const cityApi = {
  getCities() {
    return apiClient.get<City[]>('/cities')
  },
}
