interface CuisineTheme {
  icon: string
  gradient: string
}

const DEFAULT_THEME: CuisineTheme = {
  icon: '🍽️',
  gradient: 'from-slate-100 via-white to-slate-50',
}

/**
 * 菜系 → 视觉主题映射。
 *
 * 为什么不用照片：餐厅配图的语义要求最高——用户看到蒲公英会以为走错了页面。
 * 在没有真实菜品资产的情况下，用「菜系图标 + 暖色渐变」表达分类，
 * 比随机风景照更诚实，也更稳定（零外网依赖）。
 */
const CUISINE_THEMES: { match: RegExp; theme: CuisineTheme }[] = [
  // —— 火锅 / 辣 ——
  { match: /火锅|串串|麻辣烫|冒菜/, theme: { icon: '🍲', gradient: 'from-orange-100 via-amber-50 to-rose-50' } },
  { match: /川菜|渝菜|重庆菜|湘菜|江西菜|辣/, theme: { icon: '🌶️', gradient: 'from-rose-100 via-orange-50 to-amber-50' } },
  // —— 粤 / 潮汕 ——
  { match: /潮汕|潮州|打冷/, theme: { icon: '🍲', gradient: 'from-rose-100 via-amber-50 to-orange-50' } },
  { match: /粤菜|广式|茶点|点心|港式/, theme: { icon: '🥟', gradient: 'from-amber-100 via-yellow-50 to-orange-50' } },
  // —— 京津冀鲁 ——
  { match: /北京菜|京菜|烤鸭|涮肉/, theme: { icon: '🍜', gradient: 'from-amber-100 via-orange-50 to-red-50' } },
  { match: /鲁菜|山东菜|胶东/, theme: { icon: '🥘', gradient: 'from-orange-100 via-amber-50 to-yellow-50' } },
  // —— 江浙沪 ——
  { match: /上海菜|本帮|江浙|淮扬|江南|徽菜/, theme: { icon: '🥢', gradient: 'from-emerald-100 via-teal-50 to-sky-50' } },
  { match: /浙菜|杭帮|苏菜|苏帮|无锡菜/, theme: { icon: '🐟', gradient: 'from-teal-100 via-emerald-50 to-sky-50' } },
  // —— 西北 / 中原 ——
  { match: /陕菜|陕西|西北|清真|西安/, theme: { icon: '🥙', gradient: 'from-amber-100 via-orange-50 to-stone-50' } },
  { match: /河南菜|豫菜|山西菜|晋菜/, theme: { icon: '🍜', gradient: 'from-yellow-100 via-amber-50 to-orange-50' } },
  // —— 海西 / 闽台 ——
  { match: /闽菜|闽南|厦门|福州菜|台湾菜/, theme: { icon: '🦐', gradient: 'from-cyan-100 via-sky-50 to-blue-50' } },
  // —— 华中 / 西南 ——
  { match: /湖北菜|鄂菜|武汉菜|热干面/, theme: { icon: '🐟', gradient: 'from-sky-100 via-cyan-50 to-blue-50' } },
  { match: /云南菜|滇菜|云贵菜|贵州菜|酸汤/, theme: { icon: '🍄', gradient: 'from-lime-100 via-emerald-50 to-teal-50' } },
  // —— 东北 ——
  { match: /东北菜|辽宁菜|吉林菜|黑龙江菜/, theme: { icon: '🥘', gradient: 'from-stone-100 via-orange-50 to-amber-50' } },
  // —— 异国料理 ——
  { match: /日料|寿司|日式|居酒屋/, theme: { icon: '🍣', gradient: 'from-sky-100 via-indigo-50 to-rose-50' } },
  { match: /韩餐|韩国|烤肉/, theme: { icon: '🍢', gradient: 'from-red-100 via-orange-50 to-amber-50' } },
  { match: /西餐|牛排|意餐|法餐|墨西哥|地中海/, theme: { icon: '🥩', gradient: 'from-stone-100 via-amber-50 to-slate-50' } },
  { match: /东南亚|泰国菜|越南菜|新马/, theme: { icon: '🥥', gradient: 'from-lime-100 via-yellow-50 to-emerald-50' } },
  // —— 品类 ——
  { match: /海鲜|水产|生蚝|蟹/, theme: { icon: '🦐', gradient: 'from-cyan-100 via-sky-50 to-blue-50' } },
  { match: /小吃|面|粉|快餐|粥|包子|饺子/, theme: { icon: '🍜', gradient: 'from-yellow-100 via-amber-50 to-orange-50' } },
  { match: /咖啡|甜点|烘焙|茶饮|糖水|冰室/, theme: { icon: '☕', gradient: 'from-amber-100 via-stone-50 to-yellow-50' } },
  { match: /素食|素菜|斋/, theme: { icon: '🥬', gradient: 'from-lime-100 via-emerald-50 to-teal-50' } },
]

export function resolveCuisineTheme(cuisineType?: string | null): CuisineTheme {
  if (!cuisineType) return DEFAULT_THEME
  for (const entry of CUISINE_THEMES) {
    if (entry.match.test(cuisineType)) return entry.theme
  }
  return DEFAULT_THEME
}

/**
 * 餐厅卡片的主题横幅：居中大图标 + 柔和光斑。
 * 高度与原先的 `<img class="h-44">` 保持一致，避免列表高度跳变。
 * 菜系与人均在卡片正文的 chip 里展示，这里不重复。
 */
/** 同菜系的卡片之间做轻微色调偏移，避免整列视觉完全重复。 */
const GRADIENT_ORDER = [
  'bg-gradient-to-br',
  'bg-gradient-to-bl',
  'bg-gradient-to-tr',
  'bg-gradient-to-tl',
]

function variantOf(seed: string, length: number): number {
  let hash = 0
  for (let i = 0; i < seed.length; i += 1) {
    hash = (hash * 31 + seed.charCodeAt(i)) >>> 0
  }
  return hash % length
}

export function CuisineBanner({
  cuisineType,
  seed,
}: {
  cuisineType?: string | null
  /** 用于稳定打散渐变的种子（一般传餐厅名） */
  seed?: string
}) {
  const theme = resolveCuisineTheme(cuisineType)
  const direction = GRADIENT_ORDER[variantOf(seed || cuisineType || 'x', GRADIENT_ORDER.length)]
  return (
    <div
      className={`relative flex h-44 w-full items-center justify-center overflow-hidden ${direction} ${theme.gradient}`}
      role="img"
      aria-label={cuisineType ? `${cuisineType}主题图` : '餐厅主题图'}
    >
      <span className="absolute -right-6 -top-8 h-28 w-28 rounded-full bg-white/45 blur-2xl" />
      <span className="absolute -bottom-10 -left-6 h-32 w-32 rounded-full bg-white/35 blur-2xl" />
      <span className="relative text-5xl drop-shadow-sm" aria-hidden="true">
        {theme.icon}
      </span>
    </div>
  )
}
