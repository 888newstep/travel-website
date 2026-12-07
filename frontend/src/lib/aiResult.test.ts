import { describe, expect, it } from 'vitest'
import { extractStructured, normalizeItinerary } from './aiResult'

/** 形状 A：多日行程（day / theme / activities） */
const MULTI_DAY = {
  destination: '南京',
  duration: '2天',
  budget: '不超过3000元',
  itinerary: [
    {
      day: 1,
      theme: '钟山风景区',
      activities: { morning: '游中山陵', afternoon: '明孝陵', evening: '夫子庙夜游' },
      attractions: ['中山陵', '明孝陵'],
      dining_suggestions: { lunch: '景区周边简餐', dinner: '鸭血粉丝汤' },
      transportation: '地铁2号线',
    },
    {
      day: 2,
      theme: '博物馆与城市风光',
      activities: { morning: '南京博物院', afternoon: '玄武湖公园' },
      attractions: ['南京博物院'],
      dining_suggestions: { lunch: '博物馆周边' },
      transportation: '地铁2号线',
    },
  ],
}

/** 形状 B：单日时间线 + 分区（time / activity，顶层 attractions/dining/transportation） */
const TIMELINE = {
  destination: '南京',
  duration: '1天',
  budget: '中等预算',
  itinerary: [
    { time: '08:00-09:00', activity: '游览夫子庙', transportation: '地铁3号线到大行宫站' },
    { time: '09:00-11:00', activity: '参观科举博物馆', transportation: '步行 5 分钟' },
  ],
  attractions: [
    { name: '夫子庙', description: '南京的文化中心', ticket: '免费', tip: '避开节假日' },
  ],
  dining: [{ name: '回味鸭血粉丝汤', cuisine: '南京菜', recommendation: '汤头鲜美', budget: '中等' }],
  transportation: [{ type: '地铁', description: '南京地铁覆盖主要景点', cost: '单程3-8元' }],
}

describe('extractStructured', () => {
  it('直接解析纯 JSON 对象', () => {
    expect(extractStructured('{"a":1}')).toEqual({ a: 1 })
  })

  it('剥离 ```json 围栏后解析', () => {
    expect(extractStructured('```json\n{"a":1}\n```')).toEqual({ a: 1 })
  })

  it('丢弃 JSON 前后的解释性文字', () => {
    expect(extractStructured('好的，方案如下：{"a":1}\n希望有帮助')).toEqual({ a: 1 })
  })

  it('解析二次转义的 JSON 字符串', () => {
    const doubleEncoded = JSON.stringify(JSON.stringify({ a: 1 }))
    expect(extractStructured(doubleEncoded)).toEqual({ a: 1 })
  })

  it('非 JSON 文本返回 null', () => {
    expect(extractStructured('抱歉我无法完成')).toBeNull()
  })
})

describe('normalizeItinerary', () => {
  it('识别多日行程的上午/下午/晚上', () => {
    const doc = normalizeItinerary(MULTI_DAY)
    expect(doc).not.toBeNull()
    expect(doc!.destination).toBe('南京')
    expect(doc!.days).toHaveLength(2)
    expect(doc!.days[0].theme).toBe('钟山风景区')
    expect(doc!.days[0].slots.map((s) => s.label)).toEqual(['上午', '下午', '晚上'])
    expect(doc!.days[0].slots[0].text).toBe('游中山陵')
    expect(doc!.days[0].lunch).toBe('景区周边简餐')
    expect(doc!.days[1].dinner).toBe('')
  })

  it('识别单日时间线 + 顶层分区', () => {
    const doc = normalizeItinerary(TIMELINE)
    expect(doc).not.toBeNull()
    expect(doc!.days).toHaveLength(1)
    expect(doc!.days[0].slots[0].label).toBe('08:00-09:00')
    expect(doc!.days[0].slots[0].text).toBe('游览夫子庙')
    expect(doc!.days[0].slots[0].meta).toBe('地铁3号线到大行宫站')
    expect(doc!.attractions[0].name).toBe('夫子庙')
    expect(doc!.attractions[0].meta).toContain('免费')
    expect(doc!.dining[0].meta).toContain('南京菜')
    expect(doc!.transport[0].name).toBe('地铁')
  })

  it('解开「itinerary 为 JSON 字符串」的外壳', () => {
    const wrapped = {
      destination: '南京',
      days: 1,
      source: 'qwen',
      itinerary: '```json\n' + JSON.stringify(TIMELINE) + '\n```',
    }
    const doc = normalizeItinerary(wrapped)
    expect(doc).not.toBeNull()
    expect(doc!.destination).toBe('南京')
    expect(doc!.days[0].slots[0].text).toBe('游览夫子庙')
  })

  it('完全没有行程内容时返回 null，交给调用方回退', () => {
    expect(normalizeItinerary({ foo: 'bar' })).toBeNull()
    expect(normalizeItinerary('纯文本')).toBeNull()
  })
})
