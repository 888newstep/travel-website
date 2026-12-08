import apiClient from '../utils/api'
import { DEFAULT_LIMIT_SMALL } from '../constants'

export interface Attraction {
  id?: number
  name: string
  cityId?: number
  description?: string
  address?: string
  rating?: number
  price?: number
  images?: string[]
  openingHours?: string
  contactInfo?: string
  tags?: string[]
  createTime?: string
  updateTime?: string
}

export interface AMapPlaceCandidate {
  poiId?: string
  name: string
  type?: string
  address?: string
  province?: string
  city?: string
  district?: string
  longitude: number
  latitude: number
  distanceMeters?: number
  imageUrl?: string
  source: 'amap'
}

export interface AMapPlaceSearchResponse {
  dataAvailable: boolean
  source: 'amap'
  keyword: string
  city: string
  page: number
  total: number
  items: AMapPlaceCandidate[]
  message?: string
}

export type AMapFacilityCategory = 'restaurant' | 'parking' | 'restroom' | 'transit'

export interface AMapNearbyFacilitiesResponse {
  dataAvailable: boolean
  source: 'amap'
  attractionId: number
  category: AMapFacilityCategory
  categoryLabel: string
  radiusMeters: number
  items: AMapPlaceCandidate[]
  message?: string
}

export interface AMapWeatherResponse {
  dataAvailable: boolean
  source: 'amap'
  attractionId: number
  city?: string
  weather?: string
  temperature?: number
  windDirection?: string
  windPower?: string
  humidity?: string
  message?: string
}

export interface AttractionDetail {
  id?: number
  name?: string
  description?: string
  address?: string
  rating?: number
  price?: number
  openingHours?: string
  contactInfo?: string
  images?: string[]
}

export interface AttractionReview {
  id?: number
  userId?: number
  username?: string
  userName?: string
  nickname?: string
  rating?: number
  content?: string
  comment?: string
  createTime?: string
  createdAt?: string
}

export interface NearbyAttraction {
  id?: number
  name?: string
  description?: string
  address?: string
  distance?: number
}

type UnknownRecord = Record<string, unknown>

/**
 * 后端 `attraction.images` 是 TEXT 列，存的是 JSON 数组字符串
 * （形如 `["https://...","https://..."]`），直接当数组用会拿到 undefined，
 * 前端图片就永远走缺省态。这里统一把三种形态（数组 / JSON 字符串 / 单张 URL）
 * 归一成 `string[]`，让所有调用点拿到的结构一致。
 */
function parseImages(value: unknown): string[] {
  if (Array.isArray(value)) {
    return value.filter((item): item is string => typeof item === 'string' && Boolean(item))
  }
  if (typeof value !== 'string') {
    return []
  }
  const text = value.trim()
  if (!text) {
    return []
  }
  if (text.startsWith('[')) {
    try {
      const parsed: unknown = JSON.parse(text)
      if (Array.isArray(parsed)) {
        return parsed.filter((item): item is string => typeof item === 'string' && Boolean(item))
      }
    } catch {
      // 解析失败按单张图片处理，至少不丢数据
    }
  }
  return [text]
}

function normalizeAttraction(value: unknown): Attraction {
  const source = (value && typeof value === 'object' ? value : {}) as UnknownRecord
  return {
    ...(source as unknown as Attraction),
    images: parseImages(source.images),
  }
}

function normalizeAttractions(value: unknown): Attraction[] {
  return Array.isArray(value) ? value.map(normalizeAttraction) : []
}

export const attractionApi = {
  getAttractions() {
    return apiClient.get<Attraction[]>('/attractions').then(normalizeAttractions)
  },

  /** 按城市取景点：实时页按用户所在城市自动加载，而不是让用户手输景点编号 */
  getAttractionsByCity(cityId: number) {
    return apiClient.get<Attraction[]>(`/attractions/city/${cityId}`).then(normalizeAttractions)
  },

  searchAttractions(keyword: string) {
    return apiClient
      .get<Attraction[]>('/attractions/search', {
        params: { keyword },
      })
      .then(normalizeAttractions)
  },

  searchExternalPlaces(keyword: string, city: string = '', page: number = 1) {
    return apiClient.get<AMapPlaceSearchResponse>('/attractions/external-search', {
      params: { keyword, city, page },
    })
  },

  getRecommendations(cityId: number, limit: number = DEFAULT_LIMIT_SMALL) {
    return apiClient
      .get<Attraction[]>('/attractions/recommend', {
        params: { cityId, limit },
      })
      .then(normalizeAttractions)
  },

  getAttractionDetail(id: number) {
    return apiClient.get<AttractionDetail>(`/attractions/detail/${id}`)
  },

  getAttractionImages(id: number) {
    return apiClient.get<string[]>(`/attractions/images/${id}`)
  },

  getAttractionReviews(id: number, page?: number, size?: number) {
    return apiClient.get<AttractionReview[]>(`/attractions/reviews/${id}`, {
      params: { page, size },
    })
  },

  getAttractionNearby(id: number) {
    return apiClient.get<NearbyAttraction[]>(`/attractions/${id}/nearby`)
  },

  getNearbyFacilities(id: number, category: AMapFacilityCategory = 'restaurant', radiusMeters: number = 1000) {
    return apiClient.get<AMapNearbyFacilitiesResponse>(`/attractions/${id}/nearby-facilities`, {
      params: { category, radiusMeters },
    })
  },

  getAttractionWeather(id: number) {
    return apiClient.get<AMapWeatherResponse>(`/attractions/${id}/weather`)
  },

  submitReview(attractionId: number, rating: number, content: string) {
    return apiClient.post<AttractionReview>(`/attractions/${attractionId}/review`, { rating, content })
  },
}
