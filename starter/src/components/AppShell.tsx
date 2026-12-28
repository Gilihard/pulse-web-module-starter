import { useState, type ComponentType } from 'react'
import { NavLink, Outlet, useLocation } from 'react-router-dom'
import { ClipboardList, FileText, Layers, PanelLeft, Settings } from '@/components/icons'
import { useMe } from '@/lib/api'
import { initials } from '@/lib/format'
import { cn } from '@/lib/utils'

const TITLES: Record<string, { title: string; subtitle?: string }> = {
  '/prod': { title: 'Производство', subtitle: 'Заказы и этапы работ' },
}

interface NavItemProps {
  to?: string
  label: string
  icon: ComponentType<{ size?: number; className?: string }>
  collapsed: boolean
  soon?: boolean
}

function NavItem({ to, label, icon: Icon, collapsed, soon }: NavItemProps) {
  if (soon || !to) {
    return (
      <div
        title={collapsed ? `${label} (скоро)` : 'Скоро'}
        className={cn(
          'flex items-center gap-2.5 rounded-lg px-2 py-1 text-[13px] font-medium text-slate-500',
          collapsed && 'justify-center',
        )}
      >
        <Icon className="h-[18px] w-[18px] shrink-0" />
        {!collapsed && (
          <>
            <span>{label}</span>
            <span className="ml-auto rounded bg-white/10 px-1.5 py-px text-[9px] font-medium leading-none text-slate-400">скоро</span>
          </>
        )}
      </div>
    )
  }
  return (
    <NavLink
      to={to}
      title={collapsed ? label : undefined}
      className={({ isActive }) =>
        cn(
          'flex items-center gap-2.5 rounded-lg px-2 py-1 text-[13px] font-medium transition-colors',
          collapsed && 'justify-center',
          isActive ? 'bg-brand-600 text-white shadow-sm' : 'text-slate-200 hover:bg-white/5 hover:text-white',
        )
      }
    >
      <Icon className="h-[18px] w-[18px] shrink-0" />
      {!collapsed && <span>{label}</span>}
    </NavLink>
  )
}

export function AppShell() {
  const [collapsed, setCollapsed] = useState(false)
  const { pathname } = useLocation()
  const me = useMe()

  const base = '/' + (pathname.split('/')[1] ?? '')
  const meta = TITLES[pathname] ?? TITLES[base] ?? { title: 'Производство' }
  const name = me.data?.name ?? '…'

  return (
    <div className="flex h-screen overflow-hidden">
      <aside
        className={cn(
          'relative z-20 flex h-full flex-col bg-slate-900 transition-[width] duration-200 ease-in-out',
          collapsed ? 'w-[72px]' : 'w-56',
        )}
      >
        <div className="flex h-[45px] items-center gap-2.5 border-b border-white/5 px-4">
          {!collapsed && (
            <div className="whitespace-nowrap text-[13px] font-semibold leading-tight text-white">
              Информационный портал ИЦ
            </div>
          )}
        </div>

        <nav className="flex-1 overflow-y-auto px-2.5 py-2">
          {!collapsed && (
            <div className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-slate-500">
              Производство
            </div>
          )}
          <div className="space-y-0.5">
            <NavItem to="/prod" label="Заказы" icon={ClipboardList} collapsed={collapsed} />
            <NavItem label="Участки" icon={Layers} collapsed={collapsed} soon />
            <NavItem label="Отчёты" icon={FileText} collapsed={collapsed} soon />
          </div>
        </nav>

        <div className="border-t border-white/5 p-2">
          <div className={cn('flex items-center gap-2.5 rounded-lg px-2 py-1.5', collapsed && 'justify-center')}>
            <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/10 text-[11px] font-semibold text-white">
              {initials(name === '…' ? '' : name)}
            </div>
            {!collapsed && (
              <div className="min-w-0">
                <div className="truncate text-[12.5px] font-semibold text-white">{name}</div>
                <div className="truncate text-[10.5px] text-slate-400">{me.data?.role ?? me.data?.department ?? ''}</div>
              </div>
            )}
          </div>
          <NavItem label="Настройки" icon={Settings} collapsed={collapsed} soon />
        </div>
      </aside>

      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-10 grid h-[45px] grid-cols-[minmax(0,1fr)_auto] items-center gap-3 bg-gradient-to-r from-brand-700 via-brand-600 to-brand-600 px-5 text-white shadow-md shadow-brand-900/10">
          <div className="relative z-10 flex min-w-0 items-center gap-3 overflow-hidden">
            <button
              type="button"
              onClick={() => setCollapsed((v) => !v)}
              title="Свернуть/развернуть панель"
              className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg text-white/80 transition-colors hover:bg-white/15 hover:text-white"
            >
              <PanelLeft size={18} />
            </button>
            <h1 className="shrink-0 whitespace-nowrap text-[15px] font-semibold leading-tight">{meta.title}</h1>
            {meta.subtitle && (
              <p title={meta.subtitle} className="min-w-0 flex-1 truncate text-xs text-white/70">
                {meta.subtitle}
              </p>
            )}
          </div>

          <div className="flex items-center gap-2.5">
            <div className="hidden text-right sm:block">
              <div className="text-[13px] font-semibold leading-tight">{name}</div>
              <div className="text-[11px] leading-tight text-white/70">{me.data?.department ?? ''}</div>
            </div>
            <div className="flex h-8 w-8 items-center justify-center rounded-full bg-white/15 text-[12px] font-semibold">
              {initials(name === '…' ? '' : name)}
            </div>
          </div>
        </header>

        <div className="flex min-h-0 flex-1">
          <main className="flex-1 overflow-y-auto">
            <Outlet />
          </main>
        </div>
      </div>
    </div>
  )
}
