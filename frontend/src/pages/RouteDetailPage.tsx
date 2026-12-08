import { Link, useNavigate, useParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { routeCrudApi, type RoutePlanDetail, type RoutePlanDay, type RoutePlanWeather } from '../api/route.api'
import { LoadingSpinner } from '../components/common/LoadingSpinner'
import { SearchEmptyState } from '../components/common/SearchFeedback'
import { useUserCity } from '../hooks/useUserCity'
import { withRequestTimeout } from '../lib/request'

const WEATHER_ICONS: Array<[RegExp, string]> = [
  [/雷/, '⛈️'],
  [/雪/, '❄️'],
  [/雨/, '🌧️'],
  [/雾|霾/, '🌫️'],
  [/阴/, '☁️'],
  [/多云/, '⛅'],
  [/晴/, '☀️'],
]

function weatherIcon(text?: string | null) {
  if (!text) {
    return '🌡️'
  }
  const matched = WEATHER_ICONS.find(([pattern]) => pattern.test(text))
  return matched ? matched[1] : '🌤️'
}

function formatMinutes(minutes: number) {
  if (!minutes) {
    return '0 分钟'
  }
  const hours = Math.floor(minutes / 60)
  const rest = minutes % 60
  if (!hours) {
    return `${rest} 分钟`
  }
  return rest ? `${hours} 小时 ${rest} 分钟` : `${hours} 小时`
}

function formatMoney(value?: number | null) {
  return `¥${Number(value || 0).toFixed(0)}`
}

function distanceSourceLabel(source: string) {
  if (source === 'ROAD_NETWORK') {
    return '真实路网里程'
  }
  if (source === 'HAVERSINE') {
    return '坐标直线估算（路网图未覆盖该城市）'
  }
  if (source === 'MIXED') {
    return '部分站间走真实路网，其余为直线估算'
  }
  return '暂无里程数据'
}

function WeatherPill({ weather }: { weather?: RoutePlanWeather | null }) {
  if (!weather) {
    return <span className="chip text-slate-400">暂无当日预报</span>
  }
  return (
    <span className="chip">
      {weatherIcon(weather.dayWeather)} {weather.dayWeather || '—'}
      {weather.dayTemp != null ? ` ${weather.dayTemp}°` : ''}
      {weather.nightTemp != null ? ` / ${weather.nightTemp}°` : ''}
    </span>
  )
}

function DayCard({ day }: { day: RoutePlanDay }) {
  return (
    <article className="metric-card">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <span className="rounded-full bg-sky-100 px-3 py-1 text-xs font-semibold text-sky-700">
            第 {day.dayNumber} 天
          </span>
          <WeatherPill weather={day.weather} />
        </div>
        <div className="flex flex-wrap gap-2 text-xs text-slate-400">
          {day.visits.length > 1 ? (
            <>
              <span className="chip">车程 {formatMinutes(day.travelMinutes)}</span>
              <span className="chip">{day.distanceKm.toFixed(1)} km</span>
            </>
          ) : (
            <span className="chip">{day.visits.length ? '单景点日，无站间车程' : '无景点安排'}</span>
          )}
          <span className="chip">预算 {formatMoney(day.budget?.total)}</span>
        </div>
      </div>

      {day.visits.length ? (
        <ol className="mt-5 space-y-4">
          {day.visits.map((visit) => (
            <li key={`${day.dayNumber}-${visit.order}-${visit.attractionId}`} className="relative pl-6">
              <span className="absolute left-0 top-1.5 h-2.5 w-2.5 rounded-full bg-sky-500" />
              <div className="flex flex-wrap items-baseline gap-2">
                <span className="font-mono text-sm font-semibold text-slate-900">{visit.arriveAt}</span>
                <span className="text-sm text-slate-400">到达</span>
                <span className="text-base font-medium text-slate-900">{visit.name}</span>
                {visit.rating ? <span className="text-xs text-amber-500">★ {visit.rating.toFixed(1)}</span> : null}
              </div>

              {visit.fromPrevious ? (
                <div className="mt-1 text-xs text-slate-400">
                  距上一站 {visit.fromPrevious.distanceKm.toFixed(1)} km · 约 {visit.fromPrevious.driveMinutes} 分钟
                  {visit.fromPrevious.source === 'HAVERSINE' ? '（直线估算）' : ''}
                </div>
              ) : (
                <div className="mt-1 text-xs text-slate-400">当天第一站</div>
              )}

              <div className="mt-1 flex flex-wrap gap-2 text-xs text-slate-400">
                <span className="chip">停留 {visit.stayMinutes} 分钟</span>
                <span className="chip">{visit.leaveAt} 离开</span>
                <span className="chip">门票 {visit.ticketPrice ? formatMoney(visit.ticketPrice) : '免费'}</span>
                {visit.openingHours ? <span className="chip">开放 {visit.openingHours}</span> : null}
              </div>
            </li>
          ))}
        </ol>
      ) : (
        <p className="mt-4 text-sm text-slate-400">这一天还没有安排景点，可作为机动时间或自由活动。</p>
      )}

      {day.warnings?.length ? (
        <ul className="mt-4 space-y-1 rounded-2xl bg-amber-50 px-4 py-3 text-xs leading-6 text-amber-700">
          {day.warnings.map((warning) => (
            <li key={warning}>· {warning}</li>
          ))}
        </ul>
      ) : null}
    </article>
  )
}

/**
 * 跨城接驳：用户所在城市与路线城市不一致时才出现。
 *
 * 自驾与公共交通来自高德路径规划（真实里程/耗时）；铁路车次与余票没有公开接口，
 * 这里只给 12306 官方查询深链，不编造车次，也不做网页抓取。
 */
function TransferCard({ routeId }: { routeId: number }) {
  const city = useUserCity()
  const transferQuery = useQuery({
    queryKey: ['routes', 'transfer', routeId, city.cityId],
    enabled: routeId > 0,
    retry: false,
    staleTime: 5 * 60_000,
    queryFn: () => withRequestTimeout(routeCrudApi.getRouteTransfer(routeId, city.cityId || undefined)),
  })

  const advice = transferQuery.data
  if (!advice?.crossCity) return null

  const stats: Array<[string, string, string]> = [
    ['自驾', advice.driveKm != null ? `${advice.driveKm} km` : '—', advice.driveMinutes != null ? formatMinutes(advice.driveMinutes) : '路径不可用'],
    ['公共交通', advice.transitMinutes != null ? formatMinutes(advice.transitMinutes) : '—', '含换乘，不含候车'],
    ['参考票价', advice.transitCost != null ? formatMoney(advice.transitCost) : '—', '高德公交口径'],
  ]

  return (
    <section className="mt-6 scenic-shell p-6 md:p-7">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <span className="section-kicker">跨城接驳</span>
          <h2 className="mt-2 text-lg font-semibold text-slate-900">
            {advice.fromCity} → {advice.toCity}
          </h2>
          <p className="mt-1 text-xs text-slate-500">
            自驾与公共交通由高德路径规划实时计算；铁路车次与余票不在本系统留存范围，按城市跳转 12306 官方查询。
          </p>
        </div>
        {advice.railQueryUrl ? (
          <a href={advice.railQueryUrl} target="_blank" rel="noreferrer" className="btn-secondary px-3 py-1.5 text-xs">
            查 12306 余票
          </a>
        ) : null}
      </div>
      <div className="mt-4 grid gap-3 sm:grid-cols-3">
        {stats.map(([label, value, caption]) => (
          <div key={label} className="metric-card">
            <div className="text-xs text-slate-500">{label}</div>
            <div className="mt-2 text-xl font-semibold text-slate-900">{value}</div>
            <div className="mt-1 text-xs text-slate-400">{caption}</div>
          </div>
        ))}
      </div>
      {advice.notes?.length ? (
        <div className="mt-4 space-y-1 text-xs leading-6 text-slate-400">
          {advice.notes.map((note) => (
            <p key={note}>· {note}</p>
          ))}
        </div>
      ) : null}
    </section>
  )
}

function DetailBody({ plan }: { plan: RoutePlanDetail }) {
  return (
    <>
      <section className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <div className="metric-card">
          <div className="text-xs uppercase tracking-wide text-slate-400">总里程</div>
          <div className="mt-2 text-2xl font-semibold text-slate-900">{plan.totals.distanceKm.toFixed(1)} km</div>
          <div className="mt-1 text-xs text-slate-400">{distanceSourceLabel(plan.distanceSource)}</div>
        </div>
        <div className="metric-card">
          <div className="text-xs uppercase tracking-wide text-slate-400">时间安排</div>
          <div className="mt-2 text-2xl font-semibold text-slate-900">{formatMinutes(plan.totals.visitMinutes)}</div>
          <div className="mt-1 text-xs text-slate-400">行车合计 {formatMinutes(plan.totals.travelMinutes)}</div>
        </div>
        <div className="metric-card">
          <div className="text-xs uppercase tracking-wide text-slate-400">人均预算</div>
          <div className="mt-2 text-2xl font-semibold text-slate-900">{formatMoney(plan.budget.total)}</div>
          <div className="mt-1 text-xs text-slate-400">
            门票 {formatMoney(plan.budget.tickets)} · 餐饮 {formatMoney(plan.budget.meals)} · 交通{' '}
            {formatMoney(plan.budget.transport)}
          </div>
        </div>
        <div className="metric-card">
          <div className="text-xs uppercase tracking-wide text-slate-400">行程规模</div>
          <div className="mt-2 text-2xl font-semibold text-slate-900">
            {plan.totals.attractions} 个景点 / {plan.durationDays} 天
          </div>
          <div className="mt-1 text-xs text-slate-400">每天 {plan.startTime} 出发</div>
        </div>
      </section>

      <TransferCard routeId={plan.routeId} />

      <section className="mt-8 space-y-5">
        {plan.days.map((day) => (
          <DayCard key={day.dayNumber} day={day} />
        ))}
      </section>

      {plan.notes?.length ? (
        <section className="mt-6 rounded-2xl bg-slate-50 px-5 py-4 text-xs leading-6 text-slate-500">
          {plan.notes.map((note) => (
            <p key={note}>· {note}</p>
          ))}
        </section>
      ) : null}
    </>
  )
}

export function RouteDetailPage() {
  const params = useParams()
  const navigate = useNavigate()
  const routeId = Number(params.id)
  const validId = Number.isFinite(routeId) && routeId > 0

  const planQuery = useQuery({
    queryKey: ['routes', 'plan', routeId],
    enabled: validId,
    retry: false,
    queryFn: () => withRequestTimeout(routeCrudApi.getRoutePlan(routeId)),
  })

  if (!validId) {
    return (
      <div className="app-container pb-16 pt-6">
        <SearchEmptyState
          message="路线编号不正确。"
          actionLabel="回到路线列表"
          onAction={() => navigate('/routes')}
        />
      </div>
    )
  }

  return (
    <div className="app-container pb-16 pt-4 md:pt-6">
      <section className="scenic-shell p-6 md:p-8">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <Link to="/routes" className="text-xs text-slate-400 hover:text-slate-600">
              ← 返回路线列表
            </Link>
            <h1 className="mt-2 text-2xl font-semibold text-slate-900">
              {planQuery.data?.title || '路线行程安排'}
            </h1>
            <p className="mt-1 text-sm text-slate-500">
              {planQuery.data?.cityName ? `${planQuery.data.cityName} · ` : ''}
              {planQuery.data?.difficulty ? `${planQuery.data.difficulty} · ` : ''}
              每日时间轴、站间距离、天气与预算都由后端算法现算
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <Link to="/profile" className="btn-secondary">
              我的路线
            </Link>
            <Link to="/ai-chat" className="btn-primary">
              让 AI 再改改
            </Link>
          </div>
        </div>
      </section>

      <section className="mt-6">
        {planQuery.isLoading ? (
          <div className="scenic-shell p-10">
            <LoadingSpinner />
          </div>
        ) : planQuery.isError ? (
          <div className="scenic-shell p-6">
            <SearchEmptyState
              message="行程计划加载失败，可能是这条路线还没有绑定景点或网络超时。"
              actionLabel="重试"
              onAction={() => void planQuery.refetch()}
            />
          </div>
        ) : planQuery.data ? (
          <DetailBody plan={planQuery.data} />
        ) : null}
      </section>
    </div>
  )
}
