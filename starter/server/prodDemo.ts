// Демо-заказы для примера экрана. В реальном модуле их заменяет своя таблица
// (миграция с префиксом, напр. "ProdOrders") и SQL в маршруте.

export const STAGE_LABELS = ['Подготовка', 'Изготовление', 'Контроль', 'Сдача'] as const

export type DemoStatus = 'waiting' | 'active' | 'done'

export interface DemoOrder {
  id: number
  number: string
  product: string
  groupId: number
  stage: number
  status: DemoStatus
  /** срок: сдвиг в днях от сегодня (отрицательный = уже прошёл) */
  dueOffsetDays: number
}

const orders: DemoOrder[] = [
  { id: 1, number: 'ПР-001', product: 'Обечайка №3, партия 12', groupId: 18, stage: 2, status: 'active', dueOffsetDays: 1 },
  { id: 2, number: 'ПР-002', product: 'Кронштейн К-14', groupId: 16, stage: 0, status: 'waiting', dueOffsetDays: 5 },
  { id: 3, number: 'ПР-003', product: 'Оснастка для склейки', groupId: 19, stage: 3, status: 'done', dueOffsetDays: -2 },
  { id: 4, number: 'ПР-004', product: 'Корпус датчика Д-7', groupId: 17, stage: 1, status: 'active', dueOffsetDays: -1 },
  { id: 5, number: 'ПР-005', product: 'Плита крепёжная', groupId: 18, stage: 2, status: 'active', dueOffsetDays: 7 },
]

let nextId = orders.length + 1

export function listDemoOrders(): DemoOrder[] {
  return orders
}

export function addDemoOrder(product: string, groupId: number): DemoOrder {
  const n = orders.length + 1
  const order: DemoOrder = {
    id: nextId++,
    number: `ПР-${String(n).padStart(3, '0')}`,
    product,
    groupId,
    stage: 0,
    status: 'waiting',
    dueOffsetDays: 3,
  }
  orders.push(order)
  return order
}
