import { useEffect, useState } from 'react'

interface SafeImageProps {
  src?: string | null
  alt: string
  /** 图片本身的样式（尺寸/圆角/object-fit 由调用方决定） */
  className?: string
  /** 占位块样式，默认沿用图片尺寸 */
  fallbackClassName?: string
  /** 占位块里显示的文字，默认取 alt 首字 */
  fallbackLabel?: string
  /** 占位块色调：sky / emerald / amber / rose / slate */
  fallbackTone?: 'sky' | 'emerald' | 'amber' | 'rose' | 'slate'
  loading?: 'lazy' | 'eager'
}

const TONE: Record<NonNullable<SafeImageProps['fallbackTone']>, string> = {
  sky: 'from-sky-100 via-white to-blue-50 text-sky-400',
  emerald: 'from-emerald-100 via-white to-teal-50 text-emerald-400',
  amber: 'from-amber-100 via-white to-orange-50 text-amber-500',
  rose: 'from-rose-100 via-white to-pink-50 text-rose-400',
  slate: 'from-slate-100 via-white to-slate-50 text-slate-400',
}

/**
 * 带兜底的图片组件。
 *
 * 背景：种子数据与第三方数据源里的图片地址可能失效（域名不存在 / 404 / 防盗链），
 * 直接渲染 `<img>` 会让用户看到浏览器默认的破图图标 + 溢出的 alt 文本，观感极差。
 *
 * 行为：加载成功显示图片；加载失败或未提供 src 时，渲染同尺寸的渐变占位块，
 * 中间显示 alt 首字，让「缺图」看起来是设计的一部分，而不是故障。
 */
export function SafeImage({
  src,
  alt,
  className = '',
  fallbackClassName,
  fallbackLabel,
  fallbackTone = 'sky',
  loading = 'lazy',
}: SafeImageProps) {
  const [failed, setFailed] = useState(false)

  // src 变化时重置失败状态，避免列表替换后沿用旧的兜底
  useEffect(() => {
    setFailed(false)
  }, [src])

  const placeholderClass = fallbackClassName ?? className
  const label = (fallbackLabel ?? alt ?? '').trim().slice(0, 1)

  if (!src || failed) {
    return (
      <div
        role="img"
        aria-label={alt}
        className={`flex items-center justify-center bg-gradient-to-br ${TONE[fallbackTone]} ${placeholderClass}`}
      >
        <span className="select-none text-2xl font-semibold tracking-wide opacity-70">{label || '·'}</span>
      </div>
    )
  }

  return (
    <img
      src={src}
      alt={alt}
      loading={loading}
      className={className}
      onError={() => setFailed(true)}
    />
  )
}
