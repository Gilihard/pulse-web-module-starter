import { useMemo, useState } from 'react'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { Plus, Search, X } from '@/components/icons'
import { postApi, useProdOrders, type ProdGroup, type ProdOrder } from '@/lib/api'
import { formatDateRu } from '@/lib/format'
import { cn } from '@/lib/utils'

const STAGES = ['Подготовка', 'Изготовление', 'Контроль', 'Сдача'] as const

const STATUS_LABEL: Record<ProdOrder['status'], string> = {
  waiting: 'Ожидает',
  active: 'В работе',
  done: 'Готово',
}

function StatusChip({ order }: { order: ProdOrder }) {
  const cls = order.overdue
    ? 'bg-rose-50 text-rose-700'
    : order.status === 'done'
      ? 'bg-emerald-50 text-emerald-700'
      : order.status === 'active'
        ? 'bg-brand-50 text-brand-700'
        : 'bg-ink-100 text-ink-600'
  return (
    <span className={cn('inline-flex rounded-md px-2 py-0.5 text-[11px] font-semibold', cls)}>
      {order.overdue ? 'Просрочено' : STATUS_LABEL[order.status]}
    </span>
  )
}

function StageStepper({ stage, total }: { stage: number; total: number }) {
  return (
    <div className="flex items-center gap-2">
      <div className="flex w-[96px] gap-0.5">
        {Array.from({ length: total }, (_, i) => (
          <span
            key={i}
            className={cn(
              'h-1.5 flex-1 rounded-full',
              i < stage ? 'bg-brand-600' : i === stage ? 'bg-brand-400' : 'bg-ink-200',
            )}
          />
        ))}
      </div>
      <span className="whitespace-nowrap text-[11px] text-ink-500">
        {STAGES[stage] ?? ''} · {stage + 1} из {total}
      </span>
    </div>
  )
}

function Kpi({ label, value, tone }: { label: string; value: number; tone?: 'danger' | 'muted' }) {
  return (
    <div className="rounded-xl border border-ink-200/70 bg-white px-4 py-3 shadow-card">
      <div className="text-[11px] font-medium uppercase tracking-wide text-ink-400">{label}</div>
      <div
        className={cn(
          'mt-0.5 text-[22px] font-semibold leading-none',
          tone === 'danger' ? 'text-rose-600' : tone === 'muted' ? 'text-ink-500' : 'text-ink-900',
        )}
      >
        {value}
      </div>
    </div>
  )
}

function CreateModal({ sites, onClose }: { sites: ProdGroup[]; onClose: () => void }) {
  const qc = useQueryClient()
  const [product, setProduct] = useState('')
  const [groupId, setGroupId] = useState<number>(sites[0]?.id ?? 0)
  const [error, setError] = useState<string | null>(null)

  const create = useMutation({
    mutationFn: () => postApi<{ id: number; number: string }>('/prod/orders', { product, groupId }),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['prod', 'orders'] })
      onClose()
    },
    onError: (e: Error) => setError(e.message),
  })

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-ink-900/40 p-4"
      onMouseDown={(e) => {
        if (e.target === e.currentTarget) onClose()
      }}
    >
      <div role="dialog" aria-modal="true" className="w-full max-w-[440px] animate-fade-in overflow-hidden rounded-xl bg-white shadow-pop">
        <div className="flex items-center justify-between border-b border-ink-100 px-5 py-3">
          <h2 className="text-[15px] font-semibold">Новый заказ</h2>
          <button type="button" onClick={onClose} title="Закрыть" className="rounded-md p-1 text-ink-400 hover:bg-ink-100 hover:text-ink-700">
            <X size={16} />
          </button>
        </div>

        <div className="space-y-3 px-5 py-4">
          <label className="block">
            <span className="mb-1 block text-[12px] font-medium text-ink-600">Изделие</span>
            <input
              value={product}
              onChange={(e) => setProduct(e.target.value)}
              placeholder="Например: Обечайка №4"
              autoFocus
              className="w-full rounded-lg border border-ink-200 bg-white px-3 py-2 text-[13px] outline-none focus:border-brand-500 focus:ring-2 focus:ring-brand-100"
            />
          </label>
          <label className="block">
            <span className="mb-1 block text-[12px] font-medium text-ink-600">Участок</span>
            <select
              value={groupId}
              onChange={(e) => setGroupId(Number(e.target.value))}
              className="w-full rounded-lg border border-ink-200 bg-white px-3 py-2 text-[13px] outline-none focus:border-brand-500 focus:ring-2 focus:ring-brand-100"
            >
              {sites.map((g) => (
                <option key={g.id} value={g.id}>{g.name}</option>
              ))}
            </select>
          </label>
          {error && <div className="text-[12px] text-rose-600">{error}</div>}
        </div>

        <div className="flex justify-end gap-2 border-t border-ink-100 px-5 py-3">
          <button type="button" onClick={onClose} className="rounded-lg px-3 py-1.5 text-[13px] font-medium text-ink-600 hover:bg-ink-100">
            Отмена
          </button>
          <button
            type="button"
            disabled={create.isPending || !product.trim()}
            onClick={() => create.mutate()}
            className="rounded-lg bg-brand-600 px-3.5 py-1.5 text-[13px] font-medium text-white hover:bg-brand-700 disabled:opacity-50"
          >
            Создать
          </button>
        </div>
      </div>
    </div>
  )
}

export function Production() {
  const q = useProdOrders()
  const [search, setSearch] = useState('')
  const [stageFilter, setStageFilter] = useState<number | null>(null)
  const [createOpen, setCreateOpen] = useState(false)

  const orders = q.data?.orders ?? []
  const sites = (q.data?.groups ?? []).filter((g) => g.parentId !== null)

  const shown = useMemo(() => {
    const s = search.trim().toLowerCase()
    return orders.filter(
      (o) =>
        (!s || (o.number + ' ' + o.product).toLowerCase().includes(s)) &&
        (stageFilter === null || o.stage === stageFilter),
    )
  }, [orders, search, stageFilter])

  const stats = useMemo(
    () => ({
      active: orders.filter((o) => o.status === 'active' && !o.overdue).length,
      waiting: orders.filter((o) => o.status === 'waiting').length,
      overdue: orders.filter((o) => o.overdue).length,
      done: orders.filter((o) => o.status === 'done').length,
    }),
    [orders],
  )

  return (
    <div className="mx-auto max-w-[1400px] animate-fade-in space-y-4 p-5">
      <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        <Kpi label="В работе" value={stats.active} />
        <Kpi label="Ожидают" value={stats.waiting} tone="muted" />
        <Kpi label="Просрочено" value={stats.overdue} tone="danger" />
        <Kpi label="Завершено" value={stats.done} />
      </div>

      <div className="flex flex-wrap items-center gap-2 rounded-xl border border-ink-200/70 bg-white px-3 py-2.5 shadow-card">
        <div className="relative min-w-[220px] flex-1">
          <Search size={15} className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-ink-400" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Поиск по номеру или изделию"
            className="w-full rounded-lg border border-ink-200 bg-white py-1.5 pl-8 pr-3 text-[13px] outline-none focus:border-brand-500 focus:ring-2 focus:ring-brand-100"
          />
        </div>

        <select
          value={stageFilter === null ? '' : String(stageFilter)}
          onChange={(e) => setStageFilter(e.target.value === '' ? null : Number(e.target.value))}
          className="rounded-lg border border-ink-200 bg-white px-2.5 py-1.5 text-[13px] outline-none focus:border-brand-500"
        >
          <option value="">Все этапы</option>
          {STAGES.map((s, i) => (
            <option key={s} value={i}>{s}</option>
          ))}
        </select>

        <button
          type="button"
          disabled={!q.data}
          onClick={() => setCreateOpen(true)}
          className="inline-flex items-center gap-1.5 rounded-lg bg-brand-600 px-3 py-1.5 text-[13px] font-medium text-white hover:bg-brand-700 disabled:opacity-50"
        >
          <Plus size={15} />
          Новый заказ
        </button>
      </div>

      {q.isLoading && <div className="px-1 text-[13px] text-ink-500">Загрузка…</div>}
      {q.isError && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-[13px] text-rose-700">
          Не удалось загрузить заказы: {(q.error as Error).message}
        </div>
      )}

      {q.data && (
        <div className="overflow-hidden rounded-xl border border-ink-200/70 bg-white shadow-card">
          <table className="w-full border-collapse text-left">
            <thead>
              <tr className="border-b border-ink-100">
                {['Заказ', 'Этап', 'Участок', 'Ответственный', 'Срок', 'Состояние'].map((h) => (
                  <th key={h} className="px-3 py-2 text-[11px] font-semibold uppercase tracking-wide text-ink-400">{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {shown.map((o) => (
                <tr key={o.id} className="border-b border-ink-100 last:border-b-0 hover:bg-ink-50/60">
                  <td className="px-3 py-2.5">
                    <div className="text-[12px] font-semibold text-brand-700">{o.number}</div>
                    <div className="text-[13px] font-medium text-ink-900">{o.product}</div>
                  </td>
                  <td className="px-3 py-2.5">
                    <StageStepper stage={o.stage} total={o.stagesTotal} />
                  </td>
                  <td className="px-3 py-2.5 text-[12.5px] text-ink-700">{o.groupName}</td>
                  <td className="px-3 py-2.5 text-[12.5px] text-ink-700">{o.executor ?? '—'}</td>
                  <td className={cn('whitespace-nowrap px-3 py-2.5 text-[12.5px]', o.overdue ? 'font-semibold text-rose-600' : 'text-ink-600')}>
                    {formatDateRu(o.due)}
                  </td>
                  <td className="px-3 py-2.5"><StatusChip order={o} /></td>
                </tr>
              ))}
              {shown.length === 0 && (
                <tr>
                  <td colSpan={6} className="px-3 py-6 text-center text-[13px] text-ink-400">Ничего не найдено</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      )}

      {createOpen && <CreateModal sites={sites} onClose={() => setCreateOpen(false)} />}
    </div>
  )
}
