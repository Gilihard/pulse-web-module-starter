// Мини-набор значков каркаса (stroke-контуры). В портале значки свои — при переносе
// модуля импорт меняется на '@/components/icons' с теми же именами.
import type { ReactNode } from 'react'

export interface IconProps {
  size?: number
  className?: string
}

function svg(path: ReactNode) {
  return function Icon({ size = 24, className }: IconProps) {
    return (
      <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor"
        strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" className={className} aria-hidden="true">
        {path}
      </svg>
    )
  }
}

export const PanelLeft = svg(<><rect x="3" y="3" width="18" height="18" rx="2" /><path d="M9 3v18" /></>)
export const ClipboardList = svg(<><rect x="8" y="2" width="8" height="4" rx="1" /><path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2" /><path d="M9 12h6" /><path d="M9 16h6" /></>)
export const Layers = svg(<><path d="m12 2 9 5-9 5-9-5 9-5Z" /><path d="m3 12 9 5 9-5" /><path d="m3 17 9 5 9-5" /></>)
export const FileText = svg(<><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z" /><path d="M14 2v6h6" /><path d="M9 13h6" /><path d="M9 17h6" /></>)
export const Settings = svg(<><circle cx="12" cy="12" r="3" /><path d="M12 2v3M12 19v3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M2 12h3M19 12h3M4.9 19.1 7 17M17 7l2.1-2.1" /></>)
export const Search = svg(<><circle cx="11" cy="11" r="7" /><path d="m21 21-4.3-4.3" /></>)
export const Plus = svg(<><path d="M12 5v14M5 12h14" /></>)
export const X = svg(<><path d="M18 6 6 18M6 6l12 12" /></>)
