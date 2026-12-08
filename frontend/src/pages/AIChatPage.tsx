import ReactMarkdown from 'react-markdown'
import remarkGfm from 'remark-gfm'
import { LoadingDots } from '../components/common/LoadingDots'

import type { ReactNode } from 'react'

import { AIResultView, TextBlock } from '../components/ai/AIResultView'
import { useAIChatPage } from '../hooks/useAIChatPage'

/**
 * 识图结果展示：后端把识别正文放在 details 里（形如 {分析类型, 识别结果}），
 * 直接丢给通用渲染器会把 details 整体 JSON.stringify，用户看到的是转义字符串。
 * 这里把正文抽出来按 Markdown 铺开，其余字段收成小标签。
 */
function ImageAnalysisResult({ value, typeLabel }: { value: unknown; typeLabel?: string }) {
  const dict = value && typeof value === 'object' && !Array.isArray(value) ? (value as Record<string, unknown>) : null
  const textKey = dict
    ? ['识别结果', '识别内容', 'text', 'content', 'result'].find(
        (key) => typeof dict[key] === 'string' && String(dict[key]).trim(),
      )
    : undefined
  const text = textKey && dict ? String(dict[textKey]) : ''

  if (!text) return <AIResultView value={value} />

  const extras = Object.entries(dict as Record<string, unknown>).filter(
    ([key, item]) =>
      key !== textKey &&
      key !== '分析类型' &&
      typeof item === 'string' &&
      item.trim() &&
      item.length <= 24,
  )

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-2 text-xs">
        {typeLabel ? (
          <span className="rounded-full bg-sky-50 px-3 py-1 font-medium text-sky-700">分析类型 · {typeLabel}</span>
        ) : null}
        {extras.map(([key, item]) => (
          <span key={key} className="rounded-full bg-slate-100 px-3 py-1 text-slate-600">
            {key} · {String(item)}
          </span>
        ))}
      </div>
      <TextBlock text={text} />
    </div>
  )
}

function SectionHint({ title, description }: { title: string; description: string }) {
  return (
    <div className="mb-4 flex flex-col gap-1">
      <h2 className="text-xl font-semibold text-slate-900">{title}</h2>

      <p className="text-sm text-slate-500">{description}</p>
    </div>
  )
}

function MessageBubble({ role, content }: { role: 'user' | 'assistant'; content: string }) {
  const isUser = role === 'user'
  return (
    <div
      className={`rounded-2xl px-4 py-3 text-sm ${
        isUser
          ? 'ml-auto max-w-[80%] bg-gradient-to-r from-sky-500 to-emerald-500 text-white'
          : 'max-w-[85%] border border-white/80 bg-white/85 text-slate-700 shadow-sm'
      }`}
    >
      {isUser ? (
        <span className="whitespace-pre-wrap">{content}</span>
      ) : (
        <div className="markdown-body">
          <ReactMarkdown remarkPlugins={[remarkGfm]}>{content}</ReactMarkdown>
        </div>
      )}
    </div>
  )
}

function FeedbackPanel({
  error,
  loading,
  children,
}: {
  error?: string | null
  loading?: boolean
  children?: ReactNode
}) {
  return (
    <>
      {error ? <div className="mt-4 text-sm text-red-600">{error}</div> : null}

      {loading ? (
        <div className="mt-4">
          <LoadingDots />
        </div>
      ) : null}

      {children}
    </>
  )
}

export function AIChatPage() {
  const {
    tabs,
    activeTab,
    setActiveTab,
    input,
    setInput,
    loading,
    messages,
    recommendForm,
    setRecommendForm,
    recommendLoading,
    recommendError,
    recommendResults,
    itineraryForm,
    setItineraryForm,
    itineraryLoading,
    itineraryError,
    itineraryResult,
    imageForm,
    setImageForm,
    imageTypeOptions,
    imageLoading,
    imageResult,
    imageError,
    selectImageFile,
    planForm,
    setPlanForm,
    planLoading,
    planResult,
    planError,
    chatBoxRef,
    totalMessages,
    activeLabel,
    sendMessage,
    getRecommendation,
    generateItinerary,
    analyzeImage,
    planRoute,
  } = useAIChatPage()

  return (
    <div className="app-container animate-fade-in pb-16 pt-4 md:pt-6">
      <section className="scenic-shell edge-glow animate-slide-up overflow-hidden px-6 py-7 sm:px-8 sm:py-8">
        <div className="scenic-orb scenic-orb-sky -left-16 top-8 h-40 w-40" />

        <div className="scenic-orb scenic-orb-emerald right-0 top-0 h-48 w-48" />

        <div className="relative">
          <div className="grid gap-8 xl:grid-cols-[1.08fr_0.92fr] xl:items-center">
            <div>
              <span className="section-kicker">智能助手</span>

              <div className="mt-3 flex flex-wrap gap-2">
                <span className="chip">AI 旅行助手</span>

                <span className="chip">真实图像识别</span>

                <span className="chip">智能出行建议</span>
              </div>

              <h1 className="text-3xl font-semibold tracking-tight text-slate-900 md:text-4xl">
                让 AI 成为你的随行旅行顾问
              </h1>

              <p className="mt-4 max-w-2xl text-sm leading-7 text-slate-600 md:text-base">
                这里整合了对话问答、景点推荐、行程生成、真实图像识别与本地约束排程，所有入口都对应当前可验证实现。
              </p>

              <div className="mt-6 grid gap-3 sm:grid-cols-3">
                <div className="metric-card rounded-2xl px-4 py-4">
                  <div className="text-xs text-slate-500">功能模块</div>

                  <div className="mt-2 text-2xl font-semibold text-slate-900">{tabs.length}</div>
                </div>

                <div className="metric-card rounded-2xl px-4 py-4">
                  <div className="text-xs text-slate-500">当前模式</div>

                  <div className="mt-2 text-2xl font-semibold text-slate-900">{activeLabel}</div>
                </div>

                <div className="metric-card rounded-2xl px-4 py-4">
                  <div className="text-xs text-slate-500">会话消息</div>

                  <div className="mt-2 text-2xl font-semibold text-slate-900">{totalMessages}</div>
                </div>
              </div>
            </div>


          </div>
        </div>
      </section>

      {/* 能力切换条：原来这里是一整块「功能导航」卡片（大标题 + 说明 + 当前模式），
          和顶部主导航形成第二条导航、抢层级；现在压缩成一行 segmented 切换。 */}
      <div className="mb-6 mt-6 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
        <div className="scrollbar-hide flex gap-1 overflow-x-auto rounded-full border border-sky-200/70 bg-sky-50/90 p-1.5">
          {tabs.map((tab) => (
            <button
              key={tab.key}
              type="button"
              onClick={() => setActiveTab(tab.key)}
              className={`tab-pill ${activeTab === tab.key ? 'tab-pill-active' : 'tab-pill-idle'}`}
            >
              {tab.label}
            </button>
          ))}
        </div>
        <span className="shrink-0 text-xs text-slate-400">
          当前：{activeLabel} · 共 {totalMessages} 条会话
        </span>
      </div>

      {activeTab === 'chat' ? (
        <section className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHint
            title="对话"
            description="提问目的地攻略、交通方式、天气准备和景点选择；可以直接连续追问，上下文会延续。"
          />

          <div
            ref={chatBoxRef}
            className="h-96 space-y-3 overflow-y-auto rounded-2xl border border-slate-100 bg-white/75 p-4"
          >
            {!messages.length ? (
              <div className="rounded-2xl border border-dashed border-sky-200 bg-white/80 px-4 py-4 text-sm text-slate-500">
                试试输入：三天两晚杭州轻松游怎么安排？
              </div>
            ) : null}

            {messages.map((message, index) => (
              <MessageBubble key={index} role={message.role} content={message.content} />
            ))}

            {loading ? (
              <div className="rounded-2xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-500">
                <LoadingDots />
              </div>
            ) : null}
          </div>

          <div className="mt-4 flex gap-3">
            <input
              value={input}

              onChange={(event) => setInput(event.target.value)}

              onKeyDown={(event) => event.key === 'Enter' && sendMessage()}

              placeholder="输入你的旅行问题，例如：亲子游适合住在哪个区域？"

              className="search-input flex-1"
            />

            <button onClick={sendMessage} className="btn-primary">
              发送
            </button>
          </div>
        </section>
      ) : null}

      {activeTab === 'recommend' ? (
        <section className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHint title="智能推荐" description="根据城市、预算、时长与偏好返回更匹配的景点或旅行建议。" />

          <div className="grid gap-4 md:grid-cols-2">
            <input
              value={recommendForm.location}

              onChange={(event) => setRecommendForm((current) => ({ ...current, location: event.target.value }))}

              placeholder="出发地或目的地"

              className="search-input"
            />

            <input
              value={recommendForm.budget}

              onChange={(event) => setRecommendForm((current) => ({ ...current, budget: event.target.value }))}

              placeholder="预算，例如 3000"

              className="search-input"
            />

            <input
              value={recommendForm.duration}

              onChange={(event) => setRecommendForm((current) => ({ ...current, duration: event.target.value }))}

              placeholder="天数，例如 3"

              className="search-input"
            />

            <input
              value={recommendForm.preferences}

              onChange={(event) => setRecommendForm((current) => ({ ...current, preferences: event.target.value }))}

              placeholder="偏好，用逗号分隔：自然风光, 美食, 亲子"

              className="search-input"
            />
          </div>

          <button onClick={getRecommendation} className="btn-primary mt-4">
            获取推荐
          </button>

          <FeedbackPanel error={recommendError} loading={recommendLoading}>
            {recommendResults.length ? (
              <div className="mt-4 grid gap-4 md:grid-cols-2">
                {recommendResults.map((item, index) => (
                  <AIResultView key={index} value={item} />
                ))}
              </div>
            ) : null}
          </FeedbackPanel>
        </section>
      ) : null}

      {activeTab === 'itinerary' ? (
        <section className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHint title="行程生成" description="为指定目的地生成多日行程，适合出行前快速起草方案。" />

          <div className="grid gap-4 md:grid-cols-3">
            <input
              value={itineraryForm.destination}

              onChange={(event) => setItineraryForm((current) => ({ ...current, destination: event.target.value }))}

              placeholder="目的地，例如 苏州"

              className="search-input"
            />

            <input
              value={itineraryForm.days}

              onChange={(event) => setItineraryForm((current) => ({ ...current, days: event.target.value }))}

              placeholder="旅行天数"

              className="search-input"
            />

            <input
              value={itineraryForm.budget}

              onChange={(event) => setItineraryForm((current) => ({ ...current, budget: event.target.value }))}

              placeholder="预算，可选"

              className="search-input"
            />
          </div>

          <button onClick={generateItinerary} className="btn-primary mt-4">
            生成行程
          </button>

          <FeedbackPanel error={itineraryError} loading={itineraryLoading}>
            {itineraryResult ? (
              <div className="mt-4">
                <AIResultView value={itineraryResult} />
              </div>
            ) : null}
          </FeedbackPanel>
        </section>
      ) : null}

      {activeTab === 'image' ? (
        <section className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHint
            title="识图"
            description="上传一张景点、菜品或带文字的图片，由多模态模型读取画面内容并给出识别结果。"
          />

          <div className="grid gap-4 md:grid-cols-[1fr_220px]">
            <label
              className="flex cursor-pointer items-center justify-center rounded-2xl border-2 border-dashed border-slate-200 px-4 py-6 text-sm text-slate-500 transition-colors hover:border-sky-300 hover:bg-sky-50/40"
              onDragOver={(event) => event.preventDefault()}
              onDrop={(event) => {
                event.preventDefault()
                const dropped = event.dataTransfer.files?.[0]
                if (dropped && dropped.type.startsWith('image/')) {
                  selectImageFile(dropped)
                }
              }}
            >
              <input
                type="file"
                accept="image/*"
                className="hidden"
                onChange={(event) => selectImageFile(event.target.files?.[0] ?? null)}
              />
              {imageForm.file ? (
                <span className="text-slate-600">
                  已选择：{imageForm.file.name}
                  <span className="ml-2 text-xs text-slate-400">
                    （{(imageForm.file.size / 1024 / 1024).toFixed(2)} MB，点击可重选）
                  </span>
                </span>
              ) : (
                <span>点击选择或把图片拖到这里（jpg / png / webp，≤ 10 MB）</span>
              )}
            </label>

            <select
              value={imageForm.type}
              onChange={(event) => setImageForm((current) => ({ ...current, type: event.target.value }))}
              className="search-input"
            >
              {imageTypeOptions.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </div>

          {imageForm.previewUrl ? (
            <div className="mt-4">
              <img
                src={imageForm.previewUrl}
                alt="待识别图片预览"
                className="max-h-72 w-auto rounded-2xl border border-slate-200 object-contain"
              />
            </div>
          ) : null}

          <button onClick={analyzeImage} disabled={!imageForm.file || imageLoading} className="btn-primary mt-4">
            {imageLoading ? '识别中...' : '开始识别'}
          </button>

          <FeedbackPanel error={imageError} loading={imageLoading}>
            {imageResult ? (
              <div className="mt-4">
                <ImageAnalysisResult
                  value={imageResult}
                  typeLabel={imageTypeOptions.find(
                    (option) => option.value === (imageResult as Record<string, unknown>)?.分析类型,
                  )?.label}
                />
              </div>
            ) : null}
          </FeedbackPanel>
        </section>
      ) : null}

      

      {activeTab === 'plan' ? (
        <section className="scenic-shell-soft edge-glow animate-fade-in p-6">
          <SectionHint title="路线规划" description="通过偏好和限制条件生成结构化路线，适合复杂场景下快速成稿。" />

          <input
            value={planForm.preferences}

            onChange={(event) => setPlanForm((current) => ({ ...current, preferences: event.target.value }))}

            placeholder={
              '\u504f\u597d\uff0c\u4f8b\u5982\uff1a\u6175\u61d2\u8282\u594f\u3001\u4eb2\u5b50\u540c\u884c\u3001\u4e2d\u7b49\u9884\u7b97'
            }

            className="search-input"
          />

          <input
            value={planForm.constraints}

            onChange={(event) => setPlanForm((current) => ({ ...current, constraints: event.target.value }))}

            placeholder={
              '\u9650\u5236\uff0c\u4f8b\u5982\uff1a\u5e26\u5b69\u5b50\u3001\u4e09\u5929\u884c\u7a0b\u3001\u4ee5\u5730\u94c1\u4e3a\u4e3b'
            }

            className="search-input mt-4"
          />

          <button onClick={planRoute} className="btn-primary mt-4">
            生成路线
          </button>

          <FeedbackPanel error={planError} loading={planLoading}>
            {planResult ? (
              <div className="mt-4">
                <AIResultView value={planResult} />
              </div>
            ) : null}
          </FeedbackPanel>
        </section>
      ) : null}
    </div>
  )
}
