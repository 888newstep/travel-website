import type { ItineraryDay, ItineraryDoc, ItineraryItem } from '../../lib/aiResult'

const SLOT_ICON = (label: string) => {
  if (label.includes('上午') || label.includes('早')) return '🌅'
  if (label.includes('下午') || label.includes('午')) return '☀️'
  if (label.includes('晚') || label.includes('夜')) return '🌙'
  return '🕒'
}

function Section({ title, items }: { title: string; items: ItineraryItem[] }) {
  if (!items.length) return null
  return (
    <div className="scenic-shell-soft p-5">
      <h4 className="text-sm font-semibold text-slate-800">{title}</h4>
      <ul className="mt-3 space-y-3">
        {items.map((item, index) => (
          <li key={`${item.name}-${index}`} className="rounded-2xl border border-slate-100 bg-white/70 px-4 py-3">
            <div className="flex flex-wrap items-baseline gap-x-2 gap-y-1">
              <span className="text-sm font-medium text-slate-900">{item.name}</span>
              {item.meta.map((meta) => (
                <span key={meta} className="rounded-full bg-sky-50 px-2 py-0.5 text-[11px] text-slate-500">
                  {meta}
                </span>
              ))}
            </div>
            {item.detail ? <p className="mt-1.5 text-sm leading-6 text-slate-600">{item.detail}</p> : null}
          </li>
        ))}
      </ul>
    </div>
  )
}

function DayCard({ day, showDayNumber }: { day: ItineraryDay; showDayNumber: boolean }) {
  const hasBody =
    day.slots.length || day.attractions.length || day.lunch || day.dinner || day.transportation
  if (!hasBody) return null

  return (
    <article className="scenic-shell-soft overflow-hidden">
      <header className="flex items-center gap-3 border-b border-slate-100 bg-gradient-to-r from-sky-50 via-white to-emerald-50 px-5 py-4">
        {showDayNumber ? (
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-sky-500 to-emerald-500 text-sm font-semibold text-white">
            {day.day}
          </span>
        ) : (
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-sky-500 to-emerald-500 text-base text-white">
            📍
          </span>
        )}
        <div className="min-w-0">
          <div className="text-xs uppercase tracking-[0.16em] text-slate-400">
            {showDayNumber ? `Day ${day.day}` : '当日安排'}
          </div>
          <h4 className="truncate text-base font-semibold text-slate-900">
            {day.theme || (showDayNumber ? `第 ${day.day} 天` : '按时间顺序游览')}
          </h4>
        </div>
      </header>

      <div className="space-y-3 px-5 py-4">
        {day.slots.map((slot, index) => (
          <div key={`${slot.label}-${index}`} className="flex gap-3">
            <span className="w-24 shrink-0 text-xs font-medium text-slate-400">
              {SLOT_ICON(slot.label)} {slot.label}
            </span>
            <div className="flex-1">
              <p className="text-sm leading-6 text-slate-700">{slot.text}</p>
              {slot.meta ? <p className="mt-1 text-xs text-slate-400">🚇 {slot.meta}</p> : null}
            </div>
          </div>
        ))}

        {day.attractions.length ? (
          <div className="flex gap-3">
            <span className="w-24 shrink-0 text-xs font-medium text-slate-400">📍 景点</span>
            <div className="flex flex-1 flex-wrap gap-2">
              {day.attractions.map((spot) => (
                <span key={spot} className="chip">
                  {spot}
                </span>
              ))}
            </div>
          </div>
        ) : null}

        {day.lunch || day.dinner ? (
          <div className="flex gap-3">
            <span className="w-24 shrink-0 text-xs font-medium text-slate-400">🍜 餐饮</span>
            <div className="flex-1 space-y-1 text-sm leading-6 text-slate-700">
              {day.lunch ? <p>午餐：{day.lunch}</p> : null}
              {day.dinner ? <p>晚餐：{day.dinner}</p> : null}
            </div>
          </div>
        ) : null}

        {day.transportation ? (
          <div className="flex gap-3">
            <span className="w-24 shrink-0 text-xs font-medium text-slate-400">🚇 交通</span>
            <p className="flex-1 text-sm leading-6 text-slate-700">{day.transportation}</p>
          </div>
        ) : null}
      </div>
    </article>
  )
}

/**
 * 行程可视化。
 *
 * 只渲染有数据的部分：缺字段就整块不出现——宁可信息少，
 * 也不用「暂无」把版面撑满；同时兼容「多日」与「单日时间线」两种模型输出。
 */
export function ItineraryView({ doc }: { doc: ItineraryDoc }) {
  const overview = [
    doc.destination ? { label: '目的地', value: doc.destination } : null,
    { label: '时长', value: doc.duration || (doc.days.length ? `${doc.days.length} 天` : '') },
    doc.budget ? { label: '预算', value: doc.budget } : null,
  ].filter((item): item is { label: string; value: string } => Boolean(item && item.value))

  const showDayNumber = doc.days.length > 1

  return (
    <div className="space-y-4">
      <div className="scenic-shell-soft p-5">
        <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
          <h3 className="text-xl font-semibold text-slate-900">
            {doc.destination ? `${doc.destination}行程方案` : '行程方案'}
          </h3>
          <span className="chip">AI 生成 · 仅供参考</span>
        </div>
        {doc.summary ? <p className="mt-3 text-sm leading-7 text-slate-600">{doc.summary}</p> : null}
        {overview.length ? (
          <dl className="mt-4 grid gap-3 sm:grid-cols-3">
            {overview.map((item) => (
              <div key={item.label} className="rounded-2xl border border-white/80 bg-white/70 px-4 py-3">
                <dt className="text-xs uppercase tracking-[0.16em] text-slate-400">{item.label}</dt>
                <dd className="mt-1 text-sm font-semibold text-slate-800">{item.value}</dd>
              </div>
            ))}
          </dl>
        ) : null}
      </div>

      {doc.days.map((day, index) => (
        <DayCard key={`${day.day}-${index}`} day={day} showDayNumber={showDayNumber} />
      ))}

      <Section title="🏯 推荐景点" items={doc.attractions} />
      <Section title="🍽️ 餐饮建议" items={doc.dining} />
      <Section title="🚇 交通方式" items={doc.transport} />
    </div>
  )
}
