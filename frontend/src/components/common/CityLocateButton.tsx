import { useState } from 'react'
import { canUseGeolocation, locateUserCity, useUserCity } from '../../hooks/useUserCity'

/**
 * 当前城市 + 定位入口。
 *
 * 定位是敏感能力，所以只做"用户点了才定位"：不自动弹权限、不持久化坐标。
 * 失败时给一句人话提示，城市保持原值，不影响页面继续用默认城市。
 */
export function CityLocateButton({ className = '' }: { className?: string }) {
  const city = useUserCity()
  const [locating, setLocating] = useState(false)
  const [message, setMessage] = useState<string | null>(null)
  const [failed, setFailed] = useState(false)
  // 打开页面时就判定一次：HTTP 页面下 geolocation 一定失败，没必要等用户点了才报错
  const secure = canUseGeolocation()

  const handleLocate = async () => {
    setLocating(true)
    setMessage(null)
    const result = await locateUserCity()
    setFailed(!result.ok)
    setMessage(result.message)
    setLocating(false)
  }

  return (
    <div className={`flex flex-wrap items-center gap-2 ${className}`}>
      <span className="chip">当前城市 · {city.name}</span>
      <button
        type="button"
        className="btn-secondary px-3 py-1.5 text-xs disabled:cursor-not-allowed disabled:opacity-60"
        onClick={handleLocate}
        // 非安全上下文（HTTP + 公网 IP）下浏览器必然拒绝，别让用户白点
        disabled={locating || !secure}
        title={secure ? '使用浏览器定位确定所在城市' : '当前是 HTTP 地址，浏览器禁止定位；请改用 HTTPS 或手动选择城市'}
      >
        {locating ? '定位中…' : '使用当前位置'}
      </button>
      {!secure ? (
        <span className="text-xs text-amber-600">{'当前是 HTTP 地址，浏览器不允许定位；请手动选择城市'}</span>
      ) : message ? (
        <span className={`text-xs ${failed ? 'text-amber-600' : 'text-emerald-600'}`}>{message}</span>
      ) : null}
    </div>
  )
}
