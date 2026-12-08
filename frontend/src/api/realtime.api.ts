import apiClient from '../utils/api'
import { DEFAULT_SYNC_MINUTES } from '../constants'

export interface AttractionRealtimeStatus {
  id?: number
  attractionId: number
  crowdCount?: number
  waitTime?: number
  crowdLevel?: number
  status?: string
  temperature?: number
  weather?: string
  openStatus?: boolean
  lastUpdateTime?: string
  updateTime?: string
  syncTime?: string
}

export interface AttractionWarning {
  warnId: string
  attractionId: number
  warnType: string
  warnLevel: '严重' | '较高' | '一般'
  warnMessage: string
  createTime?: string
  status: 'active'
}

export const realtimeApi = {
  getAttractionRealtimeStatus(attractionId: number) {
    return apiClient.get<AttractionRealtimeStatus>(`/realtime-status/attraction/${attractionId}`)
  },

  /** 批量查询（GET 形态，公开可读，实时页自动加载用这个；上限 50 个 id） */
  getBatchRealtimeStatusQuery(attractionIds: number[]) {
    return apiClient.get<AttractionRealtimeStatus[]>('/realtime-status/batch', {
      params: { ids: attractionIds.join(',') },
    })
  },

  getBatchRealtimeStatus(attractionIds: number[]) {
    return apiClient.post<AttractionRealtimeStatus[]>('/realtime-status/batch', attractionIds)
  },

  getNeedSyncStatus(minutes: number = DEFAULT_SYNC_MINUTES) {
    return apiClient.get<AttractionRealtimeStatus[]>('/realtime-status/need-sync', {
      params: { minutes },
    })
  },

  getActiveWarns() {
    return apiClient.get<AttractionWarning[]>('/realtime-status/warns')
  },

  getCrowdedAttractions(minCrowdLevel: number) {
    return apiClient.get<AttractionRealtimeStatus[]>('/realtime-status/crowded', {
      params: { minCrowdLevel },
    })
  },
}
