/** «29 декабря» — даты в портале пишутся словами, без года, если год текущий. */
export function formatDateRu(iso: string): string {
  const d = new Date(iso + 'T00:00:00')
  if (Number.isNaN(d.getTime())) return iso
  return new Intl.DateTimeFormat('ru-RU', { day: 'numeric', month: 'long' }).format(d)
}

export function initials(name: string): string {
  const parts = name.replace(/\./g, '').split(/\s+/).filter(Boolean)
  return (parts[0]?.[0] ?? '') + (parts[1]?.[0] ?? '')
}
