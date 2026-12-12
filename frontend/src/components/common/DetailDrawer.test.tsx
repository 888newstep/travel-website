import { act, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { DetailDrawer } from './DetailDrawer'

afterEach(() => {
  vi.clearAllMocks()
})

describe('DetailDrawer', () => {
  it('关闭状态下不渲染任何内容', () => {
    render(
      <DetailDrawer open={false} title="景点详情" onClose={vi.fn()}>
        内容
      </DetailDrawer>,
    )
    expect(screen.queryByRole('dialog')).toBeNull()
  })

  it('按 Esc 触发关闭回调', () => {
    const onClose = vi.fn()
    render(
      <DetailDrawer open title="景点详情" onClose={onClose}>
        内容
      </DetailDrawer>,
    )
    fireEvent.keyDown(window, { key: 'Escape' })
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('关闭后保留原内容播放退场，动画结束后卸载', () => {
    vi.useFakeTimers()
    try {
      const { rerender } = render(
        <DetailDrawer open title="景点详情" onClose={vi.fn()}>
          原始内容
        </DetailDrawer>,
      )
      rerender(
        <DetailDrawer open={false} title="" onClose={vi.fn()}>
          已清空的内容
        </DetailDrawer>,
      )

      expect(screen.getByRole('dialog')).toBeTruthy()
      expect(screen.getByText('景点详情')).toBeTruthy()
      expect(screen.getByText('原始内容')).toBeTruthy()

      act(() => {
        vi.advanceTimersByTime(200)
      })
      expect(screen.queryByRole('dialog')).toBeNull()
    } finally {
      vi.useRealTimers()
    }
  })
})
