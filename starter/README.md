# starter — каркас модуля «Производство»

Минимальный рабочий проект в стеке портала (см. `../STACK.md`), написанный с нуля как
пример. Внешне повторяет портал: тёмный сайдбар, градиентная шапка `brand`, палитра `brand`/`ink`
из `tailwind.config.js`, шрифт Segoe UI.

## Что внутри

- `src/components/AppShell.tsx` — сайдбар (224 px / 72 px, сворачивается), шапка 45 px
  с заголовком раздела и пользователем, `<main>` со скроллом.
- `src/pages/Production.tsx` — образец экрана: 4 KPI, поиск, фильтр по этапу, таблица
  заказов с полосой этапов, форма «Новый заказ» (модальное окно).
- `server/index.ts` — Fastify 5: `/api/health`, `/api/me` (из `"Users"`), `/api/prod/orders`,
  `/api/prod/groups` (из `"WorkGroups"` + `"WorkGroupMembers"`), `POST /api/prod/orders`.
- `server/prodDemo.ts` — **демо-заказы в памяти** (этапы: Подготовка → Изготовление →
  Контроль → Сдача). В реальном модуле их заменяет своя таблица и миграция.
- `server/db.ts` — пул `pg`, читает `config.json`.
- `scripts/build-server.mjs` — esbuild в один `deploy/server.mjs` (как в портале).

Превью интерфейса — `preview.png`.

## Запуск

1. Загрузить справочники (см. `../README.md`): `createdb pulse_ref`, затем
   `psql -d pulse_ref -f ../pulse-reference.sql`.
2. Скопировать `config.example.json` → `config.json`, вписать пароль БД.
3. Установить зависимости: `npm install` (нужен интернет хотя бы один раз), затем
   `npm run server:dev` (API :4000) и `npm run dev` (фронт :5173), открыть
   http://localhost:5173/prod.
   Либо одной сборкой: `npm run bundle` → `node deploy/server.mjs` → http://127.0.0.1:4000/prod.

## Куда добавлять своё

- Маршруты: `server/routes/<модуль>.ts`, регистрировать в `server/index.ts`.
- Таблицы: `migrations/NNN_<имя>.sql` (`CREATE TABLE public."ProdOrders"`, PK `id_...`),
  применять `psql -d pulse_ref -f migrations/NNN_*.sql`.
- Экраны: `src/pages/<Имя>.tsx`, маршрут в `src/App.tsx`, пункт в меню `AppShell.tsx`.
- Запросы с фронта: `src/lib/api.ts` (хуки react-query).

## Правила (коротко)

- Новые npm-зависимости не добавлять; без внешних CDN.
- Справочники (`"Users"`, `"Departments"`, `"WorkGroups"`, ...) — только чтение.
- При переносе в портал: значки меняются на `@/components/icons`, каркас —
  на существующий Layout портала; страница и API-хуки переносятся как есть.
