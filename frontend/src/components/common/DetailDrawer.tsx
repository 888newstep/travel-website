import { useEffect, useRef, useState, type PropsWithChildren, type ReactNode } from 'react'

const EXIT_DURATION_MS = 200

interface DetailDrawerProps extends PropsWithChildren {
  open: boolean
  title: string
  subtitle?: string
  loading?: boolean
  footer?: ReactNode
  onClose: () => void
}

interface DrawerSnapshot {
  title: string
  subtitle?: string
  loading: boolean
  footer?: ReactNode
  children: ReactNode
}

export function DetailDrawer({ open, title, subtitle, loading = false, footer, onClose, children }: DetailDrawerProps) {
  const [mounted, setMounted] = useState(open)
  const [exiting, setExiting] = useState(false)

  // 关闭时先播完退场动画再卸载；期间继续渲染关闭前的内容，
  // 否则父组件清空 selectedItem 后，面板会一边滑出一边变成空壳。
  const snapshotRef = useRef<DrawerSnapshot>({ title, subtitle, loading, footer, children })
  if (open) {
    snapshotRef.current = { title, subtitle, loading, footer, children }
  }
  const snapshot = open ? { title, subtitle, loading, footer, children } : snapshotRef.current

  useEffect(() => {
    if (open) {
      setMounted(true)
      setExiting(false)
      return
    }
    if (!mounted) {
      return
    }
    setExiting(true)
    const timer = window.setTimeout(() => {
      setMounted(false)
      setExiting(false)
    }, EXIT_DURATION_MS)
    return () => window.clearTimeout(timer)
  }, [open, mounted])

  useEffect(() => {
    if (!open) {
      return
    }
    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        onClose()
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, onClose])

  if (!mounted) {
    return null
  }

  return (
    <div
      className={`fixed inset-0 z-50 bg-slate-900/50 transition-opacity duration-200 supports-[backdrop-filter]:backdrop-blur-[2px] ${
        exiting ? 'pointer-events-none opacity-0' : 'animate-overlay-in'
      }`}
    >
      <div className="absolute inset-y-0 right-0 flex w-full justify-end">
        <button type="button" aria-label="关闭详情抽屉" className="h-full flex-1 cursor-default" onClick={onClose} />
        <section
          role="dialog"
          aria-modal="true"
          className={`drawer-shell relative h-full w-full max-w-2xl overflow-y-auto border-l border-white/70 bg-white/96 p-5 shadow-2xl shadow-slate-900/20 backdrop-blur sm:p-6 md:p-7 ${
            exiting ? 'translate-x-full transition-transform duration-200 ease-out' : 'animate-drawer-in'
          }`}
        >
          <div className="drawer-header sticky top-0 z-10 -mx-5 -mt-5 border-b border-slate-200/80 bg-white/92 px-5 py-4 backdrop-blur sm:-mx-6 sm:-mt-6 sm:px-6 md:-mx-7 md:-mt-7 md:px-7 md:py-5">
            <div className="flex items-start justify-between gap-4">
              <div>
                <h2 className="text-xl font-semibold text-slate-900">{snapshot.title}</h2>
                {snapshot.subtitle ? <p className="mt-1 text-sm text-slate-500">{snapshot.subtitle}</p> : null}
              </div>
              <button
                type="button"
                onClick={onClose}
                className="drawer-close rounded-full border border-slate-200 px-3 py-1 text-sm text-slate-500 transition hover:bg-slate-50"
              >
                关闭
              </button>
            </div>
          </div>

          <div className="drawer-body mt-6">
            {snapshot.loading ? (
              <div className="rounded-2xl border border-slate-200 bg-slate-50 px-4 py-8 text-center text-sm text-slate-500">
                正在加载内容...
              </div>
            ) : (
              snapshot.children
            )}
          </div>

          {snapshot.footer ? (
            <div className="drawer-footer sticky bottom-0 mt-6 -mx-5 border-t border-slate-200/80 bg-white/94 px-5 py-4 backdrop-blur sm:-mx-6 sm:px-6 md:-mx-7 md:px-7">
              {snapshot.footer}
            </div>
          ) : null}
        </section>
      </div>
    </div>
  )
}
