import { useEffect, useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { SafeImage } from '../components/common/SafeImage'
import { attractionApi, type Attraction } from '../api/attraction.api'
import { noteApi, type TravelNote } from '../api/note.api'
import { routeCrudApi, type Route } from '../api/route.api'
import { LoadingSpinner } from '../components/common/LoadingSpinner'
import { TEXT } from '../constants'
import { useUserCity } from '../hooks/useUserCity'
import { CityLocateButton } from '../components/common/CityLocateButton'

function firstImage(item: Attraction) {
  return Array.isArray(item.images) ? item.images[0] || '' : ''
}

export function HomePage() {
  const userCity = useUserCity()
  const [loading, setLoading] = useState(true)
  const [attractions, setAttractions] = useState<Attraction[]>([])
  const [routes, setRoutes] = useState<Route[]>([])
  const [totalRoutes, setTotalRoutes] = useState<number | null>(null)
  const [notes, setNotes] = useState<TravelNote[]>([])
  const [recommended, setRecommended] = useState<Attraction[]>([])

  useEffect(() => {
    let active = true
    Promise.allSettled([
      attractionApi.getAttractions(),
      routeCrudApi.getRoutesByCity(userCity.cityId),
      noteApi.getLatestNotes(4),
      attractionApi.getRecommendations(userCity.cityId, 6),
      routeCrudApi.getStatsSummary(),
    ]).then(([a, r, n, rec, routeTotal]) => {
      if (!active) return
      setAttractions(a.status === 'fulfilled' && Array.isArray(a.value) ? a.value : [])
      setRoutes(r.status === 'fulfilled' && Array.isArray(r.value) ? r.value : [])
      setNotes(n.status === 'fulfilled' && Array.isArray(n.value) ? n.value : [])
      setRecommended(rec.status === 'fulfilled' && Array.isArray(rec.value) ? rec.value : [])
      setTotalRoutes(routeTotal.status === 'fulfilled' ? routeTotal.value?.totalRoutes ?? null : null)
      setLoading(false)
    })
    return () => {
      active = false
    }
  }, [userCity.cityId])

  const stats = useMemo(
    () => [
      ['景点', attractions.length, '灵感来源'],
      ['路线', totalRoutes ?? routes.length, '行程参考'],
      ['游记', notes.length, '真实体验'],
    ],
    [attractions.length, routes.length, notes.length, totalRoutes],
  )

  return (
    <div className="app-container pb-16 pt-4 md:pt-6">
      <section className="scenic-shell edge-glow animate-slide-up px-6 py-7 sm:px-8 sm:py-8">
        <div className="scenic-orb scenic-orb-sky -left-16 top-8 h-40 w-40" />
        <div className="scenic-orb scenic-orb-emerald right-0 top-0 h-48 w-48" />
        <div className="relative">
          <div className="max-w-3xl">
            <span className="section-kicker">智慧旅行</span>
            <div className="mt-3 flex flex-wrap gap-2">
              <span className="chip">旅游灵感</span>
              <span className="chip">路线整理</span>
              <span className="chip">Edge 友好</span>
            </div>
            <h1 className="mt-4 text-3xl font-semibold tracking-tight text-slate-900 md:text-5xl">
              从灵感出发，轻松拼出你的旅行路线
            </h1>
            <p className="mt-4 max-w-2xl text-sm leading-7 text-slate-600 md:text-base">
              把景点、路线、游记和 AI 助手串在一起，帮助你更快完成一次可落地、可调整、可回看的旅行规划。
            </p>
            <div className="mt-6 flex flex-wrap gap-3">
              <Link to="/attractions" className="btn-primary">
                先看景点
              </Link>
              <Link to="/routes" className="btn-secondary">
                浏览路线
              </Link>
            </div>
            <div className="mt-4">
              <CityLocateButton />
            </div>
          </div>
          <div className="mt-8 grid gap-3 sm:grid-cols-3">
            {stats.map(([label, value, caption]) => (
              <div key={String(label)} className="metric-card">
                <div className="text-xs uppercase tracking-[0.18em] text-slate-400">{label}</div>
                <div className="mt-3 text-3xl font-semibold text-slate-900">{value}</div>
                <p className="mt-2 text-sm text-slate-500">{caption}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="mt-10">
        <div>
          <div className="mb-6 flex items-end justify-between gap-3">
            <div>
              <span className="section-kicker">精选景点</span>
              <h2 className="mt-3 section-heading">精选景点</h2>
              <p className="section-subtitle mt-2">优先看看适合本次出游节奏的热门推荐。</p>
            </div>
            <Link to="/attractions" className="feature-link">
              查看更多 →
            </Link>
          </div>
          {loading ? <LoadingSpinner /> : null}
          {!loading && recommended.length ? (
            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
              {recommended.map((item) => (
                <article
                  key={item.id}
                  className="scenic-shell-soft surface-card-hover flex flex-col overflow-hidden"
                >
                  <SafeImage
                    src={firstImage(item)}
                    alt={item.name}
                    className="h-44 w-full object-cover"
                    fallbackClassName="h-44 w-full"
                  />
                  <div className="flex flex-1 flex-col p-5">
                    <div className="flex items-center justify-between gap-3">
                      <h3 className="text-lg font-semibold text-slate-900">{item.name}</h3>
                      <span className="chip">推荐</span>
                    </div>
                    <p className="mt-3 line-clamp-2 text-sm leading-6 text-slate-500">
                      {item.description || TEXT.NO_DESCRIPTION}
                    </p>
                    <div className="mt-auto flex items-center justify-between pt-4 text-sm">
                      <span className="text-slate-400">{item.rating ? `⭐ ${item.rating}` : TEXT.NO_RATING}</span>
                      <Link to="/attractions" className="feature-link">
                        查看详情 →
                      </Link>
                    </div>
                  </div>
                </article>
              ))}
            </div>
          ) : null}
        </div>
      </section>

      <section className="mt-10">
        <div className="grid gap-8 lg:grid-cols-2">
          <div>
            <div className="mb-6 flex items-end justify-between gap-3">
              <div>
                <span className="section-kicker">推荐路线</span>
                <h2 className="mt-3 section-heading">推荐路线</h2>
              </div>
              <Link to="/routes" className="feature-link">
                查看更多 →
              </Link>
            </div>
            {!loading && routes.length ? (
              <div className="grid gap-4">
                {routes.slice(0, 4).map((item) => (
                  <div key={item.id} className="scenic-shell-soft surface-card-hover p-5">
                    <div className="flex items-start justify-between gap-3">
                      <div>
                        <div className="text-lg font-semibold text-slate-900">{item.title}</div>
                        <p className="mt-2 text-sm leading-6 text-slate-500">
                          {item.description || '这条路线暂时没有简介，可进入详情页继续查看完整信息。'}
                        </p>
                      </div>
                      <span className="chip">{item.durationDays ? `${item.durationDays} 天` : '未设置'}</span>
                    </div>
                  </div>
                ))}
              </div>
            ) : null}
          </div>
          <div>
            <div className="mb-6 flex items-end justify-between gap-3">
              <div>
                <span className="section-kicker">最新游记</span>
                <h2 className="mt-3 section-heading">最新游记</h2>
              </div>
              <Link to="/notes" className="feature-link">
                查看更多 →
              </Link>
            </div>
            {!loading && notes.length ? (
              <div className="grid gap-4">
                {notes.slice(0, 4).map((item) => (
                  <article key={item.id} className="scenic-shell-soft surface-card-hover p-5">
                    <div className="mb-3 flex items-center justify-between text-xs text-slate-400">
                      <span>{item.author || TEXT.ANONYMOUS}</span>
                      <span>点赞 {item.likes || 0}</span>
                    </div>
                    <h3 className="text-lg font-semibold text-slate-900">{item.title}</h3>
                    <p className="mt-3 line-clamp-3 text-sm leading-6 text-slate-500">
                      {item.excerpt || item.content || TEXT.NO_CONTENT}
                    </p>
                  </article>
                ))}
              </div>
            ) : null}
          </div>
        </div>
      </section>
    </div>
  )
}
