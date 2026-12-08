import ReactMarkdown from 'react-markdown'
import remarkGfm from 'remark-gfm'
import { extractStructured, hasStructuredContent, normalizeItinerary } from '../../lib/aiResult'
import { ItineraryView } from './ItineraryView'

/** 长文本里出现这些标记时按 Markdown 渲染（否则纯文本更干净）。 */
const MARKDOWN_HINT = /[-#*`|]\s|\n\n|^\s*\d+[.)]\s/

function MarkdownBlock({ text }: { text: string }) {
  return (
    <div className="markdown-body rounded-2xl border border-white/80 bg-white/85 p-5 text-sm text-slate-700 shadow-sm">
      <ReactMarkdown remarkPlugins={[remarkGfm]}>{text}</ReactMarkdown>
    </div>
  )
}

function PlainBlock({ text }: { text: string }) {
  return (
    <div className="whitespace-pre-wrap rounded-2xl border border-white/80 bg-white/85 p-5 text-sm leading-7 text-slate-700 shadow-sm">
      {text}
    </div>
  )
}

export function TextBlock({ text }: { text: string }) {
  return MARKDOWN_HINT.test(text) ? <MarkdownBlock text={text} /> : <PlainBlock text={text} />
}

/** 扁平对象（如 {name, description, matchScore}）渲染成一行一条的说明卡。 */
function FieldBlock({ data }: { data: Record<string, unknown> }) {
  const entries = Object.entries(data).filter(([, value]) => {
    if (value === null || value === undefined || value === '') return false
    return typeof value !== 'object' || Array.isArray(value) || Object.keys(value as object).length > 0
  })

  return (
    <div className="rounded-2xl border border-white/80 bg-white/85 p-5 shadow-sm">
      <dl className="space-y-2">
        {entries.map(([key, value]) => {
          const text =
            typeof value === 'string'
              ? value
              : Array.isArray(value)
                ? value.map((item) => (typeof item === 'string' ? item : JSON.stringify(item))).join(' · ')
                : JSON.stringify(value)
          return (
            <div key={key} className="flex flex-col gap-1 sm:flex-row sm:gap-3">
              <dt className="w-28 shrink-0 text-xs uppercase tracking-[0.12em] text-slate-400">{key}</dt>
              <dd className="flex-1 text-sm leading-6 text-slate-700">
                {MARKDOWN_HINT.test(text) ? <MarkdownBlock text={text} /> : text}
              </dd>
            </div>
          )
        })}
      </dl>
    </div>
  )
}

/** 原始 JSON 兜底，默认折叠——需要排查时才展开，不占版面。 */
function RawFallback({ value }: { value: unknown }) {
  return (
    <details className="rounded-2xl border border-slate-200 bg-white/70 px-4 py-3">
      <summary className="cursor-pointer text-xs text-slate-400">查看原始返回</summary>
      <pre className="mt-3 max-h-72 overflow-auto whitespace-pre-wrap break-all text-xs text-slate-500">
        {typeof value === 'string' ? value : JSON.stringify(value, null, 2)}
      </pre>
    </details>
  )
}

/**
 * AI 结果统一渲染入口。
 *
 * 渲染顺序：结构化行程 → Markdown 正文 → 字段说明卡 → 原始 JSON（折叠）。
 * 之前的实现把所有结果直接丢进 `<pre>`，用户看到的是转义后的 JSON 字符串，
 * 这是 AI 类页面最常见的「后端有数据、前端没法看」。
 */
export function AIResultView({ value }: { value: unknown }) {
  if (!hasStructuredContent(value)) {
    return <p className="text-sm text-slate-400">暂无结果</p>
  }

  const structured = extractStructured(value)

  // 1) 行程：能识别出 day 列表就渲染时间线
  const itinerary = structured ? normalizeItinerary(structured) : null
  if (itinerary) {
    return <ItineraryView doc={itinerary} />
  }

  // 2) 字符串：交给 Markdown / 纯文本
  if (typeof value === 'string') {
    return <TextBlock text={value} />
  }

  // 3) 对象
  if (structured && typeof structured === 'object' && !Array.isArray(structured)) {
    const dict = structured as Record<string, unknown>

    // 单独包了 data / result / response 的壳，拆一层再渲染
    const inner = dict.data ?? dict.result ?? dict.response
    if (inner !== undefined && Object.keys(dict).length <= 3) {
      return <AIResultView value={inner} />
    }

    // 常见字段组合：优先把「正文」用 Markdown 渲染出来
    const body = dict.response ?? dict.content ?? dict.answer ?? dict.description ?? dict.itinerary
    if (typeof body === 'string' && body.trim()) {
      const rest = { ...dict }
      for (const key of ['response', 'content', 'answer', 'description', 'itinerary']) delete rest[key]
      const restKeys = Object.keys(rest)
      return (
        <div className="space-y-3">
          <TextBlock text={body} />
          {restKeys.length ? <FieldBlock data={rest} /> : null}
          <RawFallback value={value} />
        </div>
      )
    }

    return (
      <div className="space-y-3">
        <FieldBlock data={dict} />
        <RawFallback value={value} />
      </div>
    )
  }

  // 4) 数组
  if (Array.isArray(structured)) {
    return (
      <div className="space-y-3">
        {structured.map((item, index) => (
          <AIResultView key={index} value={item} />
        ))}
      </div>
    )
  }

  return <RawFallback value={value} />
}
