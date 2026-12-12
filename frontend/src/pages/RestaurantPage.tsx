import { useEffect, useMemo, useState, type CSSProperties, type ReactNode } from 'react'
import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { CuisineBanner } from '../components/restaurant/CuisineBanner'
import { SafeImage } from '../components/common/SafeImage'
import { cityApi } from '../api/city.api'
import { restaurantApi, type Restaurant } from '../api/restaurant.api'
import { LoadingSpinner } from '../components/common/LoadingSpinner'
import { useUserCity, setUserCityManually } from '../hooks/useUserCity'
import { CityLocateButton } from '../components/common/CityLocateButton'

function formatCost(value?: number) {
  if (!value) return '\u672a\u63d0\u4f9b'
  return `\u00a5${value}/\u4eba`
}

function getTopCuisineTypes(restaurants: Restaurant[]) {
  const counts = new Map<string, number>()

  restaurants.forEach((item) => {
    const type = item.cuisineType?.trim()
    if (!type) return
    counts.set(type, (counts.get(type) || 0) + 1)
  })

  return Array.from(counts.entries())
    .sort((a, b) => b[1] - a[1])
    .slice(0, 4)
    .map(([name]) => name)
}

/**
 * 解析营业时间，支持三种真实数据格式：
 *   "11:00-22:00"               单段
 *   "11:00-14:00,17:00-21:00"   午休分段
 *   "11:00-次日2:00"            跨夜
 *
 * 解析不出来（空值、只有"全天"之类）返回 null，由调用方决定保留而不是当成"已打烊"。
 */
function parseOpenRanges(raw?: string): Array<[number, number]> {
  if (!raw) return []
  const ranges: Array<[number, number]> = []
  const pattern = /(\d{1,2}):(\d{2})\s*[-–~至]\s*(次日)?\s*(\d{1,2}):(\d{2})/g
  let match: RegExpExecArray | null
  while ((match = pattern.exec(raw)) !== null) {
    const start = Number(match[1]) * 60 + Number(match[2])
    let end = Number(match[4]) * 60 + Number(match[5])
    if (match[3]) end += 24 * 60
    ranges.push([start, end])
  }
  return ranges
}

function isOpenNow(raw?: string, now: Date = new Date()): boolean | null {
  const ranges = parseOpenRanges(raw)
  if (!ranges.length) return null
  const minutes = now.getHours() * 60 + now.getMinutes()
  return ranges.some(([start, end]) => {
    if (end > 24 * 60) {
      // 跨夜：当晚 start 之后，或凌晨到 end-24h 之前
      return minutes >= start || minutes <= end - 24 * 60
    }
    return minutes >= start && minutes <= end
  })
}

function SectionHeader({ title, description, action }: { title: string; description: string; action?: ReactNode }) {
  return (
    <div className="mb-4 flex items-start justify-between gap-3">
      <div>
        <h2 className="text-lg font-semibold text-slate-900">{title}</h2>
        <p className="mt-1 text-sm text-slate-500">{description}</p>
      </div>
      {action ? <div className="shrink-0">{action}</div> : null}
    </div>
  )
}

function StatTile({ label, value }: { label: string; value: string | number }) {
  return (
    <div className="metric-card surface-card-hover">
      <div className="text-xs uppercase tracking-[0.18em] text-slate-400">{label}</div>
      <div className="mt-3 text-2xl font-semibold text-slate-900">{value}</div>
    </div>
  )
}

export function RestaurantPage() {
  const userCity = useUserCity()
  const [cityId, setCityId] = useState(userCity.cityId)
  // 输入框里的关键词与「真正提交的查询词」分开：输入不触发请求，点「查询」才生效
  const [keywordInput, setKeywordInput] = useState('')
  const [appliedKeyword, setAppliedKeyword] = useState('')
  // 定位/手动切换到别的城市时跟着走，避免页内 cityId 与全局状态脱节
  useEffect(() => {
    setCityId(userCity.cityId)
  }, [userCity.cityId])

  // 城市列表：失败时留错误态并可重试，否则下拉会退化成只有「城市 N」一个选项
  const citiesQuery = useQuery({
    queryKey: ['cities', 'list'],
    queryFn: () => cityApi.getCities(),
  })
  const cities = useMemo(() => citiesQuery.data ?? [], [citiesQuery.data])
  const citiesError = citiesQuery.error
    ? citiesQuery.error instanceof Error
      ? citiesQuery.error.message
      : '城市列表加载失败'
    : ''

  // 餐厅列表：城市 + 查询词作为 key，切城市/再查询直接复用缓存；
  // 保留上一份结果，避免每次查询都把列表闪成空白再回来
  const restaurantsQuery = useQuery({
    queryKey: ['restaurants', 'list', cityId, appliedKeyword],
    queryFn: () => (appliedKeyword ? restaurantApi.search(cityId, appliedKeyword) : restaurantApi.getByCity(cityId)),
    placeholderData: keepPreviousData,
  })
  const restaurants = useMemo(() => restaurantsQuery.data ?? [], [restaurantsQuery.data])
  const loading = restaurantsQuery.isLoading
  const loadError = restaurantsQuery.error
    ? restaurantsQuery.error instanceof Error
      ? restaurantsQuery.error.message
      : '餐厅列表加载失败'
    : ''

  const cityName = useMemo(() => {
    const fromList = cities.find((item) => item.id === cityId)?.name
    if (fromList) return fromList
    // 城市表没拉到（或还没返回）时用全局城市状态里的名字，别把「城市 10」直接扔给用户
    if (userCity.cityId === cityId && userCity.name) return userCity.name
    return `城市 ${cityId}`
  }, [cities, cityId, userCity.cityId, userCity.name])

  function applySearch() {
    setAppliedKeyword(keywordInput.trim())
  }

  function resetSearch() {
    setKeywordInput('')
    setAppliedKeyword('')
  }

  const topCuisineTypes = useMemo(() => getTopCuisineTypes(restaurants), [restaurants])

  // 快捷筛选：把「先看口味 / 再看评分 / 确认营业」三步落成真正能过滤的条件
  const [activeCuisine, setActiveCuisine] = useState<string | null>(null)
  const [topRatedOnly, setTopRatedOnly] = useState(false)
  const [onlyOpen, setOnlyOpen] = useState(false)

  // 为什么不是「评分 >= 某个固定值」：这批种子数据评分集中在 4.5-4.9，固定阈值（4.5/4.6）
  // 一条都筛不掉，用户点了会以为按钮坏了。改成「只看评分前 50%」——任何城市都真的筛掉一半，
  // 语义也立得住（先看口碑最好的那批）。
  const visibleRestaurants = useMemo(() => {
    const list = restaurants.filter((item) => {
      if (activeCuisine && item.cuisineType !== activeCuisine) return false
      // 营业时间解析不出来时保留，不把「不知道」当成「已打烊」
      if (onlyOpen && isOpenNow(item.openingHours) === false) return false
      return true
    })
    if (!topRatedOnly) return list
    const sorted = [...list].sort((a, b) => Number(b.rating || 0) - Number(a.rating || 0))
    return sorted.slice(0, Math.max(1, Math.ceil(sorted.length / 2)))
  }, [restaurants, activeCuisine, topRatedOnly, onlyOpen])

  const hasFilter = Boolean(activeCuisine) || topRatedOnly || onlyOpen
  const filterSummary = [
    activeCuisine ? `口味 · ${activeCuisine}` : '',
    topRatedOnly ? '评分前 50%' : '',
    onlyOpen ? '此刻营业' : '',
  ].filter(Boolean)

  function clearFilters() {
    setActiveCuisine(null)
    setTopRatedOnly(false)
    setOnlyOpen(false)
  }

  function toggleCuisine(value: string) {
    setActiveCuisine((current) => (current === value ? null : value))
  }

  const highRatedCount = useMemo(
    () => visibleRestaurants.filter((item) => Number(item.rating) >= 4.5).length,
    [visibleRestaurants],
  )
  const highRatedRatio = visibleRestaurants.length
    ? `${Math.round((highRatedCount / visibleRestaurants.length) * 100)}%`
    : '0%'

  return (
    <div className="app-container pb-16 pt-4 md:pt-6">
      <section className="scenic-shell edge-glow animate-slide-up overflow-hidden px-6 py-7 sm:px-8 sm:py-8">
        <div className="scenic-orb scenic-orb-sky -left-16 top-8 h-40 w-40" />
        <div className="scenic-orb scenic-orb-emerald right-0 top-0 h-48 w-48" />

        <div className="relative grid gap-6 lg:grid-cols-[1.1fr_0.9fr] lg:items-center">
          <div>
            <span className="section-kicker">当地美食</span>
            <div className="mt-3 flex flex-wrap gap-2">
              <span className="chip">{'\u672c\u5730\u7cbe\u9009'}</span>
              <span className="chip">{'\u7f8e\u98df\u5730\u56fe'}</span>
              <span className="chip">{'\u7528\u9910\u53c2\u8003'}</span>
            </div>
            <h1 className="mt-4 text-3xl font-semibold tracking-tight text-slate-900 md:text-4xl">
              {'\u53d1\u73b0\u65c5\u9014\u4e2d\u7684\u5f53\u5730\u597d\u5473\u9053'}
            </h1>
            <p className="mt-4 max-w-2xl text-sm leading-7 text-slate-600 md:text-base">
              {
                '\u6c47\u603b\u57ce\u5e02\u9910\u5385\u3001\u70ed\u95e8\u83dc\u7cfb\u4e0e\u8425\u4e1a\u4fe1\u606f\uff0c\u5e2e\u52a9\u4f60\u5728\u51fa\u884c\u9014\u4e2d\u5feb\u901f\u627e\u5230\u66f4\u9002\u5408\u5f53\u524d\u8282\u594f\u7684\u7528\u9910\u9009\u62e9\u3002'
              }
            </p>
            <div className="mt-6 grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
              <StatTile label={'餐厅数'} value={visibleRestaurants.length} />
              <StatTile
                label={'\u641c\u7d22\u72b6\u6001'}
                value={
                  appliedKeyword
                    ? loading
                      ? '\u641c\u7d22\u4e2d'
                      : '\u5173\u952e\u8bcd\u7b5b\u9009'
                    : '\u5168\u90e8'
                }
              />
              <StatTile label={'\u9ad8\u8bc4\u5206'} value={highRatedCount} />
              <StatTile label={'\u5f53\u524d\u57ce\u5e02'} value={cityName} />
            </div>
            {topCuisineTypes.length ? (
              <div className="mt-5 flex flex-wrap gap-2">
                {topCuisineTypes.map((item) => (
                  <button
                    key={item}
                    type="button"
                    onClick={() => toggleCuisine(item)}
                    className={`chip transition-colors ${
                      activeCuisine === item ? 'bg-sky-100 text-sky-700' : 'hover:bg-slate-100'
                    }`}
                  >
                    {'热门 · '}
                    {item}
                  </button>
                ))}
              </div>
            ) : null}
          </div>

          <div className="scenic-shell-soft edge-glow animate-fade-in p-5 sm:p-6">
            <SectionHeader
              title={'\u5feb\u901f\u7b5b\u9009'}
              description={'\u8f93\u5165\u5173\u952e\u8bcd\u67e5\u627e\u5e97\u540d\u3001\u83dc\u7cfb\u6216\u5730\u5740'}
              action={
                <span className="rounded-full bg-sky-100 px-3 py-1 text-xs font-medium text-sky-700">
                  {'\u7f8e\u98df'}
                </span>
              }
            />
            <div className="mb-3">
              <CityLocateButton />
            </div>
            <div className="flex flex-col gap-3 sm:flex-row">
              <select
                value={cityId}
                onChange={(event) => {
                  const nextId = Number(event.target.value)
                  setCityId(nextId)
                  // 手动选城市要写回全局，否则切到别的页又回到旧城市
                  const picked = cities.find((item) => item.id === nextId)
                  if (picked) {
                    setUserCityManually(picked.id, picked.name)
                  }
                  // 换城市后关键词一并清空，回到「城市全量」而不是沿用上一个城市的搜索词
                  setKeywordInput('')
                  setAppliedKeyword('')
                }}
                aria-label={'\u9009\u62e9\u57ce\u5e02'}
                className="search-input sm:w-40"
              >
                {(cities.length ? cities : [{ id: cityId, name: cityName }]).map(
                  (item) => (
                    <option key={item.id} value={item.id}>
                      {item.name}
                    </option>
                  ),
                )}
              </select>
              <input
                value={keywordInput}
                onChange={(event) => setKeywordInput(event.target.value)}
                // 搜索改成「提交式」后，输入回车必须等价于点「查询」，否则习惯回车的人会觉得没反应
                onKeyDown={(event) => {
                  if (event.key === 'Enter') {
                    event.preventDefault()
                    applySearch()
                  }
                }}
                type="text"
                enterKeyHint="search"
                placeholder={'\u641c\u7d22\u9910\u5385\u540d\u79f0\u3001\u83dc\u7cfb\u6216\u5730\u5740'}
                className="search-input"
              />
              <button type="button" onClick={applySearch} className="btn-primary">
                {'\u67e5\u8be2'}
              </button>
              <button type="button" onClick={resetSearch} className="btn-secondary">
                {'\u91cd\u7f6e'}
              </button>
            </div>
            <div className="mt-4 text-sm text-slate-500">
              {'当前显示：'}
              {appliedKeyword ? '关键词已应用' : '浏览全部'}{' '}
              {'· '}
              {cityName}
              {hasFilter ? ` · 已筛选 ${visibleRestaurants.length}/${restaurants.length} 家` : ''}
            </div>
            {citiesError ? (
              <div className="mt-3 flex flex-wrap items-center gap-3 rounded-2xl border border-amber-200 bg-amber-50 px-4 py-2 text-sm text-amber-700">
                <span>{`城市列表没加载出来（${citiesError}），下拉暂时只能显示当前城市`}</span>
                <button type="button" onClick={() => void citiesQuery.refetch()} className="underline underline-offset-2">
                  {'重试'}
                </button>
              </div>
            ) : null}
          </div>
        </div>
      </section>

      <section className="mt-8">
        <div className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHeader
            title={'快捷筛选'}
            description={'把「先看口味、再看评分、确认营业」三步变成一键动作，再点一次即取消'}
            action={
              hasFilter ? (
                <button type="button" className="btn-secondary px-3 py-1.5 text-xs" onClick={clearFilters}>
                  {'清除筛选'}
                </button>
              ) : null
            }
          />
          <div className="mt-5 grid gap-4 md:grid-cols-3">
            {/* 原来这三张是纯说明卡，点了没反应，等于占着首屏却不提供能力；现在每张都对应一个真实过滤条件 */}
            <button
              type="button"
              onClick={() => {
                if (activeCuisine) {
                  setActiveCuisine(null)
                } else if (topCuisineTypes[0]) {
                  setActiveCuisine(topCuisineTypes[0])
                }
              }}
              disabled={!topCuisineTypes.length}
              className={`travel-step-card text-left transition-[transform,box-shadow,background-color] hover:-translate-y-0.5 hover:shadow-md disabled:cursor-default disabled:hover:translate-y-0 disabled:hover:shadow-none ${
                activeCuisine ? 'bg-sky-50/70 ring-2 ring-sky-400' : ''
              }`}
            >
              <div className="flex items-center justify-between gap-2">
                <div className="text-base font-semibold text-slate-900">{'先看口味'}</div>
                <span className="text-xs text-sky-600">
                  {activeCuisine ? `已选 · ${activeCuisine}` : topCuisineTypes[0] ? '点击应用' : '暂无可选'}
                </span>
              </div>
              <p className="mt-2 leading-6 text-slate-500">
                {'按当前城市最热门的菜系过滤，同菜系之外的店会被隐藏。'}
              </p>
            </button>
            <button
              type="button"
              onClick={() => setTopRatedOnly((current) => !current)}
              className={`travel-step-card text-left transition-[transform,box-shadow,background-color] hover:-translate-y-0.5 hover:shadow-md ${
                topRatedOnly ? 'bg-sky-50/70 ring-2 ring-sky-400' : ''
              }`}
            >
              <div className="flex items-center justify-between gap-2">
                <div className="text-base font-semibold text-slate-900">{'再看评分'}</div>
                <span className="text-xs text-sky-600">
                  {topRatedOnly ? '已只看前 50%' : '只看前 50%'}
                </span>
              </div>
              <p className="mt-2 leading-6 text-slate-500">
                {'按评分从高到低排序，只保留当前结果里评分靠前的一半。'}
              </p>
            </button>
            <button
              type="button"
              onClick={() => setOnlyOpen((current) => !current)}
              className={`travel-step-card text-left transition-[transform,box-shadow,background-color] hover:-translate-y-0.5 hover:shadow-md ${
                onlyOpen ? 'bg-sky-50/70 ring-2 ring-sky-400' : ''
              }`}
            >
              <div className="flex items-center justify-between gap-2">
                <div className="text-base font-semibold text-slate-900">{'确认营业'}</div>
                <span className="text-xs text-sky-600">{onlyOpen ? '此刻营业' : '点击只看营业中'}</span>
              </div>
              <p className="mt-2 leading-6 text-slate-500">
                {'按各家营业时间（含午休、跨夜）判断此刻是否开门，解析不出的店会保留。'}
              </p>
            </button>
          </div>
          {topCuisineTypes.length ? (
            <div className="mt-4 flex flex-wrap items-center gap-2">
              <span className="text-xs text-slate-400">{'热门菜系：'}</span>
              {topCuisineTypes.map((item) => (
                <button
                  key={item}
                  type="button"
                  onClick={() => toggleCuisine(item)}
                  className={`chip transition-colors ${
                    activeCuisine === item ? 'bg-sky-100 text-sky-700' : 'hover:bg-slate-100'
                  }`}
                >
                  {item}
                </button>
              ))}
            </div>
          ) : null}
          {hasFilter ? (
            <div className="mt-4 flex flex-wrap items-center gap-2 text-sm text-slate-500">
              <span>{'已筛选：'}</span>
              {filterSummary.map((label) => (
                <span key={label} className="chip bg-sky-50 text-sky-700">
                  {label}
                </span>
              ))}
              <span>
                {'共 '}
                {visibleRestaurants.length}
                {' 家'}
              </span>
            </div>
          ) : null}
        </div>
      </section>

      <section className="mt-8">
        <div className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHeader
            title={'\u6570\u636e\u6982\u89c8'}
            description={
              '\u4ece\u5f53\u524d\u7b5b\u9009\u7ed3\u679c\u4e2d\u5feb\u901f\u67e5\u770b\u53ef\u7528\u9910\u5385\u7684\u6574\u4f53\u5206\u5e03'
            }
          />
          <div className="mt-5 space-y-3 text-sm text-slate-600">
            <div className="metric-card surface-card-hover flex items-center justify-between">
              <span>{'\u5f53\u524d\u57ce\u5e02'}</span>
              <span className="font-semibold text-slate-900">{cityName}</span>
            </div>
            <div className="metric-card surface-card-hover flex items-center justify-between">
              <span>{'\u68c0\u7d22\u6a21\u5f0f'}</span>
              <span className="font-semibold text-slate-900">
                {appliedKeyword ? '\u5173\u952e\u8bcd\u641c\u7d22' : '\u57ce\u5e02\u5168\u91cf'}
              </span>
            </div>
            <div className="metric-card surface-card-hover flex items-center justify-between">
              <span>{'\u9ad8\u5206\u5360\u6bd4'}</span>
              <span className="font-semibold text-slate-900">{highRatedRatio}</span>
            </div>
          </div>
        </div>
      </section>

      <div className="mb-6 mt-10 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="section-heading text-[1.75rem]">{'餐厅列表'}</h2>
          <p className="section-subtitle mt-2">
            {hasFilter
              ? `已应用 ${filterSummary.join(' / ')}，共 ${visibleRestaurants.length} 家`
              : '支持查看评分、菜系、人均消费与营业时间信息。'}
          </p>
        </div>
      </div>

      {loading ? <LoadingSpinner /> : null}
      {!loading && !visibleRestaurants.length ? (
        <div className="scenic-shell-soft edge-glow animate-fade-in p-10 text-center text-sm text-slate-500">
          {loadError ? (
            <div className="flex flex-col items-center gap-3">
              <span className="text-rose-600">{`餐厅列表加载失败：${loadError}`}</span>
              <button type="button" onClick={() => void restaurantsQuery.refetch()} className="btn-secondary">
                {'重试'}
              </button>
            </div>
          ) : restaurants.length ? (
            '当前筛选条件下没有餐厅，试试清除筛选'
          ) : (
            `${cityName}暂时没有可展示的餐厅，换个城市试试`
          )}
        </div>
      ) : null}
      {!loading && visibleRestaurants.length ? (
        <section className="grid gap-5 md:grid-cols-2 xl:grid-cols-3">
          {visibleRestaurants.map((item, index) => (
            <article
              key={item.id}
              className="scenic-shell-soft surface-card-hover animate-scale-in stagger-item overflow-hidden"
              style={{ '--stagger-index': index < 8 ? index : 0 } as CSSProperties}
            >
              {item.imageUrl ? (
                <div className="relative">
                  <SafeImage
                    src={item.imageUrl}
                    alt={item.name}
                    className="h-40 w-full object-cover"
                    fallbackClassName="h-40 w-full"
                    fallbackLabel={item.cuisineType}
                    fallbackTone="amber"
                  />
                  {/* 本地图是菜系图/门店示意卡片，外链是高德门店照片；只有前者需要标注，否则会误导 */}
                  <span className="absolute bottom-2 right-2 rounded-full bg-black/45 px-2 py-0.5 text-[11px] text-white">
                    {item.imageUrl.includes('/attractions/media/local/') ? `${item.cuisineType} · 示意图` : '门店照片'}
                  </span>
                </div>
              ) : (
                <CuisineBanner cuisineType={item.cuisineType} seed={item.name} />
              )}
              <div className="p-5">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <h3 className="text-lg font-semibold text-slate-900">{item.name}</h3>
                    <p className="mt-1 text-xs text-slate-400">{item.address}</p>
                  </div>
                  <span className="rounded-full bg-sky-100 px-2.5 py-1 text-xs font-medium text-slate-500">
                    {'\u2605 '}
                    {item.rating || '--'}
                  </span>
                </div>
                <p className="mt-3 line-clamp-3 text-sm leading-6 text-slate-500">
                  {item.description || item.feature || '\u6682\u65e0\u9910\u5385\u4ecb\u7ecd'}
                </p>
                <div className="mt-4 flex flex-wrap gap-2 text-xs text-slate-400">
                  <span className="chip">{item.cuisineType || '\u672a\u5206\u7c7b'}</span>
                  <span className="chip">{item.priceLevel || formatCost(item.averageCost)}</span>
                </div>
                <div className="mt-4 space-y-1 text-xs text-slate-400">
                  <div>
                    {'\u4eba\u5747\uff1a'}
                    {formatCost(item.averageCost)}
                  </div>
                  <div>
                    {'\u8425\u4e1a\uff1a'}
                    {item.openingHours || '\u672a\u63d0\u4f9b'}
                  </div>
                  <div>
                    {'\u7535\u8bdd\uff1a'}
                    {item.phone || '\u672a\u63d0\u4f9b'}
                  </div>
                </div>
              </div>
            </article>
          ))}
        </section>
      ) : null}
    </div>
  )
}
