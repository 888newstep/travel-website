import apiClient from '../utils/api'
import { DEFAULT_LIMIT_SMALL } from '../constants'

export interface RoutePlan {
  id?: number
  title: string
  userId?: number
  cityId?: number
  durationDays?: number
  preferences?: Record<string, unknown>
  constraints?: Record<string, unknown>
  createTime?: string
}

export interface RouteOptimizationSuggestion {
  id: number
  title: string
  description: string
  type: 'distance'
  message?: string
}

export interface RouteOptimizationHistory {
  routeId: number
  optimizationType: 'distance'
  description: string
  appliedAt: string
}

// 后端智能路线接口返回 SmartRouteItem，主键字段为 routeId；前端统一映射为 id
function normalizeSmartRoute<T>(item: T): T {
  if (item && typeof item === 'object' && !('id' in item) && 'routeId' in item) {
    const record = item as Record<string, unknown>
    return { ...record, id: record.routeId } as T
  }
  return item
}

export const intelligentRouteApi = {
  getPopularRoutes(cityId: number, days: number, limit: number = DEFAULT_LIMIT_SMALL) {
    return apiClient
      .get<RoutePlan[]>('/routes/smart/list', {
        params: { type: 'popular', cityId, days, limit },
      })
      .then((list) => (Array.isArray(list) ? list.map(normalizeSmartRoute) : list))
  },

  getSimilarRoutes(routeId: number, limit: number = DEFAULT_LIMIT_SMALL) {
    return apiClient.get<RoutePlan[]>(`/routes/smart/similar/${routeId}`, {
      params: { limit },
    })
  },

  getOptimizationSuggestions(routeId: number) {
    return apiClient.get<RouteOptimizationSuggestion[]>(`/route-optimization/suggestions/${routeId}`)
  },

  getOptimizationHistory(routeId: number) {
    return apiClient.get<RouteOptimizationHistory[]>(`/route-optimization/history/${routeId}`)
  },

  applyOptimizationSuggestion(routeId: number, suggestionId: number, suggestion: RouteOptimizationSuggestion) {
    return apiClient.post('/route-optimization/apply', { routeId, suggestionId, suggestion })
  },
}

export interface Route {
  id?: number
  title: string
  description?: string
  cityId?: number
  durationDays?: number
  difficulty?: string
  coverImage?: string
  userId?: number
  viewCount?: number
  likeCount?: number
  isPublic?: boolean
  createdAt?: string
  updatedAt?: string
}

export type RouteTrafficStatus = 'unknown' | 'light' | 'moderate' | 'heavy' | 'severe'

export interface RouteTrafficSegment {
  segmentId?: string
  fromAttractionId?: number
  toAttractionId?: number
  status: RouteTrafficStatus
  distanceMeters: number
  durationSeconds: number
}

export interface RouteTrafficResponse {
  routeId: number
  dataAvailable: boolean
  source: 'amap'
  totalDistanceMeters: number
  totalDurationSeconds: number
  segments: RouteTrafficSegment[]
  message?: string
}

export interface RoutePlanLeg {
  distanceKm: number
  driveMinutes: number
  source: 'ROAD_NETWORK' | 'HAVERSINE' | 'NO_COORDINATE' | string
}

export interface RoutePlanVisit {
  order: number
  attractionId: number
  name: string
  address?: string | null
  openingHours?: string | null
  arriveAt: string
  leaveAt: string
  stayMinutes: number
  ticketPrice: number
  rating?: number | null
  fromPrevious?: RoutePlanLeg | null
}

export interface RoutePlanWeather {
  date: string
  week?: string | null
  dayWeather?: string | null
  nightWeather?: string | null
  dayTemp?: number | null
  nightTemp?: number | null
  wind?: string | null
}

export interface RoutePlanBudget {
  tickets: number
  meals: number
  transport: number
  total: number
}

export interface RoutePlanDay {
  dayNumber: number
  weather?: RoutePlanWeather | null
  distanceKm: number
  travelMinutes: number
  visitMinutes: number
  budget: RoutePlanBudget
  visits: RoutePlanVisit[]
  warnings: string[]
}

export interface RoutePlanDetail {
  routeId: number
  title: string
  cityName?: string | null
  durationDays: number
  difficulty?: string | null
  startTime: string
  distanceSource: 'ROAD_NETWORK' | 'HAVERSINE' | 'MIXED' | 'NONE' | string
  budget: RoutePlanBudget
  totals: {
    distanceKm: number
    travelMinutes: number
    visitMinutes: number
    attractions: number
  }
  weather: RoutePlanWeather[]
  days: RoutePlanDay[]
  notes: string[]
}

/**
 * 跨城接驳建议：只含能算出来的数据（自驾/公共交通），车次与余票走 12306 官方深链。
 */
export interface RouteTransferAdvice {
  crossCity: boolean
  fromCity?: string | null
  toCity?: string | null
  driveKm?: number | null
  driveMinutes?: number | null
  transitMinutes?: number | null
  transitCost?: number | null
  railQueryUrl?: string | null
  notes: string[]
}

export const routeCrudApi = {
  getRoute(id: number) {
    return apiClient.get<Route>(`/routes/${id}`)
  },

  getStatsSummary() {
    return apiClient.get<{ totalRoutes: number }>('/routes/stats/summary')
  },

  getRoutePlan(id: number) {
    return apiClient.get<RoutePlanDetail>(`/routes/${id}/plan`)
  },

  /** 跨城接驳：fromCityId 由 useUserCity 提供，为空时后端按同城处理 */
  getRouteTransfer(id: number, fromCityId?: number) {
    return apiClient.get<RouteTransferAdvice>(`/routes/${id}/transfer`, {
      params: fromCityId ? { fromCityId } : {},
    })
  },

  getRouteTraffic(id: number) {
    return apiClient.get<RouteTrafficResponse>(`/routes/${id}/traffic`)
  },

  getMyRoutes(userId: number) {
    return apiClient.get<Route[]>('/routes/my', {
      params: { userId },
    })
  },

  searchRoutes(title: string) {
    return apiClient.get<Route[]>('/routes/search', {
      params: { title },
    })
  },

  getRoutesByCity(cityId: number) {
    return apiClient.get<Route[]>(`/routes/city/${cityId}`)
  },
}
