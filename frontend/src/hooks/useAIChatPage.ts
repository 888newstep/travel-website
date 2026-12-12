import { useEffect, useMemo, useRef, useState } from 'react'
import { aiApi } from '../api/ai.api'

interface TabItem {
  key: string
  label: string
}

interface ChatMessage {
  role: 'user' | 'assistant'
  content: string
}

// 「AI 对话」和「旅行顾问」原本是两个 tab，但界面上都是"发一句话、收一段回复"，
// 接口不同而已（chat 单轮 / smartAssistant 支持连续追问），对用户是重复能力，合并为一个。
const defaultTabs: TabItem[] = [
  { key: 'chat', label: '对话' },
  { key: 'recommend', label: '推荐' },
  { key: 'itinerary', label: '行程生成' },
  { key: 'image', label: '识图' },
  { key: 'plan', label: '路线规划' },
]

export function stringifyResult(value: unknown) {
  if (typeof value === 'string') {
    return value
  }

  return JSON.stringify(value, null, 2)
}

function asRecord(value: unknown): Record<string, unknown> | null {
  return typeof value === 'object' && value !== null ? (value as Record<string, unknown>) : null
}

function getMessageText(value: unknown) {
  const record = asRecord(value)
  if (typeof record?.response === 'string' && record.response) {
    return record.response
  }

  const nested = asRecord(record?.data)
  if (typeof nested?.response === 'string' && nested.response) {
    return nested.response
  }

  return stringifyResult(value)
}

function getAIErrorMessage(error: unknown): string {
  const message = error instanceof Error ? error.message : ''

  if (message.includes('timeout')) {
    return 'AI 服务响应超时，请稍后重试。'
  }

  if (message.includes('401')) {
    return '当前 AI 接口鉴权失败，请重新登录或检查后端权限配置。'
  }

  return `请求失败${message ? `：${message}` : '，请稍后再试。'}`
}

function parseKeyValueText(value: string) {
  const result: Record<string, string | boolean> = {}

  value
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean)
    .forEach((item) => {
      const [key, raw] = item.split(':')
      if (!key) {
        return
      }
      result[key.trim()] = raw ? raw.trim() : true
    })

  return result
}

export function useAIChatPage() {
  const tabs = defaultTabs
  const [activeTab, setActiveTab] = useState('chat')

  const [input, setInput] = useState('')
  const [loading, setLoading] = useState(false)
  const [messages, setMessages] = useState<ChatMessage[]>([])

  const [recommendForm, setRecommendForm] = useState({
    location: '',
    budget: '',
    duration: '',
    preferences: '',
  })
  const [recommendLoading, setRecommendLoading] = useState(false)
  const [recommendError, setRecommendError] = useState('')
  const [recommendResults, setRecommendResults] = useState<unknown[]>([])

  const [itineraryForm, setItineraryForm] = useState({ destination: '', days: '', budget: '' })
  const [itineraryLoading, setItineraryLoading] = useState(false)
  const [itineraryError, setItineraryError] = useState('')
  const [itineraryResult, setItineraryResult] = useState<unknown>(null)

  // 识图改成上传本地图片：之前只让填图片地址，等于要求用户先把照片传到公网图床
  const [imageForm, setImageForm] = useState<{ type: string; file: File | null; previewUrl: string }>({
    type: 'scene',
    file: null,
    previewUrl: '',
  })
  const [imageTypeOptions, setImageTypeOptions] = useState<{ value: string; label: string }[]>([
    { value: 'scene', label: '景点识别' },
    { value: 'dish', label: '美食识别' },
    { value: 'ocr', label: '文字提取' },
  ])
  const [imageLoading, setImageLoading] = useState(false)
  const [imageResult, setImageResult] = useState<unknown>(null)
  const [imageError, setImageError] = useState('')


  const [planForm, setPlanForm] = useState({ preferences: '', constraints: '' })
  const [planLoading, setPlanLoading] = useState(false)
  const [planResult, setPlanResult] = useState<unknown>(null)
  const [planError, setPlanError] = useState('')

  const chatBoxRef = useRef<HTMLDivElement | null>(null)

  useEffect(() => {
    aiApi
      .getImageAnalysisTypes()
      .then((response) => {
        if (Array.isArray(response) && response.length) {
          setImageTypeOptions(response)
        }
      })
      .catch(() => {})
  }, [])

  useEffect(() => {
    if (chatBoxRef.current) {
      chatBoxRef.current.scrollTop = chatBoxRef.current.scrollHeight
    }
  }, [messages, loading])


  const totalMessages = useMemo(
    () => messages.length,
    [messages.length],
  )
  const activeLabel = useMemo(() => tabs.find((tab) => tab.key === activeTab)?.label || '对话', [tabs, activeTab])

  async function sendMessage() {
    const text = input.trim()
    if (!text || loading) {
      return
    }

    setMessages((current) => [...current, { role: 'user', content: text }])
    setInput('')
    setLoading(true)

    try {
      // 统一走支持连续追问的接口，避免"对话"和"顾问"两个入口给出不同质量的答案
      const response = await aiApi.smartAssistant(text)
      setMessages((current) => [...current, { role: 'assistant', content: getMessageText(response) }])
    } catch (error) {
      setMessages((current) => [...current, { role: 'assistant', content: getAIErrorMessage(error) }])
    } finally {
      setLoading(false)
    }
  }

  async function getRecommendation() {
    setRecommendError('')
    setRecommendResults([])
    setRecommendLoading(true)

    const payload: Record<string, unknown> = {}
    if (recommendForm.location) payload.location = recommendForm.location
    if (recommendForm.budget) payload.budget = Number(recommendForm.budget)
    if (recommendForm.duration) payload.duration = Number(recommendForm.duration)
    if (recommendForm.preferences) {
      payload.preferences = recommendForm.preferences
        .split(',')
        .map((item) => item.trim())
        .filter(Boolean)
    }

    try {
      const response = await aiApi.getTravelRecommendation(payload)
      const result: unknown = response?.data ?? response

      if (Array.isArray(result)) {
        setRecommendResults(result)
      } else {
        const recommendations = asRecord(result)?.recommendations
        setRecommendResults(Array.isArray(recommendations) ? recommendations : [result])
      }
    } catch (error) {
      setRecommendError(getAIErrorMessage(error))
    } finally {
      setRecommendLoading(false)
    }
  }

  async function generateItinerary() {
    setItineraryError('')
    setItineraryResult(null)
    setItineraryLoading(true)

    try {
      const response = await aiApi.generateItinerary({
        destination: itineraryForm.destination || '热门城市',
        days: Number(itineraryForm.days) || 1,
        budget: itineraryForm.budget ? Number(itineraryForm.budget) : undefined,
      })
      setItineraryResult(response?.data ?? response)
    } catch (error) {
      setItineraryError(getAIErrorMessage(error))
    } finally {
      setItineraryLoading(false)
    }
  }

  function selectImageFile(file: File | null) {
    setImageForm((current) => {
      if (current.previewUrl) {
        URL.revokeObjectURL(current.previewUrl)
      }
      return { ...current, file, previewUrl: file ? URL.createObjectURL(file) : '' }
    })
    setImageError('')
    setImageResult(null)
  }

  async function analyzeImage() {
    if (!imageForm.file) {
      setImageError('请先选择一张图片')
      return
    }

    setImageError('')
    setImageResult(null)
    setImageLoading(true)

    try {
      const response = await aiApi.analyzeImageUpload(imageForm.file, imageForm.type)
      // 后端把识别正文包在 details 里：直接渲染整包会看到「嵌套 JSON」，
      // 只把 details 交给渲染层，正文才能按 Markdown 铺开。
      const payload: unknown = response?.data ?? response
      const details = asRecord(payload)?.details
      setImageResult(details ?? payload)
    } catch (error) {
      setImageError(getAIErrorMessage(error))
    } finally {
      setImageLoading(false)
    }
  }

  async function planRoute() {
    setPlanError('')
    setPlanResult(null)
    setPlanLoading(true)

    try {
      const response = await aiApi.planSmartRoute({
        preferences: parseKeyValueText(planForm.preferences),
        constraints: parseKeyValueText(planForm.constraints),
      })
      setPlanResult(response?.data ?? response)
    } catch (error) {
      setPlanError(getAIErrorMessage(error))
    } finally {
      setPlanLoading(false)
    }
  }

  return {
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
    selectImageFile,
    planRoute,
  }
}
