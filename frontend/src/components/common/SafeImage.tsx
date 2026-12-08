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

/** 走服务端代理的图片前缀（带本地缓存 + 强缓存头，见后端 MediaProxyController） */
const MEDIA_PROXY_PATH = '/api/attractions/media/image?src='

/** 与后端 travel.media.allowed-hosts 保持一致；不在名单里的外链原样加载，避免代理 400 变成破图 */
const PROXIED_HOSTS = [
  'picsum.photos',
  'fastly.picsum.photos',
  'images.unsplash.com',
  // 高德 POI 实拍图（景点真实数据补全后图片走这里）
  'store.is.autonavi.com',
  'aos-comment.amap.com',
]

/**
 * 把外部图片地址改写成服务端代理地址。
 *
 * 背景：种子数据的图片指向 picsum.photos，它 302 到 fastly 海外节点，国内单张 1s+，
 * 一屏二十张就是十几秒。服务端做一次拉取 + 落盘后，后续请求都是本机直出。
 *
 * 只改写 http(s) 外链；已经是本站路径（含 /api/）、data:、blob: 的原样返回。
 */
export function resolveImageSrc(src?: string | null): string {
  if (!src) {
    return ''
  }
  const trimmed = src.trim()
  if (!/^https?:\/\//i.test(trimmed)) {
    return trimmed
  }
  try {
    const host = new URL(trimmed).hostname.toLowerCase()
    if (!PROXIED_HOSTS.includes(host)) {
      return trimmed
    }
  } catch {
    return trimmed
  }
  return `${MEDIA_PROXY_PATH}${encodeURIComponent(trimmed)}`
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
      src={resolveImageSrc(src)}
      alt={alt}
      loading={loading}
      decoding="async"
      className={className}
      onError={() => setFailed(true)}
    />
  )
}
