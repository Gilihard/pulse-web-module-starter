import Fastify, { type FastifyRequest } from 'fastify'
import fastifyStatic from '@fastify/static'
import { existsSync } from 'node:fs'
import { resolve } from 'node:path'
import { config, pool, ROOT } from './db'
import { STAGE_LABELS, addDemoOrder, listDemoOrders } from './prodDemo'

declare const __BUILD_ID__: string

const app = Fastify({
  logger: {
    level: 'info',
    transport: undefined,
  },
})

const BUILD = typeof __BUILD_ID__ === 'string' ? __BUILD_ID__ : 'dev'

/** Логин сотрудника: в портале его кладёт прокси в x-pulse-user, в dev — config.devUser. */
function resolveLogin(req: FastifyRequest): string {
  const h = req.headers as Record<string, string | string[] | undefined>
  const raw = String(h['x-pulse-user'] ?? h['x-pulse-dev-login'] ?? config.devUser ?? '')
  return raw.replace(/^[^\\]+\\/, '').replace(/@.+$/, '').trim()
}

app.get('/api/health', async () => ({ ok: true, build: BUILD }))

app.get('/api/me', async (req, reply) => {
  const login = resolveLogin(req)
  if (!login) return reply.code(401).send({ error: 'логин не определён: укажите devUser в config.json' })

  const { rows } = await pool.query(
    `select u.id_employee, u.user_name, u.fam_io, u.is_head, u.is_first_head, u.is_director,
            d.department_name, jt.title_name
       from "Users" u
       left join "Departments" d on d.id_department = u.id_department
       left join vacation_jobtitles jt on jt.id_jobtitle = u.job_title
      where lower(u.user_name) = lower($1)
      limit 1`,
    [login],
  )
  if (!rows.length) return reply.code(404).send({ error: `сотрудник ${login} не найден в "Users"` })
  const r = rows[0]
  return {
    id: Number(r.id_employee),
    login: r.user_name,
    name: r.fam_io,
    role: r.title_name ?? null,
    department: r.department_name ?? null,
    isHead: Boolean(r.is_head || r.is_first_head),
    isDirector: Boolean(r.is_director),
  }
})

/** Участки отдела: группы из "WorkGroups" с руководителем из "WorkGroupMembers". */
async function loadGroups(deptId: number) {
  const { rows } = await pool.query(
    `select g.id_group, g.group_name, g.parent_group_id,
            (select u.fam_io
               from "WorkGroupMembers" m
               join "Users" u on u.id_employee = m.id_employee
              where m.id_group = g.id_group and m.role = 'head'
              limit 1) as head,
            (select count(*)::int from "WorkGroupMembers" m where m.id_group = g.id_group) as members
       from "WorkGroups" g
      where g.id_department = $1 and g.is_active
      order by g.parent_group_id nulls first, g.sort_order, g.group_name`,
    [deptId],
  )
  return rows.map((r) => ({
    id: Number(r.id_group),
    name: r.group_name as string,
    parentId: r.parent_group_id === null ? null : Number(r.parent_group_id),
    head: (r.head as string | null) ?? null,
    members: r.members as number,
  }))
}

app.get<{ Querystring: { dept?: string } }>('/api/prod/groups', async (req) => {
  const deptId = Number(req.query.dept ?? 5) // 5 = Отдел специальных испытаний (в данных составы групп заполнены)
  return loadGroups(deptId)
})

app.get('/api/prod/orders', async () => {
  const groups = await loadGroups(5)
  const byId = new Map(groups.map((g) => [g.id, g]))
  const now = Date.now()
  const orders = listDemoOrders().map((o) => {
    const g = byId.get(o.groupId)
    const due = new Date(now + o.dueOffsetDays * 86_400_000).toISOString().slice(0, 10)
    return {
      id: o.id,
      number: o.number,
      product: o.product,
      groupId: o.groupId,
      groupName: g?.name ?? '—',
      executor: g?.head ?? null,
      stage: o.stage,
      stageLabel: STAGE_LABELS[o.stage] ?? '',
      stagesTotal: STAGE_LABELS.length,
      status: o.status,
      overdue: o.status !== 'done' && o.dueOffsetDays < 0,
      due,
    }
  })
  return { orders, groups }
})

app.post<{ Body: { product?: string; groupId?: number } }>('/api/prod/orders', async (req, reply) => {
  const product = (req.body?.product ?? '').trim()
  const groupId = Number(req.body?.groupId)
  if (!product) return reply.code(400).send({ error: 'Не указано изделие' })
  if (!groupId) return reply.code(400).send({ error: 'Не выбран участок' })

  const order = addDemoOrder(product, groupId)
  return reply.code(201).send({ id: order.id, number: order.number })
})

// Раздача собранного фронта (dist) и SPA-fallback. В dev фронт живёт на vite :5173 с прокси на /api.
const distDir = resolve(ROOT, 'dist')
if (existsSync(distDir)) {
  await app.register(fastifyStatic, { root: distDir })
  app.setNotFoundHandler((req, reply) => {
    if ((req.raw.url ?? '').startsWith('/api')) return reply.code(404).send({ error: 'not found' })
    return reply.sendFile('index.html')
  })
}

await app.listen({ port: Number(process.env.PORT ?? config.port ?? 4000), host: '127.0.0.1' })
app.log.info(`pulse-module-starter: http://127.0.0.1:${Number(process.env.PORT ?? config.port ?? 4000)} (сборка ${BUILD})`)
