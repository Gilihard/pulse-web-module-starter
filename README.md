# pulse web — справочники оргструктуры

Пакет для стыковки нового модуля: схема и данные общих таблиц (сотрудники, отделы, группы, должности),
срез с dev-базы на 28.12.2026.

## Что внутри

| Файл | Что это |
|---|---|
| `pulse-reference.sql` | PostgreSQL: `CREATE TABLE` + данные + ключи + `setval`, один файл |
| `schema.html` | схема связей и ключевые поля, открывается в браузере |
| `schema.png` | тот же лист картинкой |
| `STACK.md` | стек портала с версиями, команды и правила (без новых зависимостей, офлайн и т.п.) |
| `starter/` | рабочий каркас модуля в том же стеке и с тем же видом (сайдбар, шапка, экран «Производство»); запуск — `starter/README.md` |

## Загрузка

```bash
createdb pulse_ref
psql -d pulse_ref -f pulse-reference.sql
```

pgAdmin: создать базу → Query Tool → открыть `pulse-reference.sql` → выполнить целиком.
Совместимо с PostgreSQL 12+.

Проверка: `"Users"` = 288, `"Departments"` = 7, `"WorkGroups"` = 18,
`"WorkGroupMembers"` = 101, `"WorkGroupSubstitutes"` = 12, `"WorkGroupEditors"` = 1,
`vacation_jobtitles` = 76.

## Таблицы

| Таблица | Строк | Содержимое |
|---|---|---|
| `"Departments"` | 7 | подразделения: `id_department` PK, `code` (0608, 2831, 2832, 2833, 2834, 2837, ЦАТ), `department_name`, `is_active`, `dept_color`, `sort_order`, `duty_strict` |
| `"Users"` | 288 | сотрудники: `id_employee` PK, `user_name` (логин `2837_petrov`), `fam_io` («Фамилия И.О.»), `fio_full`, `id_department`, `job_title`, `is_active` (1 неактивный), `is_head`, `is_first_head`, `is_director`, `is_cat`, `work_phone` (мобильный), `phone1` (внутренний), `email`, `foto_path`, `tabel_number` и анкетные поля |
| `"WorkGroups"` | 18 | дерево групп отдела: `id_group` PK, `id_department`, `parent_group_id` (NULL = корневая «Управление»), `group_name`, `sort_order`, `is_active` |
| `"WorkGroupMembers"` | 101 | состав групп: `id_member` PK, `id_group`, `id_employee`, `role` (`head` / `deputy` / `member`, head один на группу), `sort_order`, `leader_sort` |
| `"WorkGroupSubstitutes"` | 12 | замещения внутри группы: `substitutes_for_member_id` → `"WorkGroupMembers".id_member` (кого замещают), `id_employee` → кто замещает, `id_group` |
| `"WorkGroupEditors"` | 1 | кто может править состав групп отдела: PK (`id_department`, `id_employee`), `granted_by`, `granted_at` |
| `vacation_jobtitles` | 76 | должности: `id_jobtitle` PK, `title_name`, `vacation_days` |

## Связи

- `"Users".id_department` → `"Departments".id_department`
- `"Users".job_title` → `vacation_jobtitles.id_jobtitle` (логическая, FK в БД нет)
- `"WorkGroups".id_department` → `"Departments".id_department`
- `"WorkGroups".parent_group_id` → `"WorkGroups".id_group` (дерево)
- `"WorkGroupMembers".id_group` → `"WorkGroups".id_group`, `.id_employee` → `"Users".id_employee`
- `"WorkGroupSubstitutes".substitutes_for_member_id` → `"WorkGroupMembers".id_member`, `.id_employee` → `"Users".id_employee`
- `"WorkGroupEditors"` → `"Departments"` и `"Users"`

## Правила

- Таблицы общие: портал и Access в них пишут, модуль их только читает.
- Имена с заглавной буквы — в двойных кавычках (`"Users"`).
- Свои таблицы — со своим префиксом, ссылки на справочники — по `id_*`.
- `bigint` драйвер `pg` отдаёт строкой: `Number(id)`.
- «Свой отдел» сотрудника — `id_department` из `"Users"`; руководители — по флагам
  (`is_director`, `is_first_head`, `is_head`), а не по таблицам ролей портала.
- В пакете есть анкетные поля (`birth_date`, `home_phone`, `pass_num`) — по согласованию, как в рабочей базе.

## Примеры запросов

```sql
-- сотрудники отдела
select id_employee, user_name, fam_io, job_title, is_head, is_first_head
from "Users"
where id_department = 5 and is_active
order by fam_io;

-- состав группы с ролями и должностями
select wgm.role, u.fam_io, jt.title_name
from "WorkGroupMembers" wgm
join "Users" u on u.id_employee = wgm.id_employee
left join vacation_jobtitles jt on jt.id_jobtitle = u.job_title
where wgm.id_group = 15
order by wgm.sort_order, u.fam_io;

-- корневая группа отдела
select id_group, group_name from "WorkGroups"
where id_department = 5 and parent_group_id is null;

-- заместители в группе
select m.fam_io as "замещает", s.fam_io as "замещает кто"
from "WorkGroupSubstitutes" sub
join "WorkGroupMembers" wgm on wgm.id_member = sub.substitutes_for_member_id
join "Users" m on m.id_employee = wgm.id_employee
join "Users" s on s.id_employee = sub.id_employee;
```
