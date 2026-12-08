import { useSyncExternalStore } from 'react'
import { cityApi, type NearestCity } from '../api/city.api'
import { DEFAULT_CITY_ID } from '../constants'

/** 用户所在城市：定位来源 + 结果。坐标本身不落库也不持久化。 */
export interface UserCity {
  cityId: number
  name: string
  source: 'DEFAULT' | 'AMAP' | 'NEAREST_CITY' | 'MANUAL'
  formattedAddress?: string | null
  province?: string | null
}

const STORAGE_KEY = 'travel.userCity'
const DEFAULT_CITY: UserCity = { cityId: DEFAULT_CITY_ID, name: '北京', source: 'DEFAULT' }

/**
 * 城市状态放在模块级 + useSyncExternalStore，而不是每个页面各持一份 useState。
 *
 * 原因：定位一次之后，首页、景点页、美食页、路线页要同时切换城市；
 * 如果各自 useState，切换城市后只有当前页生效，来回跳转又会看到旧的北京数据。
 */
let currentCity: UserCity = readStoredCity()
const listeners = new Set<() => void>()

function readStoredCity(): UserCity {
  if (typeof window === 'undefined') {
    return DEFAULT_CITY
  }
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY)
    if (!raw) {
      return DEFAULT_CITY
    }
    const parsed = JSON.parse(raw) as UserCity
    if (!parsed || typeof parsed.cityId !== 'number' || !parsed.name) {
      return DEFAULT_CITY
    }
    return parsed
  } catch {
    return DEFAULT_CITY
  }
}

function publish(next: UserCity) {
  currentCity = next
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(next))
  } catch {
    // 隐私模式下 localStorage 可能不可写，退化为内存态
  }
  listeners.forEach((listener) => listener())
}

function subscribe(listener: () => void) {
  listeners.add(listener)
  return () => listeners.delete(listener)
}

function getSnapshot() {
  return currentCity
}

/** 手动切换城市（下拉选择） */
export function setUserCityManually(cityId: number, name: string) {
  publish({ cityId, name, source: 'MANUAL' })
}

/** 恢复默认城市 */
export function resetUserCity() {
  publish(DEFAULT_CITY)
}

export function getCurrentUserCity(): UserCity {
  return currentCity
}

/**
 * 请求浏览器定位并解析成平台城市。
 *
 * 只有用户明确点击才会触发——不做打开页面就弹权限的做法。
 * 拒绝授权、超时、逆地理不可用都只返回错误文案，城市保持原值。
 */
/** 浏览器只允许在安全上下文（HTTPS 或 localhost）里取定位。 */
export function canUseGeolocation(): boolean {
  if (typeof window === 'undefined' || typeof navigator === 'undefined' || !navigator.geolocation) {
    return false
  }
  const host = window.location.hostname
  const localHost = host === 'localhost' || host === '127.0.0.1' || host === '[::1]' || host === '::1'
  return window.isSecureContext || localHost
}

function geolocationFailureMessage(code?: number): string {
  switch (code) {
    case 1:
      return '你拒绝了定位授权，可手动选择城市，或在浏览器地址栏左侧重新允许定位'
    case 2:
      return '浏览器拿不到你的位置（系统定位关闭或网络定位不可用），可手动选择城市'
    case 3:
      return '定位超时，可再试一次或手动选择城市'
    default:
      return '定位未成功，可手动选择城市'
  }
}

export async function locateUserCity(): Promise<{ ok: boolean; message: string }> {
  if (typeof navigator === 'undefined' || !navigator.geolocation) {
    return { ok: false, message: '当前浏览器不支持定位，请手动选择城市' }
  }

  // 用 HTTP + 公网 IP 打开站点时浏览器直接拒绝（uncaught 之前用户只看到「可能被拒绝或超时」，
  // 根本猜不到是协议问题）。这里先判安全上下文，把原因说清楚。
  if (!canUseGeolocation()) {
    return {
      ok: false,
      message: '当前页面是 HTTP 地址，浏览器禁止定位；换成 HTTPS 访问，或直接手动选择城市',
    }
  }

  const result = await new Promise<{ position: GeolocationPosition | null; code?: number }>((resolve) => {
    navigator.geolocation.getCurrentPosition(
      (value) => resolve({ position: value }),
      (error) => resolve({ position: null, code: error.code }),
      { enableHighAccuracy: false, timeout: 8000, maximumAge: 10 * 60 * 1000 },
    )
  })

  const position = result.position
  if (!position) {
    return { ok: false, message: geolocationFailureMessage(result.code) }
  }

  try {
    const nearest: NearestCity = await cityApi.getNearestCity(
      position.coords.longitude,
      position.coords.latitude,
    )
    if (!nearest || !nearest.cityId) {
      return { ok: false, message: '暂时无法识别所在城市，可手动选择' }
    }
    publish({
      cityId: nearest.cityId,
      name: nearest.name,
      source: (nearest.source as UserCity['source']) || 'AMAP',
      formattedAddress: nearest.formattedAddress ?? null,
      province: nearest.province ?? null,
    })
    const suffix = nearest.source === 'NEAREST_CITY' ? '（按坐标就近匹配）' : ''
    return { ok: true, message: `已定位到${nearest.name}${suffix}` }
  } catch {
    return { ok: false, message: '城市解析失败，可手动选择城市' }
  }
}

export function useUserCity() {
  const city = useSyncExternalStore(subscribe, getSnapshot, () => DEFAULT_CITY)
  return city
}
