# Стек и правила (pulse web)

Стек портала, на котором делается модуль. Версии — как в `package.json` портала.

## Что используется

| Слой | Технологии |
|---|---|
| Бэкенд | **Fastify 5** (`^5.2.0`) + TypeScript ESM, `tsx` для dev, сборка `esbuild` → один `server.mjs` |
| БД | **PostgreSQL**, драйвер `pg` (`^8.13.1`), **сырой SQL**, без ORM. Миграции — `migrations/NNN_имя.sql` (чистый SQL) |
| Фронт | **React 18** (`^18.3.1`), **Vite 5** (`^5.4.11`), **TypeScript 5.6**, **Tailwind CSS 3** (`^3.4.15`) + `@tailwindcss/container-queries` |
| Роутинг/данные | `react-router-dom` `^6.28.0`, `@tanstack/react-query` `^5.62.0` |
| Графики | `echarts` `^6.1.0` + `echarts-for-react` `^3.0.6` (если нужны диаграммы) |
| Файлы/документы | `@fastify/multipart` (загрузки), `@fastify/static` (раздача `dist`), `docxtemplater` + `pizzip` (Word-шаблоны), `pdfjs-dist`, `mammoth` |
| Сборка | `npm run build` → `dist/` (Vite), `npm run bundle` → `deploy/server.mjs` (esbuild, `target: node20`, `external: ['pg-native']`, баннер с `createRequire`) |

## Команды

```bash
npm ci                 # на Windows: npm.cmd ci (npm.ps1 режется политикой)
npm run typecheck      # tsc для фронта и сервера
npm run server:dev     # API :4000 (tsx watch)
npm run dev            # фронт :5173, /api проксируется на :4000
npm run build          # фронт → dist/
npm run bundle         # dist/ + deploy/server.mjs (один файл)
```

## Правила проекта (важные при переносе модуля в портал)

- **Никаких новых npm-зависимостей.** Сборка на сервере offline, всё нужное должно
  инлайниться в `server.mjs`. Новый пакет — только через согласование.
  XLSX-библиотеки в стеке нет (файл `.xlsx` при нужде собирается на `pizzip`).
- **Никаких внешних ссылок/CDN** в интерфейсе: на сервере и АРМ нет интернета;
  картинки только файлами сборки (`public/`, `src/**/assets/`).
- **Значки** — не `lucide-react` (он убран из зависимостей). В портале свой набор:
  `import { Trash2, ChevronDown } from '@/components/icons'`, имена lucide-совместимые.
  В каркасе — упрощённый `src/components/icons.tsx` с тем же принципом.
- **Авторизация:** вход через Windows Auth; прокси ставит заголовок `x-pulse-user`
  (логин вида `2837_petrov`), бэкенд читает его. В dev — `x-pulse-dev-login` / `config.devUser`.
  JWT и сессий нет.
- **Права:** по флагам `"Users"` (`is_director`, `is_head`, `is_first_head`, `is_cat`)
  и `id_department`, а не по таблицам ролей (RBAC в портале — пустая заготовка).
- **БД:** таблицы портала-справочника только читаем; свои таблицы — со своим префиксом
  (например `Prod*`), имена PascalCase **в двойных кавычках**, PK `id_<сущность>`,
  миграция `NNN_<имя>.sql`. `bigint` через `pg` приходит строкой — `Number(...)`.
  Даты в выборках — через `to_char(...)`.
- **Файлы модуля** держать компактно, чтобы переносились папками:
  `server/routes/<модуль>*.ts`, `migrations/NNN_*.sql`, `src/pages/<модуль>/`,
  `src/lib/api/<модуль>.ts`, описание `docs/agents/<модуль>.md`.
- **Цвета и шрифт:** `tailwind.config.js` (brand/ink, Segoe UI, тени `card`/`pop`)
  уже совпадают с порталом — новый экран будет выглядеть родным.
- **Каркас приложения:** тёмный сайдбар `slate-900` (224 px, свёрнутый 72 px),
  шапка 45 px градиент `brand-700 → brand-600`, контент на `#f6f7f9`.

## Данные

Схема и данные справочников (сотрудники, отделы, группы, должности) — в `pulse-reference.sql`
и `schema.html` (см. `README.md`). Справочники читаются, не меняются.
