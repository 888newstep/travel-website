import { useMemo } from 'react'
import { useQuery } from '@tanstack/react-query'
import { attractionApi, type Attraction } from '../../api/attraction.api'
import { realtimeApi, type AttractionRealtimeStatus, type AttractionWarning } from '../../api/realtime.api'
import { useUserCity } from '../../hooks/useUserCity'
import { LoadingSpinner } from '../common/LoadingSpinner'
import { CROWD_LEVEL_MEDIUM, DEFAULT_SYNC_MINUTES } from '../../constants'

const CROWD_LABEL: Record<number, { text: string; className: string }> = {
  1: { text: '空闲', className: 'bg-emerald-100 text-emerald-700' },
  2: { text: '较空', className: 'bg-emerald-50 text-emerald-600' },
  3: { text: '适中', className: 'bg-amber-100 text-amber-700' },
  4: { text: '拥挤', className: 'bg-orange-100 text-orange-700' },
  5: { text: '爆满', className: 'bg-rose-100 text-rose-700' },
}

function crowdBadge(level?: number) {
  const info = CROWD_LABEL[level ?? 0] ?? { text: '无数据', className: 'bg-slate-100 text-slate-500' }
  return <span className={`rounded-full px-2.5 py-1 text-xs font-medium ${info.className}`}>{info.text}</span>
}

function formatUpdated(value?: string) {
  if (!value) return '—'
  const time = new Date(value)
  if (Number.isNaN(time.getTime())) return value
  const minutes = Math.max(0, Math.round((Date.now() - time.getTime()) / 60000))
  return minutes < 1 ? '刚刚' : `${minutes} 分钟前`
}

interface Row {
  attraction: Attraction
  status?: AttractionRealtimeStatus
  warn?: AttractionWarning
}

/**
 * 本城实时概览。
 *
 * 改造前这一页要求用户手动输入"景点编号"才能查到任何东西，四个指标恒为 0 —— 那是
 * 开发者视角的交互。现在改成：按用户所在城市自动加载景点，批量取实时快照后直接呈现，
 * 手输编号只作为高级查询保留。
 */
export function CityRealtimeOverview() {
  const city = useUserCity()

  const attractionsQuery = useQuery({
    queryKey: ['realtime', 'city-attractions', city.cityId],
    queryFn: () => attractionApi.getAttractionsByCity(city.cityId),
    staleTime: 60_000,
  })

  const attractions = useMemo(() => attractionsQuery.data ?? [], [attractionsQuery.data])
  const ids = useMemo(
    () => attractions.slice(0, 30).map((item) => Number(item.id)).filter((id) => Number.isFinite(id)),
    [attractions],
  )

  const statusQuery = useQuery({
    queryKey: ['realtime', 'batch', city.cityId, ids.join(',')],
    enabled: ids.length > 0,
    queryFn: () => realtimeApi.getBatchRealtimeStatusQuery(ids),
  })

  const warnsQuery = useQuery({
    queryKey: ['realtime', 'warns'],
    queryFn: () => realtimeApi.getActiveWarns(),
  })

  const needSyncQuery = useQuery({
    queryKey: ['realtime', 'need-sync', DEFAULT_SYNC_MINUTES],
    queryFn: () => realtimeApi.getNeedSyncStatus(DEFAULT_SYNC_MINUTES),
  })

  const statusMap = useMemo(() => {
    const map = new Map<number, AttractionRealtimeStatus>()
    ;(statusQuery.data ?? []).forEach((item) => {
      if (item?.attractionId != null) map.set(Number(item.attractionId), item)
    })
    return map
  }, [statusQuery.data])

  const cityIds = useMemo(() => new Set(ids), [ids])

  const rows: Row[] = useMemo(() => {
    const warnMap = new Map<number, AttractionWarning>()
    ;(warnsQuery.data ?? []).forEach((item) => {
      if (item?.attractionId != null && !warnMap.has(Number(item.attractionId))) {
        warnMap.set(Number(item.attractionId), item)
      }
    })
    return attractions
      .map((attraction) => ({
        attraction,
        status: statusMap.get(Number(attraction.id)),
        warn: warnMap.get(Number(attraction.id)),
      }))
      .sort((left, right) => (right.status?.crowdLevel ?? 0) - (left.status?.crowdLevel ?? 0))
      .slice(0, 12)
  }, [attractions, statusMap, warnsQuery.data])

  // 五个指标统一用「本城」口径，避免出现「本城景点 9 / 待同步 67」这种跨口径混排
  const withSnapshot = ids.filter((id) => statusMap.has(id)).length
  const crowdedInCity = ids.filter((id) => (statusMap.get(id)?.crowdLevel ?? 0) >= CROWD_LEVEL_MEDIUM).length
  const warnsInCity = (warnsQuery.data ?? []).filter((item) => cityIds.has(Number(item.attractionId))).length
  const needSyncInCity = (needSyncQuery.data ?? []).filter((item) => cityIds.has(Number(item.attractionId))).length
  const stats: Array<[string, number, string]> = [
    ['本城景点', attractions.length, `${city.name}范围内`],
    [
      '有实时快照',
      withSnapshot,
      attractions.length ? `覆盖 ${Math.round((withSnapshot / attractions.length) * 100)}%` : '暂无景点',
    ],
    ['拥挤景点', crowdedInCity, `拥挤度 ≥ ${CROWD_LEVEL_MEDIUM}`],
    ['活动预警', warnsInCity, `${city.name}范围内`],
    ['待同步项', needSyncInCity, `超 ${DEFAULT_SYNC_MINUTES} 分钟未更新`],
  ]

  const loading = attractionsQuery.isLoading || statusQuery.isLoading
  const failed = attractionsQuery.isError || statusQuery.isError

  return (
    <section className="scenic-shell p-6 md:p-8">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <span className="section-kicker">本城实时</span>
          <h2 className="mt-3 section-heading">{city.name} · 景点客流与天气</h2>
          <p className="mt-2 section-subtitle">
            按你所在城市自动加载，拥挤度高的排在前面；数据为演示环境的模拟采集，每 {DEFAULT_SYNC_MINUTES} 分钟刷新一次。
          </p>
        </div>
        <button
          type="button"
          className="btn-secondary px-3 py-1.5 text-xs"
          onClick={() => {
            void attractionsQuery.refetch()
            void statusQuery.refetch()
            void warnsQuery.refetch()
            void needSyncQuery.refetch()
          }}
        >
          刷新快照
        </button>
      </div>

      <div className="mt-6 grid gap-3 sm:grid-cols-3 xl:grid-cols-5">
        {stats.map(([label, value, caption]) => (
          <div key={label} className="metric-card">
            <div className="text-xs text-slate-500">{label}</div>
            <div className="mt-2 text-2xl font-semibold text-slate-900">{value}</div>
            <div className="mt-1 text-xs text-slate-400">{caption}</div>
          </div>
        ))}
      </div>

      {loading ? (
        <div className="mt-6">
          <LoadingSpinner />
        </div>
      ) : failed ? (
        <p className="mt-6 text-sm text-slate-500">实时数据加载失败，请稍后刷新重试。</p>
      ) : rows.length ? (
        <div className="mt-6 overflow-x-auto">
          <table className="w-full min-w-[720px] text-left text-sm">
            <thead className="text-xs uppercase tracking-wide text-slate-400">
              <tr>
                <th className="py-2">景点</th>
                <th className="py-2">拥挤度</th>
                <th className="py-2">在场人数</th>
                <th className="py-2">天气</th>
                <th className="py-2">更新</th>
                <th className="py-2">预警</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {rows.map((row) => (
                <tr key={row.attraction.id}>
                  <td className="py-3 font-medium text-slate-900">{row.attraction.name}</td>
                  <td className="py-3">{crowdBadge(row.status?.crowdLevel)}</td>
                  <td className="py-3 text-slate-600">
                    {row.status?.crowdCount != null ? `${row.status.crowdCount} 人` : '暂无快照'}
                  </td>
                  <td className="py-3 text-slate-600">
                    {row.status?.weather
                      ? `${row.status.weather} ${row.status.temperature ?? ''}°`
                      : '—'}
                  </td>
                  <td className="py-3 text-slate-500">{formatUpdated(row.status?.updateTime ?? row.status?.syncTime)}</td>
                  <td className="py-3">
                    {row.warn ? (
                      <span className="rounded-full bg-amber-100 px-2 py-1 text-xs text-amber-700">{row.warn.warnMessage}</span>
                    ) : (
                      <span className="text-xs text-slate-400">—</span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : (
        <p className="mt-6 text-sm text-slate-500">该城市暂无可展示的景点数据。</p>
      )}
    </section>
  )
}
