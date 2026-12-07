/**
 * AI 返回内容的解析工具。
 *
 * 背景：后端 `AIItineraryResponseV2.itinerary` 是 String，里面放大模型原始输出——
 * 经常是「```json 包裹的 JSON」甚至「JSON 外面又套一层转义」。直接 `<pre>` 打印
 * 用户看到的就是一坨转义字符，这是最典型的「后端能跑、前端难看」。
 *
 * 另一层难点：**模型每次返回的结构都不一样**。实测过的两种形状：
 *
 * A. 多日行程
 *    { destination, duration, budget, itinerary: [
 *        { day: 1, theme: '钟山风景区', activities: { morning, afternoon, evening },
 *          attractions: [...], dining_suggestions: { lunch, dinner }, transportation } ] }
 *
 * B. 单日时间线 + 分区
 *    { destination, duration: '1天', itinerary: [
 *        { time: '08:00-09:00', activity: '游览夫子庙', transportation: '地铁3号线…' } ],
 *      attractions: [{ name, description, ticket, tip }],
 *      dining: [{ name, cuisine, recommendation, budget }],
 *      transportation: [{ type, description, cost, tip }] }
 *
 * 所以这里不写死字段名，而是做「形状探测 + 宽容映射」，两种都能渲染。
 */

type Dict = Record<string, unknown>

function isDict(value: unknown): value is Dict {
  return Boolean(value) && typeof value === 'object' && !Array.isArray(value)
}

function pickString(...values: unknown[]): string {
  for (const value of values) {
    if (typeof value === 'string' && value.trim()) return value.trim()
    if (typeof value === 'number') return String(value)
  }
  return ''
}

function toStringList(value: unknown): string[] {
  if (Array.isArray(value)) {
    return value
      .map((item) => (typeof item === 'string' ? item : pickString(item, isDict(item) ? item.name : '')))
      .filter(Boolean)
  }
  if (typeof value === 'string' && value.trim()) {
    return value
      .split(/[,，、;；]/)
      .map((item) => item.trim())
      .filter(Boolean)
  }
  return []
}

/** 去掉 ```json ... ``` 围栏，返回围栏内部文本；没有围栏时返回原文。 */
export function stripMarkdownFence(raw: string): string {
  const text = raw.trim()
  const fenced = /^```[a-zA-Z]*\s*\n?([\s\S]*?)\n?```$/.exec(text)
  return fenced ? fenced[1].trim() : text
}

/**
 * 把 AI 返回的字符串还原成对象。
 *
 * 依次尝试：直接 parse → 剥围栏 parse → 从首个括号截到末尾配对字符 parse。
 * 全部失败返回 null，调用方回退到 Markdown 渲染。
 */
export function extractStructured(raw: unknown): unknown | null {
  if (raw === null || raw === undefined) return null
  if (typeof raw === 'object') return raw
  if (typeof raw !== 'string') return null

  const text = raw.trim()
  if (!text) return null

  const candidates = [text, stripMarkdownFence(text)]

  // 「JSON 被当成字符串再序列化一层」：首尾带引号，先解一层字符串
  if (text.startsWith('"') && text.endsWith('"')) {
    try {
      const once = JSON.parse(text)
      if (typeof once === 'string') {
        const nested = extractStructured(once)
        if (nested !== null) return nested
      }
    } catch {
      // 不是合法字符串字面量，忽略
    }
  }

  const firstBrace = text.search(/[[{]/)
  if (firstBrace > 0) {
    candidates.push(text.slice(firstBrace))
  }

  for (const candidate of candidates) {
    const trimmed = candidate.trim()
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) continue
    try {
      const parsed: unknown = JSON.parse(trimmed)
      // 有些实现会把 JSON 再序列化一层，需要二次解析
      if (typeof parsed === 'string') {
        try {
          return JSON.parse(parsed)
        } catch {
          return null
        }
      }
      return parsed
    } catch {
      const end = Math.max(trimmed.lastIndexOf('}'), trimmed.lastIndexOf(']'))
      if (end > 0) {
        try {
          return JSON.parse(trimmed.slice(0, end + 1))
        } catch {
          // 继续下一个候选
        }
      }
    }
  }
  return null
}

/** 一条日程：要么是「上午/下午/晚上」，要么是「08:00-09:00」这样的时间段。 */
export interface ItinerarySlot {
  label: string
  text: string
  meta: string
}

export interface ItineraryDay {
  day: number
  theme: string
  slots: ItinerarySlot[]
  attractions: string[]
  lunch: string
  dinner: string
  transportation: string
}

/** 分区条目：景点 / 餐饮 / 交通共用。 */
export interface ItineraryItem {
  name: string
  detail: string
  meta: string[]
}

export interface ItineraryDoc {
  destination: string
  duration: string
  budget: string
  summary: string
  days: ItineraryDay[]
  attractions: ItineraryItem[]
  dining: ItineraryItem[]
  transport: ItineraryItem[]
}

const FIXED_SLOTS: { key: string; label: string }[] = [
  { key: 'morning', label: '上午' },
  { key: 'afternoon', label: '下午' },
  { key: 'evening', label: '晚上' },
]

function buildSlots(entry: Dict): ItinerarySlot[] {
  const activities = isDict(entry.activities)
    ? entry.activities
    : isDict(entry.arrangement)
      ? entry.arrangement
      : isDict(entry.schedule)
        ? entry.schedule
        : null

  if (activities) {
    return FIXED_SLOTS.map((slot) => ({
      label: slot.label,
      text: pickString(activities[slot.key], activities[slot.key === 'morning' ? 'am' : slot.key === 'afternoon' ? 'pm' : 'night']),
      meta: '',
    })).filter((slot) => slot.text)
  }

  // 形状 B：时间段 + 活动
  const time = pickString(entry.time, entry.period, entry.when)
  const activity = pickString(entry.activity, entry.plan, entry.content, entry.description)
  if (time || activity) {
    return [
      {
        label: time || '安排',
        text: activity,
        meta: pickString(entry.transportation, entry.transport, entry.traffic),
      },
    ]
  }

  return []
}

function normalizeItem(value: unknown): ItineraryItem | null {
  if (typeof value === 'string') {
    return value.trim() ? { name: value.trim(), detail: '', meta: [] } : null
  }
  if (!isDict(value)) return null
  const name = pickString(value.name, value.title, value.type, value.poi)
  const detail = pickString(value.description, value.recommendation, value.detail, value.intro, value.activity)
  const meta = [
    pickString(value.ticket, value.price),
    pickString(value.cost),
    pickString(value.cuisine),
    pickString(value.budget),
    pickString(value.tip, value.note, value.tips),
  ].filter(Boolean)
  if (!name && !detail) return null
  return { name: name || detail, detail: detail === name ? '' : detail, meta }
}

function normalizeItems(value: unknown): ItineraryItem[] {
  if (!Array.isArray(value)) return []
  return value.map(normalizeItem).filter((item): item is ItineraryItem => Boolean(item))
}

/**
 * 把任意形状的行程对象规整成 {@link ItineraryDoc}。
 * 识别不出任何日程/分区时返回 null，让调用方回退到 Markdown。
 */
export function normalizeItinerary(value: unknown): ItineraryDoc | null {
  if (!isDict(value)) return null

  // 外壳形态：{ destination, days, itinerary: "<模型原始输出的 JSON 字符串>", source }
  // 先把字符串字段解开，再用外层补齐 destination/duration
  let root: Dict = value
  if (typeof value.itinerary === 'string') {
    const inner = extractStructured(value.itinerary)
    if (isDict(inner)) {
      root = { ...inner }
      if (!root.destination && value.destination) root.destination = value.destination
      if (!root.duration && value.days) root.duration = `${value.days} 天`
      if (!root.budget && value.budget) root.budget = String(value.budget)
    }
  }

  const rawDays = Array.isArray(root.itinerary)
    ? root.itinerary
    : Array.isArray(root.days)
      ? root.days
      : Array.isArray(root.schedule)
        ? root.schedule
        : []

  const dayEntries = rawDays.filter(isDict)

  // 形状判定：条目里出现 day/dayIndex 才是「一天一条」；
  // 否则是「一条一个时段」的时间线，应当合并成同一天，而不是拆成 N 天。
  const isMultiDay = dayEntries.some((entry) => entry.day !== undefined || entry.dayIndex !== undefined)

  const buildDay = (entry: Dict, index: number): ItineraryDay => {
    const dining = isDict(entry.dining_suggestions)
      ? entry.dining_suggestions
      : isDict(entry.diningSuggestions)
        ? entry.diningSuggestions
        : isDict(entry.meals)
          ? entry.meals
          : {}
    return {
      day: Number(entry.day ?? entry.dayIndex ?? index + 1) || index + 1,
      theme: pickString(entry.theme, entry.title, entry.topic),
      slots: buildSlots(entry),
      attractions: toStringList(entry.attractions ?? entry.spots ?? entry.places),
      lunch: pickString(dining.lunch, dining.noon),
      dinner: pickString(dining.dinner, dining.evening),
      transportation: pickString(entry.transportation, entry.transport, entry.transit),
    }
  }

  const days: ItineraryDay[] = isMultiDay
    ? dayEntries.map(buildDay)
    : dayEntries.length
      ? [
          {
            day: 1,
            theme: '',
            slots: dayEntries.flatMap((entry) => buildSlots(entry)),
            attractions: dayEntries.flatMap((entry) =>
              toStringList(entry.attractions ?? entry.spots ?? entry.places),
            ),
            lunch: pickString(...dayEntries.map((e) => buildDay(e, 0).lunch)),
            dinner: pickString(...dayEntries.map((e) => buildDay(e, 0).dinner)),
            transportation: '',
          },
        ]
      : []

  const attractions = normalizeItems(root.attractions ?? root.spots)
  const dining = normalizeItems(root.dining ?? root.restaurants ?? root.food)
  const transport = normalizeItems(root.transportation ?? root.transport ?? root.transit)

  const hasDays = days.some(
    (day) => day.slots.length || day.attractions.length || day.lunch || day.dinner || day.transportation,
  )
  const hasSections = attractions.length || dining.length || transport.length

  if (!hasDays && !hasSections && !days.length) {
    return null
  }

  return {
    destination: pickString(root.destination, root.city, root.target, value.destination),
    duration: pickString(root.duration, root.daysCount, root.tripDuration),
    budget: pickString(root.budget, root.cost, root.totalBudget),
    summary: pickString(root.summary, root.overview, root.description),
    days: hasDays ? days : [],
    attractions,
    dining,
    transport,
  }
}

/** 结果里是否有可展示的内容。 */
export function hasStructuredContent(value: unknown): boolean {
  if (value === null || value === undefined) return false
  if (typeof value === 'string') return value.trim().length > 0
  if (Array.isArray(value)) return value.length > 0
  if (isDict(value)) return Object.keys(value).length > 0
  return true
}
