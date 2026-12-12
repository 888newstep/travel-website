import { useEffect, useMemo, useState, type CSSProperties } from 'react'
import { keepPreviousData, useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { SafeImage } from '../components/common/SafeImage'
import { Link } from 'react-router-dom'
import { collectionApi } from '../api/collection.api'
import { commentApi, type RouteComment } from '../api/comment.api'
import { intelligentRouteApi, routeCrudApi, type Route, type RoutePlan } from '../api/route.api'
import { userApi } from '../api/user.api'
import { RouteTrafficSummary } from '../components/amap/RouteTrafficSummary'
import { CommentComposer, CommentFeed } from '../components/common/CommentBlocks'
import { DetailDrawer } from '../components/common/DetailDrawer'
import { DetailMetricsGrid, DetailTextCard } from '../components/common/DetailInfoBlocks'
import { RelatedCard, RelatedSection } from '../components/common/RelatedBlocks'
import { LoadingSpinner } from '../components/common/LoadingSpinner'
import { SearchEmptyState } from '../components/common/SearchFeedback'
import { StatCard, StatsGrid } from '../components/common/PageBlocks'
import { type StatusNoticeTone, StatusNotice } from '../components/common/StatusNotice'
import { DEBOUNCE_DELAY } from '../constants'
import { useUserCity } from '../hooks/useUserCity'
import { getStoredToken } from '../lib/auth'
import { isRequestTimeoutError, withRequestTimeout } from '../lib/request'
import { useDebouncedKeywordEffect } from '../hooks/useDebouncedKeywordEffect'
import { useSyncedKeyword } from '../hooks/useSyncedKeyword'
import { formatTime } from '../lib/format'

type RouteTab = 'local' | 'popular'
type DisplayRoute = Route | RoutePlan

interface InlineNotice {
  tone: StatusNoticeTone
  message: string
}

function formatPreferenceTags(preferences?: Record<string, unknown>) {
  if (!preferences) {
    return [] as string[]
  }

  return Object.entries(preferences)
    .slice(0, 3)
    .map(([key, value]) => `${key}: ${String(value)}`)
}

function getDifficultyOptions(routes: Route[]) {
  return Array.from(new Set(routes.map((item) => item.difficulty).filter((item): item is string => Boolean(item))))
}

function getRouteId(route?: DisplayRoute | null) {
  return typeof route?.id === 'number' ? route.id : null
}

function getRouteDescription(route?: DisplayRoute | null) {
  if (!route) {
    return '暂未获取到路线详情，稍后可重新查看。'
  }

  if ('description' in route && route.description) {
    return route.description
  }

  return '这是一条由 AI 生成的推荐路线，建议结合个人时间与预算进一步调整。'
}

function getRouteDifficulty(route?: DisplayRoute | null) {
  if (route && 'difficulty' in route && route.difficulty) {
    return route.difficulty
  }

  return '待定'
}

function getRouteCover(route?: DisplayRoute | null) {
  if (route && 'coverImage' in route && route.coverImage) {
    return route.coverImage
  }

  return ''
}

function getRouteTags(route?: DisplayRoute | null) {
  if (!route || !('preferences' in route)) {
    return [] as string[]
  }

  return formatPreferenceTags(route.preferences)
}

function getRouteDuration(route?: DisplayRoute | null) {
  return route?.durationDays ? `${route.durationDays} 天` : '未设置'
}

function getCommentCount(stats: Record<string, unknown> | null, comments: RouteComment[]) {
  const value = stats?.totalComments
  if (typeof value === 'number') {
    return value
  }

  if (typeof value === 'string') {
    const count = Number(value)
    return Number.isFinite(count) ? count : comments.length
  }

  return comments.length
}

function getAverageRating(stats: Record<string, unknown> | null, comments: RouteComment[]) {
  const value = stats?.averageRating
  if (typeof value === 'number') {
    return value.toFixed(1)
  }

  if (typeof value === 'string') {
    const parsed = Number(value)
    if (Number.isFinite(parsed)) {
      return parsed.toFixed(1)
    }
  }

  const ratedComments = comments.filter((item) => typeof item.rating === 'number')
  if (!ratedComments.length) {
    return '--'
  }

  const total = ratedComments.reduce((sum, item) => sum + (item.rating || 0), 0)
  return (total / ratedComments.length).toFixed(1)
}

export function RoutesPage() {
  const userCity = useUserCity()
  const [tab, setTab] = useState<RouteTab>('local')
  const { keyword, setKeyword, normalizedKeyword } = useSyncedKeyword()
  const [debouncedKeyword, setDebouncedKeyword] = useState(normalizedKeyword)
  const [activeDifficulty, setActiveDifficulty] = useState('全部')
  const [selectedRoute, setSelectedRoute] = useState<DisplayRoute | null>(null)
  const [detailMode, setDetailMode] = useState<RouteTab | null>(null)
  const [commentForm, setCommentForm] = useState({ rating: '5', content: '' })
  const [currentUserId, setCurrentUserId] = useState<number | null>(null)
  const [drawerNotice, setDrawerNotice] = useState<InlineNotice | null>(null)
  const queryClient = useQueryClient()
  const hasToken = Boolean(getStoredToken())

  useDebouncedKeywordEffect({
    keyword: normalizedKeyword,
    delay: DEBOUNCE_DELAY,
    onKeywordChange: setDebouncedKeyword,
  })

  const overviewQuery = useQuery({
    queryKey: ['routes', 'overview', userCity.cityId],
    queryFn: async () => {
      const [localResult, popularResult] = await Promise.allSettled([
        withRequestTimeout(routeCrudApi.getRoutesByCity(userCity.cityId)),
        withRequestTimeout(intelligentRouteApi.getPopularRoutes(userCity.cityId, 3, 6)),
      ])

      const hasTimeout = [localResult, popularResult].some(
        (result) => result.status === 'rejected' && isRequestTimeoutError(result.reason),
      )

      let notice: InlineNotice | null = null
      if (localResult.status === 'rejected' && popularResult.status === 'rejected') {
        notice = {
          tone: 'error',
          message: hasTimeout ? '路线数据加载超时，请稍后重试。' : '路线数据加载失败，请稍后重试。',
        }
      } else if (localResult.status === 'rejected' || popularResult.status === 'rejected') {
        notice = {
          tone: 'warning',
          message: hasTimeout ? '部分路线加载超时，已先展示可用内容。' : '部分路线加载失败，已先展示当前可用内容。',
        }
      }

      return {
        local: localResult.status === 'fulfilled' && Array.isArray(localResult.value) ? localResult.value : [],
        popular: popularResult.status === 'fulfilled' && Array.isArray(popularResult.value) ? popularResult.value : [],
        notice,
      }
    },
  })

  const searchQuery = useQuery({
    queryKey: ['routes', 'search', debouncedKeyword],
    queryFn: () => withRequestTimeout(routeCrudApi.searchRoutes(debouncedKeyword)),
    enabled: Boolean(debouncedKeyword),
    placeholderData: keepPreviousData,
  })

  const localRoutes = overviewQuery.data?.local ?? []
  const popularRoutes = useMemo(() => overviewQuery.data?.popular ?? [], [overviewQuery.data])
  const searchedLocalRoutes = searchQuery.data ?? []
  const loading = overviewQuery.isLoading
  const searchingLocal = searchQuery.isFetching && Boolean(debouncedKeyword)
  const pageNotice: InlineNotice | null = normalizedKeyword
    ? searchQuery.error
      ? {
          tone: 'warning',
          message: isRequestTimeoutError(searchQuery.error)
            ? '搜索响应超时，请稍后重试。'
            : '本地路线搜索失败，请更换关键词后重试。',
        }
      : null
    : (overviewQuery.data?.notice ?? null)

  useEffect(() => {
    let active = true

    if (!hasToken) {
      setCurrentUserId(null)
      return () => {
        active = false
      }
    }

    userApi
      .getCurrentUser()
      .then((user) => {
        if (active && user?.id) {
          setCurrentUserId(user.id)
        }
      })
      .catch(() => {
        if (active) {
          setCurrentUserId(null)
        }
      })

    return () => {
      active = false
    }
  }, [hasToken])

  const localRouteSource = normalizedKeyword ? searchedLocalRoutes : localRoutes

  const difficultyOptions = useMemo(() => ['全部', ...getDifficultyOptions(localRouteSource)], [localRouteSource])

  const filteredLocalRoutes = useMemo(() => {
    return localRouteSource.filter((item) => activeDifficulty === '全部' || item.difficulty === activeDifficulty)
  }, [activeDifficulty, localRouteSource])

  const filteredPopularRoutes = useMemo(() => {
    const text = normalizedKeyword.toLowerCase()
    if (!text) {
      return popularRoutes
    }

    return popularRoutes.filter((item) => {
      const preferenceText = item.preferences ? JSON.stringify(item.preferences).toLowerCase() : ''
      return [item.title, preferenceText].some((value) => String(value).toLowerCase().includes(text))
    })
  }, [normalizedKeyword, popularRoutes])

  const activeList = tab === 'local' ? filteredLocalRoutes : filteredPopularRoutes
  const activeSummary = tab === 'local' ? '本地路线' : '热门推荐'
  const selectedRouteId = getRouteId(selectedRoute)

  const detailQuery = useQuery({
    queryKey: ['routes', 'detail', detailMode, selectedRouteId],
    enabled: Boolean(selectedRoute && detailMode),
    queryFn: async () => {
      const route = selectedRoute as DisplayRoute
      if (!selectedRouteId) {
        return { detail: route, comments: [], similar: [], stats: null }
      }

      if (detailMode === 'popular') {
        const similar = await withRequestTimeout(intelligentRouteApi.getSimilarRoutes(selectedRouteId, 4))
        return { detail: route, comments: [], similar: Array.isArray(similar) ? similar : [], stats: null }
      }

      const [detailResult, commentResult, similarResult, statsResult] = await Promise.allSettled([
        withRequestTimeout(routeCrudApi.getRoute(selectedRouteId)),
        withRequestTimeout(commentApi.getLatestComments(selectedRouteId, 6)).catch(() =>
          withRequestTimeout(commentApi.getRouteComments(selectedRouteId, 1, 6)),
        ),
        withRequestTimeout(intelligentRouteApi.getSimilarRoutes(selectedRouteId, 4)),
        withRequestTimeout(commentApi.getCommentStatistics(selectedRouteId)),
      ])

      return {
        detail: detailResult.status === 'fulfilled' && detailResult.value ? detailResult.value : route,
        comments: commentResult.status === 'fulfilled' && Array.isArray(commentResult.value) ? commentResult.value : [],
        similar: similarResult.status === 'fulfilled' && Array.isArray(similarResult.value) ? similarResult.value : [],
        stats: statsResult.status === 'fulfilled' && statsResult.value ? statsResult.value : null,
      }
    },
  })

  const collectedQuery = useQuery({
    queryKey: ['routes', 'collected', selectedRouteId, currentUserId],
    queryFn: () => withRequestTimeout(collectionApi.checkCollected(selectedRouteId as number)),
    enabled: detailMode === 'local' && Boolean(selectedRouteId) && Boolean(currentUserId),
  })

  const collectionMutation = useMutation({
    mutationFn: (routeId: number) => withRequestTimeout(collectionApi.toggleCollection(routeId)),
    onSuccess: (result) => {
      setDrawerNotice({ tone: 'success', message: result?.collected ? '已加入收藏。' : '已取消收藏。' })
      void queryClient.invalidateQueries({ queryKey: ['routes', 'collected'] })
    },
    onError: (error) => {
      setDrawerNotice({
        tone: 'error',
        message: isRequestTimeoutError(error) ? '收藏操作超时，请稍后再试。' : '收藏操作失败，请稍后重试。',
      })
    },
  })

  const commentMutation = useMutation({
    mutationFn: (variables: { routeId: number; userId: number; rating: number; content: string }) =>
      withRequestTimeout(
        commentApi.createComment({
          routeId: variables.routeId,
          userId: variables.userId,
          rating: variables.rating,
          content: variables.content,
          isAnonymous: false,
        }),
      ),
    onSuccess: async (_data, variables) => {
      setCommentForm({ rating: '5', content: '' })
      setDrawerNotice({ tone: 'success', message: '评论发布成功。' })
      await queryClient.invalidateQueries({ queryKey: ['routes', 'detail', 'local', variables.routeId] })
    },
    onError: (error) => {
      setDrawerNotice({
        tone: 'error',
        message: isRequestTimeoutError(error) ? '评论提交超时，请稍后再试。' : '评论提交失败，请稍后重试。',
      })
    },
  })

  const detailData = detailQuery.data?.detail ?? null
  const routeComments: RouteComment[] = useMemo(() => detailQuery.data?.comments ?? [], [detailQuery.data])
  const similarRoutes: RoutePlan[] = detailQuery.data?.similar ?? []
  const commentStats = detailQuery.data?.stats ?? null
  const detailLoading = detailQuery.isLoading
  const collected = collectedQuery.data ?? false
  const commentSubmitting = commentMutation.isPending
  const collectionSubmitting = collectionMutation.isPending
  const activeDetail = detailData || selectedRoute
  const activeRouteId = getRouteId(activeDetail)
  const detailNotice: InlineNotice | null = detailQuery.error
    ? {
        tone: 'warning',
        message: isRequestTimeoutError(detailQuery.error)
          ? '路线详情加载超时，请稍后重试。'
          : '路线详情加载失败，请稍后重试。',
      }
    : null
  const shownDrawerNotice = drawerNotice ?? detailNotice
  const routeCommentFeedItems = useMemo(
    () =>
      routeComments.map((comment, index) => ({
        id: String(comment.id || `route-comment-${index}`),
        author: comment.isAnonymous ? '匿名用户' : `用户编号 ${comment.userId}`,
        time: formatTime(comment.createTime || comment.updateTime),
        meta: `评分 ${comment.rating || '--'} 分 · 点赞 ${comment.likeCount || 0}`,
        content: String(comment.content || '暂无评论内容'),
      })),
    [routeComments],
  )

  const routeMetricItems = useMemo(
    () => [
      { label: '行程时长', value: getRouteDuration(activeDetail) },
      { label: '难度等级', value: getRouteDifficulty(activeDetail) },
      { label: '评论数量', value: getCommentCount(commentStats, routeComments) },
      { label: '综合评分', value: getAverageRating(commentStats, routeComments) },
    ],
    [activeDetail, commentStats, routeComments],
  )

  async function ensureCurrentUser() {
    if (currentUserId) {
      return currentUserId
    }

    if (!getStoredToken()) {
      return null
    }

    try {
      const user = await userApi.getCurrentUser()
      if (user?.id) {
        setCurrentUserId(user.id)
        return user.id
      }
    } catch {
      setCurrentUserId(null)
    }

    return null
  }

  function openLocalDetail(route: Route) {
    setSelectedRoute(route)
    setDetailMode('local')
    setCommentForm({ rating: '5', content: '' })
    setDrawerNotice(null)
    commentMutation.reset()
    collectionMutation.reset()
  }

  function openPopularDetail(route: RoutePlan) {
    setSelectedRoute(route)
    setDetailMode('popular')
    setDrawerNotice(null)
    commentMutation.reset()
  }

  async function handleToggleCollection() {
    if (!activeRouteId || detailMode !== 'local' || collectionMutation.isPending) {
      return
    }

    const userId = await ensureCurrentUser()
    if (!userId) {
      return
    }

    setDrawerNotice(null)
    collectionMutation.mutate(activeRouteId)
  }

  async function submitComment() {
    if (!activeRouteId || detailMode !== 'local' || !commentForm.content.trim() || commentMutation.isPending) {
      return
    }

    const userId = await ensureCurrentUser()
    if (!userId) {
      return
    }

    setDrawerNotice(null)
    commentMutation.mutate({
      routeId: activeRouteId,
      userId,
      rating: Number(commentForm.rating) || 5,
      content: commentForm.content.trim(),
    })
  }

  function retryPageData() {
    if (normalizedKeyword && tab === 'local') {
      void searchQuery.refetch()
      return
    }

    void overviewQuery.refetch()
  }

  function retryDrawerData() {
    if (!selectedRoute || !detailMode) {
      return
    }

    void detailQuery.refetch()
  }

  function closeDrawer() {
    setSelectedRoute(null)
    setDetailMode(null)
    setDrawerNotice(null)
    commentMutation.reset()
    collectionMutation.reset()
  }

  const drawerFooter =
    detailMode === 'local' ? (
      <div className="flex flex-wrap gap-3">
        <button
          type="button"
          onClick={handleToggleCollection}
          disabled={collectionSubmitting || !hasToken || !activeRouteId}
          className="btn-primary disabled:cursor-not-allowed disabled:opacity-60"
        >
          {collectionSubmitting ? '处理中...' : collected ? '取消收藏' : '加入收藏'}
        </button>
        <Link to="/ai-chat" className="btn-secondary">
          咨询 AI 助手
        </Link>
      </div>
    ) : (
      <div className="flex flex-wrap gap-3">
        <Link to="/ai-chat" className="btn-primary">
          让 AI 解析路线
        </Link>
        <Link to="/optimization" className="btn-secondary">
          去优化路线
        </Link>
      </div>
    )

  return (
    <div className="app-container pb-16 pt-4 md:pt-6">
      <section className="scenic-shell edge-glow animate-slide-up overflow-hidden px-6 py-7 sm:px-8 sm:py-8">
        <div className="scenic-orb scenic-orb-sky -left-16 top-8 h-40 w-40" />
        <div className="scenic-orb scenic-orb-emerald right-0 top-0 h-48 w-48" />

        <div className="relative grid gap-8 xl:grid-cols-[1.08fr_0.92fr] xl:items-end">
          <div>
            <span className="section-kicker">{'\u8def\u7ebf\u4e2d\u5fc3'}</span>
            <div className="mt-3 flex flex-wrap gap-2">
              <span className="chip">城市漫游</span>
              <span className="chip">热门推荐</span>
              <span className="chip">轻松规划</span>
            </div>
            <h1 className="mt-4 text-3xl font-semibold tracking-tight text-slate-900 md:text-4xl">
              发现更适合你的旅行路线
            </h1>
            <p className="mt-4 max-w-2xl text-sm leading-7 text-slate-600 md:text-base">
              在本地路线库与 AI
              热门推荐之间自由切换，结合天数、难度、偏好与评论信息，快速筛出更适合当前出游节奏的行程方案。
            </p>
            <div className="mt-6 flex flex-wrap gap-3">
              <Link to="/ai-chat" className="btn-primary">
                让 AI 推荐路线
              </Link>
              <Link to="/optimization" className="btn-secondary">
                查看优化建议
              </Link>
            </div>
          </div>

          <div className="scenic-shell-soft p-5 sm:p-6">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <div className="text-sm font-medium text-slate-500">快速检索</div>
                <div className="mt-1 text-xl font-semibold text-slate-900">先搜路线，再决定怎么玩</div>
              </div>
              <span className="rounded-full bg-sky-100 px-3 py-1 text-xs font-medium text-sky-700">实时同步</span>
            </div>
            <input
              value={keyword}
              onChange={(event) => setKeyword(event.target.value)}
              type="text"
              placeholder="搜索路线标题或关键词..."
              className="search-input"
            />
            <div className="mt-4 flex flex-wrap gap-2 text-xs text-slate-500">
              <span className="chip">当前分类：{activeSummary}</span>
              <span className="chip">匹配结果：{activeList.length}</span>
              {tab === 'local' && normalizedKeyword ? (
                <span className="chip">{searchingLocal ? '搜索中...' : '搜索完成'}</span>
              ) : null}
            </div>
          </div>
        </div>
      </section>

      {pageNotice ? (
        <StatusNotice
          tone={pageNotice.tone}
          message={pageNotice.message}
          actionLabel="重试"
          onAction={retryPageData}
          className="mt-8"
        />
      ) : null}

      <section className="surface-card edge-glow mb-8 mt-8 animate-fade-in rounded-[1.75rem] p-4 sm:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 className="section-heading text-[1.75rem]">路线总览</h2>
            <p className="section-subtitle mt-2">在本地路线与智能推荐之间切换，快速找到适合当前旅行节奏的方案。</p>
          </div>
          <span className="chip">当前显示：{activeSummary}</span>
        </div>

        <div className="flex gap-2 overflow-x-auto rounded-full border border-sky-200/70 bg-sky-50/90 p-2">
          <button
            type="button"
            onClick={() => setTab('local')}
            className={`tab-pill ${tab === 'local' ? 'tab-pill-active' : 'tab-pill-idle'}`}
          >
            本地路线
          </button>
          <button
            type="button"
            onClick={() => setTab('popular')}
            className={`tab-pill ${tab === 'popular' ? 'tab-pill-active' : 'tab-pill-idle'}`}
          >
            热门推荐
          </button>
        </div>

        {tab === 'local' ? (
          <div className="mt-4 flex flex-wrap gap-2">
            {difficultyOptions.map((item) => (
              <button
                key={item}
                type="button"
                onClick={() => setActiveDifficulty(item)}
                className={`rounded-full px-4 py-2 text-sm font-medium transition ${
                  activeDifficulty === item
                    ? 'bg-gradient-to-r from-sky-500 to-emerald-500 text-white shadow-md shadow-sky-500/20'
                    : 'bg-slate-50 text-slate-500 hover:bg-sky-50 hover:text-sky-700'
                }`}
              >
                {item}
              </button>
            ))}
          </div>
        ) : null}
      </section>

      <StatsGrid className="mb-8">
        <StatCard label="本地路线" value={localRoutes.length} hint="来自当前城市路线库" />
        <StatCard label="热门推荐" value={popularRoutes.length} hint="来自 AI 热门行程推荐" />
        <StatCard label="当前结果" value={activeList.length} hint="已按关键词与筛选条件整理" />
      </StatsGrid>

      {loading ? <LoadingSpinner /> : null}
      {!loading && searchingLocal && tab === 'local' ? <LoadingSpinner /> : null}

      {!loading && !activeList.length ? (
        <SearchEmptyState message="暂未找到符合条件的路线。" actionLabel="重新加载" onAction={retryPageData} />
      ) : null}

      {!loading && tab === 'local' && filteredLocalRoutes.length ? (
        <section className="grid gap-5 md:grid-cols-2 xl:grid-cols-3">
          {filteredLocalRoutes.map((item, index) => (
            <article
              key={item.id ?? `${item.title}-${index}`}
              className="surface-card surface-card-hover edge-glow animate-scale-in stagger-item rounded-[1.75rem] p-5"
              style={{ '--stagger-index': index < 8 ? index : 0 } as CSSProperties}
            >
              <div className="mb-3 flex items-center justify-between gap-3">
                <span className="rounded-full bg-sky-100 px-2.5 py-1 text-xs font-medium text-sky-700">本地路线</span>
                <span className="text-xs text-slate-400">{item.difficulty || '待定'}</span>
              </div>
              <h3 className="text-lg font-semibold text-slate-900">{item.title}</h3>
              <p className="mt-3 line-clamp-3 text-sm leading-6 text-slate-500">
                {item.description || '暂无路线简介，进入详情后可查看更完整的行程信息。'}
              </p>
              <div className="mt-5 flex flex-wrap gap-2">
                <span className="chip">时长 {item.durationDays || '--'} 天</span>
                <span className="chip">浏览 {item.viewCount || 0}</span>
                <span className="chip">点赞 {item.likeCount || 0}</span>
              </div>
              <div className="mt-4 flex gap-2">
                <button type="button" onClick={() => openLocalDetail(item)} className="btn-secondary flex-1">
                  查看详情
                </button>
                {item.id ? (
                  <Link to={`/routes/${item.id}`} className="btn-primary flex-1 text-center">
                    完整行程
                  </Link>
                ) : null}
              </div>
            </article>
          ))}
        </section>
      ) : null}

      {!loading && tab === 'popular' && filteredPopularRoutes.length ? (
        <section className="grid gap-5 md:grid-cols-2 xl:grid-cols-3">
          {filteredPopularRoutes.map((item, index) => {
            const tags = formatPreferenceTags(item.preferences)

            return (
              <article
                key={item.id ?? `${item.title}-${index}`}
                className="surface-card surface-card-hover edge-glow animate-scale-in stagger-item rounded-[1.75rem] p-5"
                style={{ '--stagger-index': index < 8 ? index : 0 } as CSSProperties}
              >
                <div className="mb-3 flex items-center justify-between gap-3">
                  <span className="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-medium text-emerald-600">
                    AI 推荐
                  </span>
                  <span className="text-xs text-slate-400">{item.durationDays || '--'} 天</span>
                </div>
                <h3 className="text-lg font-semibold text-slate-900">{item.title}</h3>
                <p className="mt-3 line-clamp-3 text-sm leading-6 text-slate-500">
                  {tags.length ? `偏好标签：${tags.join(' · ')}` : '暂未提供偏好标签，稍后可让 AI 补充说明。'}
                </p>
                <button type="button" onClick={() => openPopularDetail(item)} className="btn-secondary mt-4 w-full">
                  查看详情
                </button>
              </article>
            )
          })}
        </section>
      ) : null}

      <DetailDrawer
        open={Boolean(selectedRoute && detailMode)}
        title={selectedRoute?.title || '路线详情'}
        subtitle={detailMode === 'local' ? '查看路线详情、评论和收藏状态' : '查看 AI 推荐路线与相似方案'}
        loading={detailLoading}
        footer={drawerFooter}
        onClose={closeDrawer}
      >
        <div className="space-y-6">
          {shownDrawerNotice ? (
            <StatusNotice
              tone={shownDrawerNotice.tone}
              message={shownDrawerNotice.message}
              actionLabel="重试"
              onAction={retryDrawerData}
            />
          ) : null}

          <SafeImage
            src={getRouteCover(activeDetail)}
            alt={selectedRoute?.title || '路线封面'}
            className="h-56 w-full rounded-3xl object-cover"
            fallbackClassName="h-56 w-full rounded-3xl"
            fallbackTone="emerald"
          />

          <DetailMetricsGrid items={routeMetricItems} />

          <DetailTextCard>{getRouteDescription(activeDetail)}</DetailTextCard>

          {detailMode === 'local' && activeRouteId ? <RouteTrafficSummary routeId={activeRouteId} /> : null}

          {detailMode === 'popular' ? (
            <div className="grid gap-3 sm:grid-cols-2">
              <div className="rounded-2xl bg-slate-50 px-4 py-4 text-sm text-slate-600">
                <div className="text-xs text-slate-500">偏好标签</div>
                <div className="mt-2 flex flex-wrap gap-2">
                  {getRouteTags(activeDetail).length ? (
                    getRouteTags(activeDetail).map((tag) => (
                      <span key={tag} className="chip">
                        {tag}
                      </span>
                    ))
                  ) : (
                    <span className="text-slate-400">暂未解析出偏好标签，可继续咨询 AI 助手。</span>
                  )}
                </div>
              </div>
              <div className="rounded-2xl bg-slate-50 px-4 py-4 text-sm text-slate-600">
                <div className="text-xs text-slate-500">行程建议</div>
                <div className="mt-2 leading-6">
                  建议结合出行日期、预算、同行人和实时天气，对这条推荐路线进行二次确认后再落地执行。
                </div>
              </div>
            </div>
          ) : null}

          {similarRoutes.length ? (
            <RelatedSection title="相似路线" hasItems={similarRoutes.length > 0} emptyText="暂无推荐">
              {similarRoutes.map((item, index) => {
                const tags = formatPreferenceTags(item.preferences)

                return (
                  <RelatedCard
                    key={String(item.id ?? `${item.title}-${index}`)}
                    title={item.title}
                    side={`${item.durationDays || '--'} 天`}
                    description={tags.length ? tags.join(' · ') : '暂未提供偏好摘要'}
                    onClick={() => openPopularDetail(item)}
                  />
                )
              })}
            </RelatedSection>
          ) : null}

          {detailMode === 'local' ? (
            <CommentFeed
              title="用户评论"
              items={routeCommentFeedItems}
              emptyText="这条路线还没有评论，欢迎留下第一条体验。"
            />
          ) : null}

          {detailMode === 'local' && hasToken ? (
            <CommentComposer
              title="发表评价"
              value={commentForm.content}
              onChange={(value) => setCommentForm((current) => ({ ...current, content: value }))}
              onSubmit={submitComment}
              submitting={commentSubmitting}
              disabled={commentSubmitting}
              placeholder="写下你的出行体验或建议..."
              submitText="提交评论"
              submittingText="提交中..."
              ratingValue={commentForm.rating}
              onRatingChange={(value) => setCommentForm((current) => ({ ...current, rating: value }))}
            />
          ) : null}

          {detailMode === 'local' && !hasToken ? (
            <div className="rounded-2xl border border-dashed border-slate-200 px-4 py-4 text-sm text-slate-500">
              登录后可收藏路线、发布评论，并同步你的个人行程。
            </div>
          ) : null}
        </div>
      </DetailDrawer>
    </div>
  )
}
