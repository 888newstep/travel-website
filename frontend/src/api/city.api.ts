import apiClient from '../utils/api'

export interface City {
  id: number
  name: string
  country?: string
  province?: string
  description?: string
}

export interface NearestCity {
  cityId: number
  name: string
  province?: string | null
  /** AMAP=逆地理命中；NEAREST_CITY=逆地理不可用按坐标取最近城市中心；DEFAULT=兜底 */
  source: 'AMAP' | 'NEAREST_CITY' | 'DEFAULT' | string
  formattedAddress?: string | null
  distanceKm?: number | null
}

export const cityApi = {
  getCities() {
    return apiClient.get<City[]>('/cities')
  },

  /** 把浏览器定位到的经纬度解析成平台城市 */
  getNearestCity(longitude: number, latitude: number) {
    return apiClient.get<NearestCity>('/cities/nearest', { params: { longitude, latitude } })
  },
}
