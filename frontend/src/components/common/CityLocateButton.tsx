import { useState } from 'react'
import { locateUserCity, useUserCity } from '../../hooks/useUserCity'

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
      <button type="button" className="btn-secondary px-3 py-1.5 text-xs" onClick={handleLocate} disabled={locating}>
        {locating ? '定位中…' : '使用当前位置'}
      </button>
      {message ? (
        <span className={`text-xs ${failed ? 'text-amber-600' : 'text-emerald-600'}`}>{message}</span>
      ) : null}
    </div>
  )
}
