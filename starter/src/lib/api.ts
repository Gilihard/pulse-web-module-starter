import { useQuery } from '@tanstack/react-query'

export async function api<T>(path: string): Promise<T> {
  const res = await fetch('/api' + path)
  if (!res.ok) throw new Error(`${res.status}: ${await res.text()}`)
  return res.json() as Promise<T>
}

export async function postApi<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch('/api' + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  if (!res.ok) throw new Error(`${res.status}: ${await res.text()}`)
  return res.json() as Promise<T>
}

export interface Me {
  id: number
  login: string
  name: string
  role: string | null
  department: string | null
  isHead: boolean
  isDirector: boolean
}

export function useMe() {
  return useQuery({ queryKey: ['me'], queryFn: () => api<Me>('/me') })
}

export interface ProdGroup {
  id: number
  name: string
  parentId: number | null
  head: string | null
  members: number
}

export interface ProdOrder {
  id: number
  number: string
  product: string
  groupId: number
  groupName: string
  executor: string | null
  stage: number
  stageLabel: string
  stagesTotal: number
  status: 'waiting' | 'active' | 'done'
  overdue: boolean
  due: string
}

export interface OrdersResponse {
  orders: ProdOrder[]
  groups: ProdGroup[]
}

export function useProdOrders() {
  return useQuery({ queryKey: ['prod', 'orders'], queryFn: () => api<OrdersResponse>('/prod/orders') })
}
