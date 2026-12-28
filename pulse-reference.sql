-- =====================================================================
-- pulse web: справочники оргструктуры (сотрудники, отделы, группы)
-- PostgreSQL. Схема + данные, срез на 28.12.2026 (pulse_dev).
--
-- Таблицы: "Departments" (7), "Users" (288), "WorkGroups" (18),
--          "WorkGroupMembers" (101), "WorkGroupSubstitutes" (12),
--          "WorkGroupEditors" (1), vacation_jobtitles (76)
--
-- Загрузка в пустую базу:
--   createdb pulse_ref
--   psql -d pulse_ref -f pulse-reference.sql
-- Таблицы общие, только на чтение (модуль их не меняет).
-- Все имена с заглавной буквы - в двойных кавычках ("Users").
-- =====================================================================

--
-- PostgreSQL database dump
--


-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Departments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Departments" (
    id_department integer NOT NULL,
    code character varying(15),
    department_name character varying(60),
    is_active boolean DEFAULT true,
    dept_color integer,
    sort_order integer,
    duty_strict boolean DEFAULT false NOT NULL
);


--
-- Name: COLUMN "Departments".duty_strict; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Departments".duty_strict IS 'true — отсутствия отмечает только ответственный по теме (и руководство)';


--
-- Name: Departments_id_department_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Departments_id_department_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Departments_id_department_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Departments_id_department_seq" OWNED BY public."Departments".id_department;


--
-- Name: Users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Users" (
    fio_full character varying(50),
    fam_io character varying(30),
    fam character varying(20),
    name character varying(20),
    patronim character varying(20),
    tabel_number integer,
    subdiv1 integer,
    pass_num integer,
    birth_date date,
    phone1 character varying(255),
    job_title integer,
    home_phone double precision,
    empl_date date,
    work_phone character varying(255),
    foto_path character varying(255),
    user_name character varying(20),
    sex integer,
    id_department integer,
    is_active boolean,
    id_employee bigint NOT NULL,
    is_director boolean,
    subdiv2 integer,
    is_head boolean,
    is_first_head boolean DEFAULT false,
    is_cat boolean DEFAULT false NOT NULL,
    email character varying(255),
    CONSTRAINT ck_users_first_head_has_dept CHECK (((NOT COALESCE(is_first_head, false)) OR (id_department IS NOT NULL)))
);


--
-- Name: Users_id_employee_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Users_id_employee_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Users_id_employee_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Users_id_employee_seq" OWNED BY public."Users".id_employee;


--
-- Name: WorkGroupEditors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."WorkGroupEditors" (
    id_department integer NOT NULL,
    id_employee integer NOT NULL,
    granted_by integer,
    granted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: WorkGroupMembers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."WorkGroupMembers" (
    id_member bigint NOT NULL,
    id_group bigint NOT NULL,
    id_employee bigint NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    role character varying(20) DEFAULT 'member'::character varying NOT NULL,
    leader_sort integer DEFAULT 0 NOT NULL,
    CONSTRAINT ck_wgm_role CHECK (((role)::text = ANY ((ARRAY['head'::character varying, 'deputy'::character varying, 'member'::character varying])::text[])))
);


--
-- Name: COLUMN "WorkGroupMembers".role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."WorkGroupMembers".role IS 'head | deputy | substitute | member';


--
-- Name: COLUMN "WorkGroupMembers".leader_sort; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."WorkGroupMembers".leader_sort IS 'Порядок среди руководства внутри группы (0=head, далее замы/замещающие)';


--
-- Name: WorkGroupMembers_id_member_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."WorkGroupMembers_id_member_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: WorkGroupMembers_id_member_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."WorkGroupMembers_id_member_seq" OWNED BY public."WorkGroupMembers".id_member;


--
-- Name: WorkGroupSubstitutes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."WorkGroupSubstitutes" (
    id_pair bigint NOT NULL,
    substitutes_for_member_id bigint NOT NULL,
    id_group bigint NOT NULL,
    id_employee bigint NOT NULL,
    sort_order smallint DEFAULT 0 NOT NULL
);


--
-- Name: TABLE "WorkGroupSubstitutes"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."WorkGroupSubstitutes" IS 'Замещение (многие-ко-многим): id_member замещает substitutes_for_member_id (head/deputy) внутри группы';


--
-- Name: COLUMN "WorkGroupSubstitutes".substitutes_for_member_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."WorkGroupSubstitutes".substitutes_for_member_id IS 'Запаменаемая запись руководителя (head/deputy)';


--
-- Name: WorkGroupSubstitutes_id_pair_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."WorkGroupSubstitutes_id_pair_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: WorkGroupSubstitutes_id_pair_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."WorkGroupSubstitutes_id_pair_seq" OWNED BY public."WorkGroupSubstitutes".id_pair;


--
-- Name: WorkGroups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."WorkGroups" (
    id_group bigint NOT NULL,
    id_department integer NOT NULL,
    parent_group_id bigint,
    group_name character varying(150) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    created_by bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: WorkGroups_id_group_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."WorkGroups_id_group_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: WorkGroups_id_group_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."WorkGroups_id_group_seq" OWNED BY public."WorkGroups".id_group;


--
-- Name: vacation_jobtitles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vacation_jobtitles (
    id_jobtitle integer NOT NULL,
    title_name character varying(255),
    vacation_days integer DEFAULT 33
);


--
-- Name: vacation_jobtitles_id_jobtitle_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.vacation_jobtitles_id_jobtitle_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: vacation_jobtitles_id_jobtitle_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.vacation_jobtitles_id_jobtitle_seq OWNED BY public.vacation_jobtitles.id_jobtitle;


--
-- Name: Departments id_department; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Departments" ALTER COLUMN id_department SET DEFAULT nextval('public."Departments_id_department_seq"'::regclass);


--
-- Name: Users id_employee; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Users" ALTER COLUMN id_employee SET DEFAULT nextval('public."Users_id_employee_seq"'::regclass);


--
-- Name: WorkGroupMembers id_member; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers" ALTER COLUMN id_member SET DEFAULT nextval('public."WorkGroupMembers_id_member_seq"'::regclass);


--
-- Name: WorkGroupSubstitutes id_pair; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupSubstitutes" ALTER COLUMN id_pair SET DEFAULT nextval('public."WorkGroupSubstitutes_id_pair_seq"'::regclass);


--
-- Name: WorkGroups id_group; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroups" ALTER COLUMN id_group SET DEFAULT nextval('public."WorkGroups_id_group_seq"'::regclass);


--
-- Name: vacation_jobtitles id_jobtitle; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vacation_jobtitles ALTER COLUMN id_jobtitle SET DEFAULT nextval('public.vacation_jobtitles_id_jobtitle_seq'::regclass);


--
-- Data for Name: Departments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Departments" (id_department, code, department_name, is_active, dept_color, sort_order, duty_strict) FROM stdin;
7	0608	Руководство ИЦ	t	2468089	1	f
1	2831	Отдел научно-исследовательских испытаний	t	12608789	2	f
2	2832	Экспериментальное производство	t	3308846	3	f
3	2833	Отдел термовакуумных испытаний	t	20966	4	f
4	2834	Отдел прочностных испытаний	t	10624891	5	f
6	ЦАТ	Центр аддитивных технологий	t	9405184	7	f
5	2837	Отдел специальных испытаний	t	2631878	6	f
\.


--
-- Data for Name: Users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Users" (fio_full, fam_io, fam, name, patronim, tabel_number, subdiv1, pass_num, birth_date, phone1, job_title, home_phone, empl_date, work_phone, foto_path, user_name, sex, id_department, is_active, id_employee, is_director, subdiv2, is_head, is_first_head, is_cat, email) FROM stdin;
Галкин Вячеслав Александрович	Галкин В.А.	Галкин	Вячеслав	Александрович	201675	1	816	1968-01-03	183-83	2	9171662060	1993-03-01	+7(917)166-20-60	users_photo\\2837_galkinv.jpg	2837_galkinv	1	5	t	4	\N	\N	t	f	f	Galkin.VA@samspace.ru
Субботина Елена Александровна	Субботина Е.А.	Субботина	Елена	Александровна	203439	1	827	1980-04-12	162-59	24	\N	2002-10-08	+7(987)9101627	users_photo\\2837_subbotina.jpg	2837_subbotina	2	5	f	45	\N	\N	\N	f	f	2837_Subbotina@samspace.ru
Таганов Андрей Михайлович	Таганов А.М.	Таганов	Андрей	Михайлович	204801	\N	\N	1972-12-30	\N	5	\N	\N	\N	users_photo\\2834_Taganov.jpg	2834_Taganov	1	4	t	66	\N	\N	t	f	f	Taganov.AM@samspace.ru
Федотов Максим Сергеевич	Федотов М.С.	Федотов	Максим	Сергеевич	178436	\N	\N	1988-09-21	\N	5	\N	\N	\N	users_photo\\2834_fedotovm.jpg	2834_fedotovm	1	4	t	64	\N	\N	t	f	f	Fedotov.MS@samspace.ru
Исаков Максим Вячеславович	Исаков М.В.	Исаков	Максим	Вячеславович	168519	1	664	1988-03-31	198-14	7	9277500343	2009-09-18	+7(927)750-03-43	users_photo\\2837_Isakov.jpg	2837_Isakov	1	5	t	15	\N	\N	\N	f	f	2837_Isakov@samspace.ru
Кусаинов Борис Эдуардович	Кусаинов Б.Э.	Кусаинов	Борис	Эдуардович	177309	1	800	1987-04-24	194-04	16	9277262347	2013-07-29	+7(917)975-04-91	users_photo\\2837_Kusainov.jpg	2837_Kusainov	1	5	t	6	\N	\N	\N	f	f	2837_Kusainov@samspace.ru
Малиновский Дмитрий Александрович	Малиновский Д.А.	Малиновский	Дмитрий	Александрович	178339	1	831	1985-04-19	198-14	1	9879415952	2013-11-29	нет	users_photo\\2837_malinovskijd.jpg	2837_malinovskijd	1	5	t	8	\N	\N	\N	f	f	malinovskijd@samspace.ru
Обиход Юрий Сергеевич	Обиход Ю.С.	Обиход	Юрий	Сергеевич	165298	2	677	1986-07-26	144-73	11	9372014040	2008-08-27	   +7(927)023-88-17	users_photo\\2837_Obihod.jpg	2837_Obihod	1	5	t	22	\N	\N	\N	f	f	2837_Obihod@samspace.ru
Паньков Егор Алексеевич	Паньков Е.А.	Паньков	Егор	Алексеевич	187063	4	\N	2003-10-07	\N	32	\N	\N	\N	users_photo\\2837_PankovEA.jpg	2837_PankovEA	1	5	t	50	\N	\N	\N	f	f	2837_PankovEA@samspace.ru
Пономарев Илья Владимирович	Пономарев И.В.	Пономарев	Илья	Владимирович	175571	5	606	1989-02-22	186-06	5	89198050262	2012-09-03	+7(917)109-77-74	users_photo\\2837_ponomarevi.jpg	2837_ponomarevi	1	5	t	2	\N	\N	t	f	f	Ponomarev.IV@samspace.ru
Прохорова Елена Юрьевна	Прохорова Е.Ю.	Прохорова	Елена	Юрьевна	202851	4	819	1966-10-19	190-72	14	\N	1990-04-10	+7(917)164-77-66	users_photo\\2837_Prohorova.jpg	2837_Prohorova	2	5	t	41	\N	\N	\N	f	f	2837_Prohorova@samspace.ru
Репин Дмитрий Алексеевич	Репин Д.А.	Репин	Дмитрий	Алексеевич	187291	1	\N	2001-02-22	198-14	10	89276896655	2025-09-15	\N	users_photo\\2837_Repin.jpg	2837_Repin	1	5	t	48	\N	\N	\N	f	f	2837_Repin@samspace.ru
Розгоняев Даниил Федорович	Розгоняев Д.Ф.	Розгоняев	Даниил	Федорович	187210	4	\N	2002-10-24	\N	9	\N	\N	\N	users_photo\\2837_RozgonyaevD.jpg	2837_RozgonyaevD	1	5	t	49	\N	\N	\N	f	f	2837_RozgonyaevD@samspace.ru
Розгоняев Никита Федорович	Розгоняев Н.Ф.	Розгоняев	Никита	Федорович	187127	4	705	2002-10-24	194-96	13	9377981065	2025-06-06	\N	users_photo\\2837_Rozgonyaev.jpg	2837_Rozgonyaev	1	5	t	42	\N	\N	\N	f	f	2837_Rozgonyaev@samspace.ru
Скрипина Альбина Владимировна	Скрипина А.В.	Скрипина	Альбина	Владимировна	204279	4	821	1961-05-17	198-76	4	\N	1983-08-30	+7(937)177-29-72	users_photo\\2837_skripina.jpg	2837_skripina	2	5	t	43	\N	\N	\N	f	f	2837_skripina@samspace.ru
Смирнов Александр Владимирович	Смирнов А.В.	Смирнов	Александр	Владимирович	158739	1	833	1983-10-19	184-68	2	9272636806	2005-08-01	+7(927)903-37-11	users_photo\\2837_smirnovavl.jpg	2837_smirnovavl	1	5	t	9	\N	\N	\N	f	f	smirnovavl@samspace.ru
Смирнова Елена Геннадьевна	Смирнова Е.Г.	Смирнова	Елена	Геннадьевна	181107	3	717	1995-10-31	184-50	23	9608228568	2015-12-11	7(937)799-85-68	users_photo\\2837_Golova.jpg	2837_Golova	2	5	t	26	\N	\N	\N	f	f	Golova.EG@samspace.ru
Соколов Павел Александрович	Соколов П.А.	Соколов	Павел	Александрович	150772	1	647	1979-02-12	190-33	11	9276516533	1999-09-02	+7(927)754-30-79	users_photo\\2837_Sokolov.jpg	2837_Sokolov	1	5	t	11	\N	\N	\N	f	f	2837_Sokolov@samspace.ru
Сонюшкина Людмила Валентиновна	Сонюшкина Л.В.	Сонюшкина	Людмила	Валентиновна	202400	4	824	1958-05-18	190-72	28	\N	1981-06-02	+7(917)942-85-34	users_photo\\2837_Sonushkina.jpg	2837_Sonushkina	2	5	t	44	\N	\N	\N	f	f	2837_Sonushkina@samspace.ru
Титов Андрей Владимирович	Титов А.В.	Титов	Андрей	Владимирович	157619	4	829	1980-01-10	194-96	21	\N	2004-12-01	+7(917)146-98-84	users_photo\\2837_Titov.jpg	2837_Titov	1	5	t	46	\N	\N	\N	f	f	2837_Titov@samspace.ru
Третьякова Наталья Геннадьевна	Третьякова Н.Г.	Третьякова	Наталья	Геннадьевна	204125	4	832	1961-05-06	190-72	3	\N	1983-09-20	+7(961)380-73-66	users_photo\\2837_tretjakova.jpg	2837_tretjakova	2	5	t	47	\N	\N	\N	f	f	2837_tretjakova@samspace.ru
Уклеин Роман Владимирович	Уклеин Р.В.	Уклеин	Роман	Владимирович	183717	1	679	1997-02-11	183-83	12	9277563160	2019-11-13	+7(927)687-79-82	users_photo\\2837_Uklein.jpg	2837_Uklein	1	5	t	12	\N	\N	\N	f	f	2837_Uklein@samspace.ru
Уткин Антон Викторович	Уткин А.В.	Уткин	Антон	Викторович	171547	1	835	1989-07-03	194-04	16	89272991009	2010-10-19	+7(927)756-83-36	users_photo\\2837_Utkin.jpg	2837_Utkin	1	5	t	13	\N	\N	\N	f	f	2837_Utkin@samspace.ru
Трусов Дмитрий Алексеевич	Трусов Д.А.	Трусов	Дмитрий	Алексеевич	161333	\N	\N	1983-07-31	\N	5	\N	\N	\N	users_photo\\2831_trusovd.jpg	2831_trusovd	1	1	t	58	\N	\N	t	f	f	Trusov.DA@samspace.ru
Ямщиков Сергей Викторович	Ямщиков С.В.	Ямщиков	Сергей	Викторович	178423	1	841	1987-12-27	198-14	7	9376466970	2013-11-19	+7(902)187-14-75	users_photo\\2837_Yamshikov.jpg	2837_Yamshikov	1	5	t	16	\N	\N	\N	f	f	2837_Yamshikov@samspace.ru
Панарин Денис Владимирович	Панарин Д.В.	Панарин	Денис	Владимирович	177885	4	813	1991-10-23	198-76	22	\N	2013-09-04	+7(937)647-55-42	users_photo\\2837_Panarin.jpg	2837_Panarin	1	5	t	39	\N	\N	\N	f	f	\N
Старостин Артем Николаевич	Старостин А.Н.	Старостин	Артем	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	users_photo\\2832_starostinar.jpg	2832_starostinar	1	2	t	61	\N	\N	t	f	f	\N
Парфёнов Дмитрий Владиславович	Парфёнов Д.В.	Парфёнов	Дмитрий	Владиславович	160993	\N	\N	1983-11-29	\N	53	\N	\N	\N	users_photo\\2832_Parfenov.jpg	2832_Parfenov	1	2	t	60	\N	\N	t	f	f	2832_Parfenov@samspace.ru
Евменов Андрей Юрьевич	Евменов А.Ю.	Евменов	Андрей	Юрьевич	181076	\N	\N	1988-08-08	\N	5	\N	\N	\N	users_photo\\2833_Evmenov.jpg	2833_Evmenov	1	3	t	62	\N	\N	t	f	f	2833_Evmenov@samspace.ru
Глазецкий Антон Алексеевич	Глазецкий А.А.	Глазецкий	Антон	Алексеевич	168873	\N	\N	1977-10-22	\N	20	\N	\N	\N	users_photo\\2834_Glazetskiy.jpg	2834_Glazetskiy	1	4	t	65	\N	\N	t	t	f	Glazetskiy.AA@samspace.ru
Александрова Наталья Леонидовна	Александрова Н.Л.	Александрова	Наталья	Леонидовна	202873	4	681	1973-12-11	194-91	3	\N	1993-08-31	+7(927)689-51-26	users_photo\\2837_Aleksandrova.jpg	2837_Aleksandrova	2	5	t	30	\N	\N	\N	f	f	2837_Aleksandrova@samspace.ru
Бичеева Кадрия Асхатовна	Бичеева К.А.	Бичеева	Кадрия	Асхатовна	168214	4	701	1986-10-26	190-72	29	\N	2009-08-21	+7(927)010-22-27	users_photo\\2837_Bicheeva.jpg	2837_Bicheeva	2	5	t	31	\N	\N	\N	f	f	2837_Bicheeva@samspace.ru
Гаршин Александр Евгеньевич	Гаршин А.Е.	Гаршин	Александр	Евгеньевич	204509	5	741	1962-07-03	193-59	5	\N	1985-04-10	+7(927)711-34-02	users_photo\\2837_garshin.jpg	2837_garshin	1	5	t	32	\N	\N	t	f	f	garshin.ae@samspace.ru
Гриднева Любовь Анатольевна	Гриднева Л.А.	Гриднева	Любовь	Анатольевна	200797	2	826	1956-08-13	198-72	2	9277241189	1984-07-01	+7(929)704-97-04	users_photo\\2837_gridneval.jpg	2837_gridneval	2	5	t	18	\N	\N	\N	f	f	Gridneva.LA@samspace.ru
Гридяева Наталья Алексеевна	Гридяева Н.А.	Гридяева	Наталья	Алексеевна	203873	4	762	1977-05-25	194-91	3	\N	1998-09-15	+7(927)725-95-14	users_photo\\2837_Gridyaeva.jpg	2837_Gridyaeva	2	5	t	33	\N	\N	\N	f	f	2837_Gridyaeva@samspace.ru
Гузенко Сергей Алексеевич	Гузенко С.А.	Гузенко	Сергей	Алексеевич	185592	4	790	2000-02-06	194-96	18	\N	2023-06-14	+7(927)780-31-49	users_photo\\2837_Guzenko.jpg	2837_Guzenko	1	5	t	34	\N	\N	\N	f	f	2837_Guzenko@samspace.ru
Давыдова Полина Владимировна	Давыдова П.В.	Давыдова	Полина	Владимировна	156774	3	662	1986-01-15	146-79	17	9608222091	2004-08-05	+7(960)825-02-80	users_photo\\2837_davydovap.jpg	2837_davydovap	2	5	t	25	\N	\N	\N	f	f	2837_davydovap@samspace.ru
Жигалов Роман Александрович	Жигалов Р.А.	Жигалов	Роман	Александрович	185462	4	802	1999-01-09	194-93	29	\N	2023-02-09	+7(917)151-64-49	users_photo\\2837_Zhigalov.jpg	2837_Zhigalov	1	5	t	35	\N	\N	\N	f	f	2837_Zhigalov@samspace.ru
Кондратьев Сергей Владимирович	Кондратьев С.В.	Кондратьев	Сергей	Владимирович	165058	4	806	1988-10-23	196-78	18	\N	2008-07-28	+7(937)206-31-98	users_photo\\2837_Kondratev.jpg	2837_Kondratev	1	5	t	36	\N	\N	\N	f	f	2837_Kondratev@samspace.ru
Королев Антон Павлович	Королев А.П.	Королев	Антон	Павлович	184864	4	809	1998-05-16	194-96	29	\N	2022-06-08	+7(987)901-93-40	users_photo\\2837_Korolev.jpg	2837_Korolev	1	5	t	37	\N	\N	\N	f	f	2837_Korolev@samspace.ru
Макарова Ольга Юрьевна	Макарова О.Ю.	Макарова	Ольга	Юрьевна	140112	3	772	1974-08-16	184-50	22	9272966713	1991-10-01	+7(986)955-38-20	users_photo\\2837_Makarova.jpg	2837_Makarova	2	5	t	27	\N	\N	\N	f	f	2837_Makarova@samspace.ru
Никитенкова Анна Сергеевна	Никитенкова А.С.	Никитенкова	Анна	Сергеевна	170797	3	685	1987-02-20	184-50	8	9879280833	2010-07-10	+7(987)928-08-33	users_photo\\2837_Nikitenkova.jpg	2837_Nikitenkova	2	5	t	28	\N	\N	\N	f	f	2837_Nikitenkova@samspace.ru
Никитин Дмитрий Вячеславович	Никитин Д.В.	Никитин	Дмитрий	Вячеславович	171234	2	670	1987-07-27	187-55	2	\N	2010-09-09	+7(999)701-33-37	users_photo\\2837_Nikitin.jpg	2837_Nikitin	1	5	t	19	\N	\N	\N	f	f	2837_Nikitin@samspace.ru
Первушина Ирина Александровна	Первушина И.А.	Первушина	Ирина	Александровна	204021	4	814	1975-01-27	196-78	3	\N	1994-08-02	+7(917)166-31-31	users_photo\\2837_Pervushina.jpg	2837_Pervushina	2	5	t	40	\N	\N	\N	f	f	2837_Pervushina@samspace.ru
Пермяков Дмитрий Алексеевич	Пермяков Д.А.	Пермяков	Дмитрий	Алексеевич	176266	2	657	1984-02-11	196-50	11	9277053999	2013-01-29	+7(927)705-39-99	users_photo\\2837_permjakov.jpg	2837_permjakov	1	5	t	21	\N	\N	\N	f	f	2837_permjakov@samspace.ru
Подольский Вячеслав Модестович	Подольский В.М.	Подольский	Вячеслав	Модестович	204316	5	\N	1960-07-02	196-23	20	\N	1984-02-01	+7(927)767-88-98	users_photo\\2837_podolskii.jpg	2837_podolskii	1	5	t	1	\N	\N	t	t	f	2837_podolskii@samspace.ru
Пучкин Дмитрий Александрович	Пучкин Д.А.	Пучкин	Дмитрий	Александрович	168217	2	825	1987-02-25	197-72	2	9879550356	2009-08-12	+7(919)806-12-90	users_photo\\2837_puchkin.jpg	2837_puchkin	1	5	t	20	\N	\N	\N	f	f	puchkin@samspace.ru
Сухоруков Дмитрий Егорович	Сухоруков Д.Е.	Сухоруков	Дмитрий	Егорович	186908	2	872	2002-08-30	196-50	31	9376555121	2024-12-12	\N	users_photo\\2837_Suhorukov.jpg	2837_Suhorukov	1	5	t	24	\N	\N	\N	f	f	2837_Suhorukov@samspace.ru
Челноков Евгений Анатольевич	Челноков Е.А.	Челноков	Евгений	Анатольевич	175905	2	750	1989-11-30	187-55	2	9277222093	2012-10-10	нет	users_photo\\2837_Chelnokov.jpg	2837_Chelnokov	1	5	t	23	\N	\N	\N	f	f	2837_Chelnokov@samspace.ru
Амерханов Вячеслав Гайфуллович	Амерханов В.Г.	Амерханов	Вячеслав	Гайфуллович	203004	\N	\N	1956-02-07	\N	77	\N	\N	\N	users_photo\\0608_amerhanovv.jpg	0608_amerhanovv	1	7	t	52	t	\N	t	f	f	0608_amerhanovv@samspace.ru
Федоров Андрей Сергеевич	Федоров А.С.	Федоров	Андрей	Сергеевич	183731	\N	\N	1997-05-25	\N	65	\N	\N	\N	users_photo\\2831_Fedorov.jpg	2831_Fedorov	1	6	t	54	\N	\N	t	t	t	Fedorov.AS@samspace.ru
Жуков Виталий Владимирович	Жуков В.В.	Жуков	Виталий	Владимирович	163289	\N	\N	1988-03-06	\N	59	\N	\N	\N	users_photo\\0608_zhukovv.jpg	0608_zhukovv	1	7	t	51	t	\N	t	f	f	Zhukov.VV@samspace.ru
Курунтяев Петр Александрович	Курунтяев П.А.	Курунтяев	Петр	Александрович	169850	\N	\N	1986-09-11	\N	35	\N	\N	\N	users_photo\\0608_kuruntjaev.jpg	0608_kuruntjaev	1	7	t	53	t	\N	t	t	f	Kuruntjaev.PA@samspace.ru
Горбунов Артём Вячеславович	Горбунов А.В.	Горбунов	Артём	Вячеславович	172401	\N	\N	1988-12-30	\N	5	\N	\N	\N	users_photo\\2831_gorbunovar.jpg	2831_gorbunovar	1	1	t	56	\N	\N	t	f	f	gorbunov.av@samspace.ru
Серегин Сергей Николаевич	Серегин С.Н.	Серегин	Сергей	Николаевич	176060	\N	\N	1976-07-18	\N	18	\N	\N	\N	users_photo\\2831_seregin.jpg	2831_seregin	1	1	t	69	\N	\N	t	f	f	seregin.sn@samspace.ru
Цыбусов Максим Дмитриевич	Цыбусов М.Д.	Цыбусов	Максим	Дмитриевич	182450	\N	\N	2002-07-14	\N	30	\N	\N	\N	users_photo\\2831_tsybusov.jpg	2831_tsybusov	1	6	t	72	\N	\N	t	f	t	2831_Tsybusov@samspace.ru
Шульга Александр Сергеевич	Шульга А.С.	Шульга	Александр	Сергеевич	159906	\N	\N	1983-03-17	\N	20	\N	\N	\N	users_photo\\2831_shulga.jpg	2831_shulga	1	1	t	57	\N	\N	t	t	f	Shulga.AS@samspace.ru
Горшков Александр Владимирович	Горшков А.В.	Горшков	Александр	Владимирович	171949	\N	\N	1985-06-16	\N	67	\N	\N	\N	users_photo\\2832_gorshkoval.jpg	2832_gorshkoval	1	2	t	59	\N	\N	t	t	f	Gorshkov.AV@samspace.ru
Нечаева Анна Александровна	Нечаева А.А.	Нечаева	Анна	Александровна	158124	\N	\N	1982-08-30	\N	2	\N	\N	\N	users_photo\\2831_nechaevaa.jpg	2831_nechaevaa	2	6	t	73	\N	\N	t	f	t	Nechaeva.AA@samspace.ru
Кветкин Александр Александрович	Кветкин А.А.	Кветкин	Александр	Александрович	203684	\N	\N	1966-12-07	\N	20	\N	\N	\N	users_photo\\2833_Kvetkin.jpg	2833_Kvetkin	1	3	t	63	\N	\N	t	t	f	Kvetkin.AA@samspace.ru
Лукин Дмитрий Борисович	Лукин Д.Б.	Лукин	Дмитрий	Борисович	168042	\N	\N	1985-01-10	\N	18	\N	\N	\N	users_photo\\2834_lukindm.jpg	2834_lukindm	1	4	t	70	\N	\N	t	f	f	Lukin.DB@samspace.ru
Марычев Алексей Викторович	Марычев А.В.	Марычев	Алексей	Викторович	171493	\N	\N	1988-02-12	\N	19	\N	\N	\N	users_photo\\2834_marychev.jpg	2834_marychev	1	4	t	68	\N	\N	t	f	f	Marychev.AV@samspace.ru
Акиньшина Ульяна Васильевна	Акиньшина У.В.	Акиньшина	Ульяна	Васильевна	168767	4	649	1986-12-24	196-78	18	\N	2009-10-22	+7(962)607-93-55	users_photo\\2837_akinshina.jpg	2837_akinshina	2	5	t	29	\N	\N	\N	f	f	2837_akinshina@samspace.ru
Китаев Александр Александрович	Китаев А.А.	Китаев	Александр	Александрович	178462	1	848	1991-07-06	198-14	19	89874360423	2013-12-17	+7(902)411-40-17	users_photo\\2837_kitaeval.jpg	2837_kitaeval	1	5	t	3	t	\N	t	f	f	Kitaev.AA@samspace.ru
Кривоносова Екатерина Анатольевна	Кривоносова Е.А.	Кривоносова	Екатерина	Анатольевна	163148	4	810	1985-01-18	190-72	14	\N	2007-09-06	+7(927)744-24-46	users_photo\\2837_krivonosova.jpg	2837_krivonosova	2	5	t	38	\N	\N	\N	f	f	2837_krivonosova@samspace.ru
Конопкина Ольга Владимировна	Конопкина О.В.	Конопкина	Ольга	Владимировна	166731	\N	\N	1986-03-08	\N	60	\N	\N	\N	users_photo\\0608_konopkina.jpg	0608_konopkina	2	7	t	79	\N	\N	\N	f	f	Konopkina.OV@samspace.ru
Андреев Сергей Николаевич	Андреев С.Н.	Андреев	Сергей	Николаевич	169331	\N	\N	1955-06-15	\N	17	\N	\N	\N	users_photo\\2831_andreevs.jpg	2831_andreevs	1	1	t	80	\N	\N	\N	f	f	andreevs@samspace.ru
Афанасьева Екатерина Владимировна	Афанасьева Е.В.	Афанасьева	Екатерина	Владимировна	204874	\N	\N	1975-02-23	\N	44	\N	\N	\N	users_photo\\2831_Afanaseva.jpg	2831_Afanaseva	2	1	t	81	\N	\N	\N	f	f	2831_Afanaseva@samspace.ru
Белобородцев Михаил Олегович	Белобородцев М.О.	Белобородцев	Михаил	Олегович	187360	\N	\N	2003-03-27	\N	37	\N	\N	\N	users_photo\\2831_Beloborodtsev.jpg	2831_Beloborodtsev	1	1	t	82	\N	\N	\N	f	f	2831_Beloborodtsev@samspace.ru
Иванов И И	Иванов И.И.	Иванов	И	И	\N	\N	\N	1992-01-15	\N	\N	\N	\N	\N	users_photo\\2837_ivanovii.jpg	2837_ivanovii	1	5	t	78	\N	\N	\N	f	f	\N
Зенин Александр Александрович	Зенин А.А.	Зенин	Александр	Александрович	174521	\N	\N	1989-02-23	\N	19	\N	\N	\N	users_photo\\2834_zenin.jpg	2834_zenin	1	4	t	71	\N	\N	t	f	f	Zenin.AA@samspace.ru
Ефремкина Татьяна Александровна	Ефремкина Т.А.	Ефремкина	Татьяна	Александровна	158122	1	812	1982-05-01	184-68	11	9277089861	2005-03-30	нет	users_photo\\2837_efremkinat.jpg	2837_efremkinat	2	5	t	5	f	\N	t	f	f	efremkinat@samspace.ru
Малиновский Антон Александрович	Малиновский А.А.	Малиновский	Антон	Александрович	166189	1	823	1985-04-19	198-14	1	9278904083	2009-01-14	+7(927)890-40-83	users_photo\\2837_malinovskij.jpg	2837_malinovskij	1	5	t	7	\N	\N	\N	f	f	malinovskij@samspace.ru
Смольников Константин Васильевич	Смольников К.В.	Смольников	Константин	Васильевич	202670	1	834	1969-03-05	190-33	2	2638425	1999-06-01	нет	users_photo\\2837_smolnikov.jpg	2837_smolnikov	1	5	t	10	\N	\N	\N	f	f	smolnikov@samspace.ru
Шажко Дмитрий Александрович	Шажко Д.А.	Шажко	Дмитрий	Александрович	160690	2	837	1984-01-01	196-50	19	9370723424	2006-06-15	+7(927)209-77-98	users_photo\\2837_shazhko.jpg	2837_shazhko	1	5	t	17	\N	\N	t	f	f	Shazhko.DA@samspace.ru
Бузунов Алексей Вячеславович	Бузунов А.В.	Бузунов	Алексей	Вячеславович	187985	\N	\N	1968-05-31	\N	2	\N	\N	\N	users_photo\\2831_Buzunov.jpg	2831_Buzunov	1	1	t	83	\N	\N	\N	f	f	2831_Buzunov@samspace.ru
Вагин Антон Дмитриевич	Вагин А.Д.	Вагин	Антон	Дмитриевич	171093	\N	\N	1989-09-19	\N	23	\N	\N	\N	users_photo\\2831_Vagin.jpg	2831_Vagin	1	1	t	84	\N	\N	\N	f	f	2831_Vagin@samspace.ru
Владимиров Данил Андреевич	Владимиров Д.А.	Владимиров	Данил	Андреевич	183238	\N	\N	1996-06-20	\N	11	\N	\N	\N	users_photo\\2831_Vladimirov.jpg	2831_Vladimirov	1	1	t	85	\N	\N	\N	f	f	2831_Vladimirov@samspace.ru
Гаврилова Инна Владимировна	Гаврилова И.В.	Гаврилова	Инна	Владимировна	182421	\N	\N	1985-06-14	\N	49	\N	\N	\N	users_photo\\2831_Gavrilova.jpg	2831_Gavrilova	2	1	t	86	\N	\N	\N	f	f	2831_Gavrilova@samspace.ru
Галкин Данила Анатольевич	Галкин Д.А.	Галкин	Данила	Анатольевич	160158	\N	\N	1981-02-14	\N	19	\N	\N	\N	users_photo\\2831_galkind.jpg	2831_galkind	1	1	t	87	\N	\N	\N	f	f	2831_galkind@samspace.ru
Галкина Елена Викторовна	Галкина Е.В.	Галкина	Елена	Викторовна	165651	\N	\N	1984-04-15	\N	42	\N	\N	\N	users_photo\\2831_Galkina.jpg	2831_Galkina	2	1	t	88	\N	\N	\N	f	f	2831_Galkina@samspace.ru
Галялетдинова Гелия Рашидовна	Галялетдинова Г.Р.	Галялетдинова	Гелия	Рашидовна	158647	\N	\N	1985-12-24	\N	45	\N	\N	\N	users_photo\\2831_galyaletdinova.jpg	2831_galyaletdinova	2	1	t	89	\N	\N	\N	f	f	galyaletdinova@samspace.ru
Герасимова Наталья Владимировна	Герасимова Н.В.	Герасимова	Наталья	Владимировна	203233	\N	\N	1971-07-22	\N	61	\N	\N	\N	users_photo\\2831_gerasimovana.jpg	2831_gerasimovana	2	1	t	90	\N	\N	\N	f	f	gerasimovana@samspace.ru
Головлев Александр Евгеньевич	Головлев А.Е.	Головлев	Александр	Евгеньевич	157675	\N	\N	1982-03-26	\N	39	\N	\N	\N	users_photo\\2831_Golovlev.jpg	2831_Golovlev	1	1	t	91	\N	\N	\N	f	f	2831_Golovlev@samspace.ru
Груздев Владислав Иванович	Груздев В.И.	Груздев	Владислав	Иванович	187989	\N	\N	2004-01-29	\N	62	\N	\N	\N	users_photo\\2831_Gruzdev.jpg	2831_Gruzdev	1	1	t	92	\N	\N	\N	f	f	2831_Gruzdev@samspace.ru
Гузанов Артем Сергеевич	Гузанов А.С.	Гузанов	Артем	Сергеевич	187290	\N	\N	2004-02-15	\N	37	\N	\N	\N	users_photo\\2831_Guzanov.jpg	2831_Guzanov	1	1	t	93	\N	\N	\N	f	f	2831_Guzanov@samspace.ru
Давыдова Дарья Александровна	Давыдова Д.А.	Давыдова	Дарья	Александровна	182788	\N	\N	1984-08-15	\N	44	\N	\N	\N	users_photo\\2831_Davydova.jpg	2831_Davydova	2	1	t	94	\N	\N	\N	f	f	2831_Davydova@samspace.ru
Долгова Валерия Денисовна	Долгова В.Д.	Долгова	Валерия	Денисовна	187886	\N	\N	2003-06-14	\N	10	\N	\N	\N	users_photo\\2831_Dolgova.jpg	2831_Dolgova	2	1	t	95	\N	\N	\N	f	f	2831_Dolgova@samspace.ru
Дубровский Максим Владимирович	Дубровский М.В.	Дубровский	Максим	Владимирович	184613	\N	\N	1997-07-14	\N	18	\N	\N	\N	users_photo\\2831_Dubrovskiy.jpg	2831_Dubrovskiy	1	1	t	96	\N	\N	\N	f	f	Dubrovskiy.MV@samspace.ru
Егоров Дмитрий Алексеевич	Егоров Д.А.	Егоров	Дмитрий	Алексеевич	166137	\N	\N	1989-06-19	\N	16	\N	\N	\N	users_photo\\2831_Egorov.jpg	2831_Egorov	1	1	t	97	\N	\N	\N	f	f	2831_Egorov@samspace.ru
Захарочкин Владислав Евгеньевич	Захарочкин В.Е.	Захарочкин	Владислав	Евгеньевич	171751	\N	\N	1989-01-10	\N	2	\N	\N	\N	users_photo\\2831_zaharochkin.jpg	2831_zaharochkin	1	1	t	98	\N	\N	\N	f	f	2831_zaharochkin@samspace.ru
Игнатьева Анастасия Валерьевна	Игнатьева А.В.	Игнатьева	Анастасия	Валерьевна	174070	\N	\N	1992-03-06	\N	42	\N	\N	\N	users_photo\\2831_Ignateva.jpg	2831_Ignateva	2	1	t	99	\N	\N	\N	f	f	2831_Ignateva@samspace.ru
Казанин Михаил Викторович	Казанин М.В.	Казанин	Михаил	Викторович	162665	\N	\N	1986-04-10	\N	22	\N	\N	\N	users_photo\\2831_Kazanin.jpg	2831_Kazanin	1	1	t	100	\N	\N	\N	f	f	2831_Kazanin@samspace.ru
Колодина Татьяна Ивановна	Колодина Т.И.	Колодина	Татьяна	Ивановна	181093	\N	\N	1987-11-09	\N	63	\N	\N	\N	users_photo\\2831_kolodina.jpg	2831_kolodina	2	1	t	101	\N	\N	\N	f	f	2831_kolodina@samspace.ru
Коренченко Елена Юрьевна	Коренченко Е.Ю.	Коренченко	Елена	Юрьевна	186859	\N	\N	1982-11-01	\N	39	\N	\N	\N	users_photo\\2831_Korenchenko.jpg	2831_Korenchenko	2	1	t	102	\N	\N	\N	f	f	2831_Korenchenko@samspace.ru
Корольков Алексей Юрьевич	Корольков А.Ю.	Корольков	Алексей	Юрьевич	160026	\N	\N	1983-02-10	\N	2	\N	\N	\N	users_photo\\2831_korolkov.jpg	2831_korolkov	1	1	t	103	\N	\N	\N	f	f	2831_korolkov@samspace.ru
Леднева Анна Евгеньевна	Леднева А.Е.	Леднева	Анна	Евгеньевна	166259	\N	\N	1983-08-05	\N	45	\N	\N	\N	users_photo\\2831_Ledneva.jpg	2831_Ledneva	2	1	t	104	\N	\N	\N	f	f	2831_Ledneva@samspace.ru
Липский Александр Савельевич	Липский А.С.	Липский	Александр	Савельевич	180852	\N	\N	1995-04-01	\N	10	\N	\N	\N	users_photo\\2831_Lipskiy.jpg	2831_Lipskiy	1	1	t	105	\N	\N	\N	f	f	2831_Lipskiy@samspace.ru
Лутин Евгений Александрович	Лутин Е.А.	Лутин	Евгений	Александрович	162525	\N	\N	1988-06-03	\N	11	\N	\N	\N	users_photo\\2831_Lutin.jpg	2831_Lutin	1	1	t	106	\N	\N	\N	f	f	2831_Lutin@samspace.ru
Макаров Денис Юрьевич	Макаров Д.Ю.	Макаров	Денис	Юрьевич	203860	\N	\N	1981-07-28	\N	64	\N	\N	\N	users_photo\\2831_makarovde.jpg	2831_makarovde	1	1	t	107	\N	\N	\N	f	f	2831_makarovde@samspace.ru
Малыхина Антонина Юрьевна	Малыхина А.Ю.	Малыхина	Антонина	Юрьевна	152384	\N	\N	1978-10-10	\N	17	\N	\N	\N	users_photo\\2831_malyhinaa.jpg	2831_malyhinaa	2	1	t	108	\N	\N	\N	f	f	malyhinaa@samspace.ru
Михалев Данила Дмитриевич	Михалев Д.Д.	Михалев	Данила	Дмитриевич	186278	\N	\N	2002-07-27	\N	30	\N	\N	\N	users_photo\\2831_Mihalev.jpg	2831_Mihalev	1	1	t	109	\N	\N	\N	f	f	2831_Mihalev@samspace.ru
Морозова Юлия Алексеевна	Морозова Ю.А.	Морозова	Юлия	Алексеевна	187248	\N	\N	2003-06-18	\N	37	\N	\N	\N	users_photo\\2831_MorozovaY.jpg	2831_MorozovaY	2	1	t	110	\N	\N	\N	f	f	2831_MorozovaY@samspace.ru
Ненашева Александра Владимировна	Ненашева А.В.	Ненашева	Александра	Владимировна	184594	\N	\N	1995-03-16	\N	31	\N	\N	\N	users_photo\\2831_Nenasheva.jpg	2831_Nenasheva	2	1	t	111	\N	\N	\N	f	f	2831_Nenasheva@samspace.ru
Остапенко Ольга Николаевна	Остапенко О.Н.	Остапенко	Ольга	Николаевна	177054	\N	\N	1984-04-01	\N	44	\N	\N	\N	users_photo\\2831_Ostapenko.jpg	2831_Ostapenko	2	1	t	112	\N	\N	\N	f	f	2831_Ostapenko@samspace.ru
Панов Андрей Сергеевич	Панов А.С.	Панов	Андрей	Сергеевич	181880	\N	\N	1995-08-22	\N	18	\N	\N	\N	users_photo\\2831_Panov.jpg	2831_Panov	1	1	t	113	\N	\N	\N	f	f	Panov.AS@samspace.ru
Паршин Сергей Сергеевич	Паршин С.С.	Паршин	Сергей	Сергеевич	172874	\N	\N	1987-06-26	\N	1	\N	\N	\N	users_photo\\2831_parshinse.jpg	2831_parshinse	1	1	t	114	\N	\N	\N	f	f	2831_parshinse@samspace.ru
Петров Константин Глебович	Петров К.Г.	Петров	Константин	Глебович	187121	\N	\N	2003-09-16	\N	37	\N	\N	\N	users_photo\\2831_Petrov.jpg	2831_Petrov	1	1	t	115	\N	\N	\N	f	f	2831_Petrov@samspace.ru
Пирожкова Марина Сергеевна	Пирожкова М.С.	Пирожкова	Марина	Сергеевна	186238	\N	\N	2004-02-23	\N	42	\N	\N	\N	users_photo\\2831_Pirozhkova.jpg	2831_Pirozhkova	2	1	t	116	\N	\N	\N	f	f	2831_Pirozhkova@samspace.ru
Полтораднев Виталий Викторович	Полтораднев В.В.	Полтораднев	Виталий	Викторович	163546	\N	\N	1958-07-21	\N	6	\N	\N	\N	users_photo\\2831_Poltoradnev.jpg	2831_Poltoradnev	1	1	t	117	\N	\N	\N	f	f	2831_Poltoradnev@samspace.ru
Радаева Анна Викторовна	Радаева А.В.	Радаева	Анна	Викторовна	158789	\N	\N	1983-06-21	\N	45	\N	\N	\N	users_photo\\2831_radaeva.jpg	2831_radaeva	2	1	t	118	\N	\N	\N	f	f	radaeva@samspace.ru
Саломатин Станислав Юрьевич	Саломатин С.Ю.	Саломатин	Станислав	Юрьевич	180487	\N	\N	1970-06-01	\N	19	\N	\N	\N	users_photo\\2831_Salomatin.jpg	2831_Salomatin	1	1	t	119	\N	\N	\N	f	f	salomatin.sy@samspace.ru
Семибратова Екатерина Сергеевна	Семибратова Е.С.	Семибратова	Екатерина	Сергеевна	187881	\N	\N	2003-10-08	\N	10	\N	\N	\N	users_photo\\2831_Semibratova.jpg	2831_Semibratova	2	1	t	120	\N	\N	\N	f	f	2831_Semibratova@samspace.ru
Слепых Екатерина Александровна	Слепых Е.А.	Слепых	Екатерина	Александровна	178350	\N	\N	1991-05-04	\N	44	\N	\N	\N	users_photo\\2831_slepyikh.jpg	2831_slepyikh	2	1	t	121	\N	\N	\N	f	f	slepykh.ea@samspace.ru
Сушко Ксения Энверевна	Сушко К.Э.	Сушко	Ксения	Энверевна	182809	\N	\N	1997-02-22	\N	15	\N	\N	\N	users_photo\\2831_Sushko.jpg	2831_Sushko	2	1	t	122	\N	\N	\N	f	f	2831_Sushko@samspace.ru
Утянкин Арсений Владимирович	Утянкин А.В.	Утянкин	Арсений	Владимирович	177679	\N	\N	1986-10-16	\N	23	\N	\N	\N	users_photo\\2831_Utyankin.jpg	2831_Utyankin	1	1	t	123	\N	\N	\N	f	f	2831_Utyankin@samspace.ru
Филатов Дмитрий Юрьевич	Филатов Д.Ю.	Филатов	Дмитрий	Юрьевич	168179	\N	\N	1989-10-31	\N	43	\N	\N	\N	users_photo\\2831_Filatov.jpg	2831_Filatov	1	1	t	124	\N	\N	\N	f	f	2831_Filatov@samspace.ru
Хабибуллина Лилия Губайдулловна	Хабибуллина Л.Г.	Хабибуллина	Лилия	Губайдулловна	165649	\N	\N	1987-12-29	\N	42	\N	\N	\N	users_photo\\2831_habibullinalg.jpg	2831_habibullinalg	2	1	t	125	\N	\N	\N	f	f	2831_habibullinalg@samspace.ru
Хабибуллина Наиля Дамировна	Хабибуллина Н.Д.	Хабибуллина	Наиля	Дамировна	159003	\N	\N	1983-09-30	\N	39	\N	\N	\N	users_photo\\2831_habibullina.jpg	2831_habibullina	2	1	t	126	\N	\N	\N	f	f	Habibullina.ND@samspace.ru
Харчевников Антон Витальевич	Харчевников А.В.	Харчевников	Антон	Витальевич	185264	\N	\N	1995-09-03	\N	7	\N	\N	\N	users_photo\\2831_Harchevnikov.jpg	2831_Harchevnikov	1	1	t	127	\N	\N	\N	f	f	2831_Harchevnikov@samspace.ru
Чирков Максим Владимирович	Чирков М.В.	Чирков	Максим	Владимирович	165681	\N	\N	1981-01-09	\N	23	\N	\N	\N	users_photo\\2831_Chirkov.jpg	2831_Chirkov	1	1	t	128	\N	\N	\N	f	f	2831_Chirkov@samspace.ru
Чистохвалова Светлана Николаевна	Чистохвалова С.Н.	Чистохвалова	Светлана	Николаевна	174882	\N	\N	1987-01-09	\N	42	\N	\N	\N	users_photo\\2831_Chistohvalova.jpg	2831_Chistohvalova	2	1	t	129	\N	\N	\N	f	f	2831_Chistohvalova@samspace.ru
Чужинов Игорь Николаевич	Чужинов И.Н.	Чужинов	Игорь	Николаевич	187295	\N	\N	2003-03-13	\N	37	\N	\N	\N	users_photo\\2831_Chuzhinov.jpg	2831_Chuzhinov	1	1	t	130	\N	\N	\N	f	f	2831_Chuzhinov@samspace.ru
Швецов Николай Юрьевич	Швецов Н.Ю.	Швецов	Николай	Юрьевич	177388	\N	\N	1993-12-20	\N	22	\N	\N	\N	users_photo\\2831_Shvetsov.jpg	2831_Shvetsov	1	1	t	131	\N	\N	\N	f	f	Shvetsov.NY@samspace.ru
Шестериков Владислав Павлович	Шестериков В.П.	Шестериков	Владислав	Павлович	182838	\N	\N	1970-02-13	\N	6	\N	\N	\N	users_photo\\2831_Shesterikov.jpg	2831_Shesterikov	1	1	t	132	\N	\N	\N	f	f	2831_Shesterikov@samspace.ru
Шишов Дмитрий Андреевич	Шишов Д.А.	Шишов	Дмитрий	Андреевич	175462	\N	\N	1992-01-23	\N	7	\N	\N	\N	users_photo\\2831_Shishov.jpg	2831_Shishov	1	1	t	133	\N	\N	\N	f	f	2831_Shishov@samspace.ru
Шугаев Антон Александрович	Шугаев А.А.	Шугаев	Антон	Александрович	185575	\N	\N	1995-07-21	\N	15	\N	\N	\N	users_photo\\2831_Shugaev.jpg	2831_Shugaev	1	1	t	134	\N	\N	\N	f	f	2831_Shugaev@samspace.ru
Юдина Татьяна Сергеевна	Юдина Т.С.	Юдина	Татьяна	Сергеевна	182127	\N	\N	1983-09-05	\N	49	\N	\N	\N	users_photo\\2831_Udina.jpg	2831_Udina	2	1	t	135	\N	\N	\N	f	f	2831_Udina@samspace.ru
Автин Дмитрий Евгеньевич	Автин Д.Е.	Автин	Дмитрий	Евгеньевич	180310	\N	\N	1979-07-30	\N	18	\N	\N	\N	users_photo\\2832_Avtin.jpg	2832_Avtin	1	2	t	136	\N	\N	\N	f	f	2832_Avtin@samspace.ru
Алексеев Анатолий Валентинович	Алексеев А.В.	Алексеев	Анатолий	Валентинович	159957	\N	\N	1983-07-16	\N	22	\N	\N	\N	users_photo\\2832_alekseevaa.jpg	2832_alekseevaa	1	2	t	138	\N	\N	\N	f	f	alekseevaa@samspace.ru
Анисимов Владислав Юрьевич	Анисимов В.Ю.	Анисимов	Владислав	Юрьевич	176589	\N	\N	1985-06-06	\N	40	\N	\N	\N	\N	\N	1	2	t	139	\N	\N	\N	f	f	\N
Аргасцев Вячеслав Анатольевич	Аргасцев В.А.	Аргасцев	Вячеслав	Анатольевич	179068	\N	\N	1965-07-10	\N	46	\N	\N	\N	\N	\N	1	2	t	140	\N	\N	\N	f	f	\N
Асеева Людмила Васильевна	Асеева Л.В.	Асеева	Людмила	Васильевна	123810	\N	\N	1967-03-04	\N	51	\N	\N	\N	users_photo\\2832_aseeva.jpg	2832_aseeva	2	2	t	141	\N	\N	\N	f	f	aseeva@samspace.ru
Бадина Светлана Дмитриевна	Бадина С.Д.	Бадина	Светлана	Дмитриевна	163642	\N	\N	1959-08-07	\N	47	\N	\N	\N	\N	\N	2	2	t	142	\N	\N	\N	f	f	\N
Безлепкин Алексей Валерьевич	Безлепкин А.В.	Безлепкин	Алексей	Валерьевич	159228	\N	\N	1981-10-26	\N	41	\N	\N	\N	users_photo\\2832_Bezlepkin.jpg	2832_Bezlepkin	1	2	t	143	\N	\N	\N	f	f	2832_Bezlepkin@samspace.ru
Береснев Владимир Анатольевич	Береснев В.А.	Береснев	Владимир	Анатольевич	204366	\N	\N	1964-03-02	\N	52	\N	\N	\N	\N	\N	1	2	t	144	\N	\N	\N	f	f	\N
Береснева Ольга Сергеевна	Береснева О.С.	Береснева	Ольга	Сергеевна	172448	\N	\N	1964-03-26	\N	23	\N	\N	\N	users_photo\\2832_beresneva.jpg	2832_beresneva	2	2	t	145	\N	\N	\N	f	f	beresneva@samspace.ru
Букреев Владимир Николаевич	Букреев В.Н.	Букреев	Владимир	Николаевич	204897	\N	\N	1962-02-06	\N	66	\N	\N	\N	\N	\N	1	2	t	146	\N	\N	\N	f	f	\N
Глазунов Константин Юрьевич	Глазунов К.Ю.	Глазунов	Константин	Юрьевич	183903	\N	\N	1983-04-29	\N	40	\N	\N	\N	\N	\N	1	2	t	147	\N	\N	\N	f	f	\N
Глазунов Сергей Борисович	Глазунов С.Б.	Глазунов	Сергей	Борисович	102058	\N	\N	1961-01-25	\N	41	\N	\N	\N	\N	\N	1	2	t	148	\N	\N	\N	f	f	\N
Глухов Дмитрий Александрович	Глухов Д.А.	Глухов	Дмитрий	Александрович	159276	\N	\N	1986-10-25	\N	40	\N	\N	\N	\N	\N	1	2	t	149	\N	\N	\N	f	f	\N
Гоннов Александр Юрьевич	Гоннов А.Ю.	Гоннов	Александр	Юрьевич	161443	\N	\N	1986-07-06	\N	40	\N	\N	\N	\N	\N	1	2	t	150	\N	\N	\N	f	f	\N
Григорьева Светлана Анатольевна	Григорьева С.А.	Григорьева	Светлана	Анатольевна	204557	\N	\N	1965-03-20	\N	68	\N	\N	\N	users_photo\\2832_grigorevas.jpg	2832_grigorevas	2	2	t	151	\N	\N	\N	f	f	grigorevas@samspace.ru
Давыдов Денис Сергеевич	Давыдов Д.С.	Давыдов	Денис	Сергеевич	202419	\N	\N	1980-03-08	\N	22	\N	\N	\N	users_photo\\2832_davydov.jpg	2832_davydov	1	2	t	152	\N	\N	\N	f	f	davydov@samspace.ru
Доронин Александр Валерьевич	Доронин А.В.	Доронин	Александр	Валерьевич	202894	\N	\N	1985-06-29	\N	54	\N	\N	\N	users_photo\\2832_Doronin.jpg	2832_Doronin	1	2	t	153	\N	\N	\N	f	f	2832_Doronin@samspace.ru
Евдокимов Алексей Игоревич	Евдокимов А.И.	Евдокимов	Алексей	Игоревич	176229	\N	\N	1965-01-31	\N	48	\N	\N	\N	\N	\N	1	2	t	154	\N	\N	\N	f	f	\N
Евдокимова Галина Владимировна	Евдокимова Г.В.	Евдокимова	Галина	Владимировна	171202	\N	\N	1984-04-30	\N	55	\N	\N	\N	users_photo\\2832_Evdokimova.jpg	2832_Evdokimova	2	2	t	155	\N	\N	\N	f	f	2832_Evdokimova@samspace.ru
Завьялов Геннадий Павлович	Завьялов Г.П.	Завьялов	Геннадий	Павлович	167376	\N	\N	1960-01-26	\N	43	\N	\N	\N	\N	\N	1	2	t	156	\N	\N	\N	f	f	\N
Зайнулин Ахат Мирсаитович	Зайнулин А.М.	Зайнулин	Ахат	Мирсаитович	107993	\N	\N	1963-03-02	\N	40	\N	\N	\N	\N	\N	1	2	t	157	\N	\N	\N	f	f	\N
Зайцев Владислав Павлович	Зайцев В.П.	Зайцев	Владислав	Павлович	180984	\N	\N	1995-04-20	\N	17	\N	\N	\N	users_photo\\2832_Zaytsev.jpg	2832_Zaytsev	1	2	t	158	\N	\N	\N	f	f	2832_Zaytsev@samspace.ru
Золотухин Сергей Валентинович	Золотухин С.В.	Золотухин	Сергей	Валентинович	171566	\N	\N	1959-06-19	\N	41	\N	\N	\N	\N	\N	1	2	t	159	\N	\N	\N	f	f	\N
Ильин Сергей Олегович	Ильин С.О.	Ильин	Сергей	Олегович	158218	\N	\N	1978-01-04	\N	40	\N	\N	\N	users_photo\\2832_Ilin.jpg	2832_Ilin	1	2	t	160	\N	\N	\N	f	f	2832_Ilin@samspace.ru
Колесников Алексей Михайлович	Колесников А.М.	Колесников	Алексей	Михайлович	182399	\N	\N	1979-03-14	\N	12	\N	\N	\N	users_photo\\2832_Kolesnikov.jpg	2832_Kolesnikov	1	2	t	161	\N	\N	\N	f	f	2832_Kolesnikov@samspace.ru
Которина Юлия Сергеевна	Которина Ю.С.	Которина	Юлия	Сергеевна	177222	\N	\N	1989-12-15	\N	8	\N	\N	\N	users_photo\\2832_Kotorina.jpg	2832_Kotorina	2	2	t	162	\N	\N	\N	f	f	2832_Kotorina@samspace.ru
Крючков Сергей Валерьевич	Крючков С.В.	Крючков	Сергей	Валерьевич	204302	\N	\N	1978-07-09	\N	17	\N	\N	\N	users_photo\\2832_kryuchkovs.jpg	2832_kryuchkovs	1	2	t	163	\N	\N	\N	f	f	kryuchkovs@samspace.ru
Леньков Павел Геннадьевич	Леньков П.Г.	Леньков	Павел	Геннадьевич	134493	\N	\N	1971-08-17	\N	46	\N	\N	\N	\N	\N	1	2	t	164	\N	\N	\N	f	f	\N
Маслов Павел Викторович	Маслов П.В.	Маслов	Павел	Викторович	187638	\N	\N	1978-02-13	\N	69	\N	\N	\N	users_photo\\2832_Maslov.jpg	2832_Maslov	1	2	t	165	\N	\N	\N	f	f	2832_Maslov@samspace.ru
Музыка Николай Евгеньевич	Музыка Н.Е.	Музыка	Николай	Евгеньевич	204755	\N	\N	1971-07-28	\N	41	\N	\N	\N	\N	\N	1	2	t	166	\N	\N	\N	f	f	\N
Никульников Владислав Владимирович	Никульников В.В.	Никульников	Владислав	Владимирович	187994	\N	\N	2007-09-24	\N	56	\N	\N	\N	\N	\N	1	2	t	167	\N	\N	\N	f	f	\N
Обломков Александр Владимирович	Обломков А.В.	Обломков	Александр	Владимирович	204583	\N	\N	1971-10-20	\N	40	\N	\N	\N	\N	\N	1	2	t	168	\N	\N	\N	f	f	\N
Пархаев Александр Владимирович	Пархаев А.В.	Пархаев	Александр	Владимирович	204223	\N	\N	1963-07-16	\N	57	\N	\N	\N	users_photo\\2832_Parhaev.jpg	2832_Parhaev	1	2	t	169	\N	\N	\N	f	f	2832_Parhaev@samspace.ru
Петрухнов Олег Геннадьевич	Петрухнов О.Г.	Петрухнов	Олег	Геннадьевич	160301	\N	\N	1976-11-16	\N	34	\N	\N	\N	users_photo\\2832_Petruhnov.jpg	2832_Petruhnov	1	2	t	170	\N	\N	\N	f	f	2832_Petruhnov@samspace.ru
Просветова Марина Борисовна	Просветова М.Б.	Просветова	Марина	Борисовна	172709	\N	\N	1969-02-23	\N	47	\N	\N	\N	\N	\N	2	2	t	171	\N	\N	\N	f	f	\N
Райков Александр Игоревич	Райков А.И.	Райков	Александр	Игоревич	171023	\N	\N	1988-06-09	\N	52	\N	\N	\N	users_photo\\2832_rajkov.jpg	2832_rajkov	1	2	t	172	\N	\N	\N	f	f	2832_rajkov@samspace.ru
Рябенко Александр Владимирович	Рябенко А.В.	Рябенко	Александр	Владимирович	185326	\N	\N	1989-03-29	\N	40	\N	\N	\N	\N	\N	1	2	t	173	\N	\N	\N	f	f	\N
Салдаев Алексей Владимирович	Салдаев А.В.	Салдаев	Алексей	Владимирович	178937	\N	\N	1985-01-24	\N	70	\N	\N	\N	\N	\N	1	2	t	174	\N	\N	\N	f	f	\N
Салихов Ильнур Рашитович	Салихов И.Р.	Салихов	Ильнур	Рашитович	165715	\N	\N	1989-10-08	\N	54	\N	\N	\N	users_photo\\2832_salihovil.jpg	2832_salihovil	1	2	t	175	\N	\N	\N	f	f	salihovil@samspace.ru
Сальников Олег Геннадьевич	Сальников О.Г.	Сальников	Олег	Геннадьевич	168642	\N	\N	1985-05-11	\N	2	\N	\N	\N	users_photo\\2832_Salnikov.jpg	2832_Salnikov	1	2	t	176	\N	\N	\N	f	f	2832_Salnikov@samspace.ru
Самойленко Олег Геннадьевич	Самойленко О.Г.	Самойленко	Олег	Геннадьевич	204982	\N	\N	1964-07-26	\N	41	\N	\N	\N	\N	\N	1	2	t	177	\N	\N	\N	f	f	\N
Сараев Павел Владимирович	Сараев П.В.	Сараев	Павел	Владимирович	163278	\N	\N	1968-06-30	\N	17	\N	\N	\N	users_photo\\2832_saraevp.jpg	2832_saraevp	1	2	t	178	\N	\N	\N	f	f	Saraev.PV@samspace.ru
Сартин Антон Олегович	Сартин А.О.	Сартин	Антон	Олегович	178316	\N	\N	1986-07-08	\N	22	\N	\N	\N	users_photo\\2832_sartin.jpg	2832_sartin	1	2	t	179	\N	\N	\N	f	f	sartin@samspace.ru
Седов Антон Андреевич	Седов А.А.	Седов	Антон	Андреевич	188191	\N	\N	2004-11-11	\N	10	\N	\N	\N	users_photo\\2832_Sedov.jpg	2832_Sedov	1	2	t	180	\N	\N	\N	f	f	2832_Sedov@samspace.ru
Сочнев Аркадий Сергеевич	Сочнев А.С.	Сочнев	Аркадий	Сергеевич	187995	\N	\N	2007-02-04	\N	56	\N	\N	\N	\N	\N	1	2	t	181	\N	\N	\N	f	f	\N
Струкова Дарья Олеговна	Струкова Д.О.	Струкова	Дарья	Олеговна	166596	\N	\N	1990-11-10	\N	57	\N	\N	\N	users_photo\\2832_Strukova.jpg	2832_Strukova	2	2	t	182	\N	\N	\N	f	f	2832_Strukova@samspace.ru
Сулейманова Наталья Васильевна	Сулейманова Н.В.	Сулейманова	Наталья	Васильевна	175187	\N	\N	1985-04-08	\N	8	\N	\N	\N	\N	\N	2	2	t	183	\N	\N	\N	f	f	\N
Тарасов Александр Михайлович	Тарасов А.М.	Тарасов	Александр	Михайлович	170500	\N	\N	1995-03-16	\N	46	\N	\N	\N	users_photo\\2832_Tarasov.jpg	2832_Tarasov	1	2	t	185	\N	\N	\N	f	f	2832_Tarasov@samspace.ru
Темарцев Алексей Владимирович	Темарцев А.В.	Темарцев	Алексей	Владимирович	185044	\N	\N	1986-03-11	\N	48	\N	\N	\N	\N	\N	1	2	t	186	\N	\N	\N	f	f	\N
Тимонин Юрий Александрович	Тимонин Ю.А.	Тимонин	Юрий	Александрович	171739	\N	\N	1985-09-09	\N	2	\N	\N	\N	users_photo\\2832_timoninju.jpg	2832_timoninju	1	2	t	187	\N	\N	\N	f	f	2832_timoninju@samspace.ru
Томук Сергей Иванович	Томук С.И.	Томук	Сергей	Иванович	180063	\N	\N	1957-06-18	\N	71	\N	\N	\N	\N	\N	1	2	t	188	\N	\N	\N	f	f	\N
Учаева Валентина Константиновна	Учаева В.К.	Учаева	Валентина	Константиновна	93016	\N	\N	1958-05-30	\N	47	\N	\N	\N	\N	\N	2	2	t	189	\N	\N	\N	f	f	\N
Федорин Андрей Юрьевич	Федорин А.Ю.	Федорин	Андрей	Юрьевич	144598	\N	\N	1975-07-15	\N	40	\N	\N	\N	\N	\N	1	2	t	190	\N	\N	\N	f	f	\N
Федотов Вячеслав Александрович	Федотов В.А.	Федотов	Вячеслав	Александрович	187251	\N	\N	2000-08-11	\N	40	\N	\N	\N	\N	\N	1	2	t	191	\N	\N	\N	f	f	\N
Федякин Дмитрий Олегович	Федякин Д.О.	Федякин	Дмитрий	Олегович	161636	\N	\N	1990-10-21	\N	41	\N	\N	\N	\N	\N	1	2	t	192	\N	\N	\N	f	f	\N
Хасанов Ринат Махсутович	Хасанов Р.М.	Хасанов	Ринат	Махсутович	179359	\N	\N	1984-03-31	\N	40	\N	\N	\N	users_photo\\2832_Hasanov.jpg	2832_Hasanov	1	2	t	193	\N	\N	\N	f	f	2832_Hasanov@samspace.ru
Хмеленок Никита Сергеевич	Хмеленок Н.С.	Хмеленок	Никита	Сергеевич	188066	\N	\N	2004-05-29	\N	37	\N	\N	\N	users_photo\\2832_Hmelenok.jpg	2832_Hmelenok	1	2	t	194	\N	\N	\N	f	f	2832_Hmelenok@samspace.ru
Цапенко Алексей Анатольевич	Цапенко А.А.	Цапенко	Алексей	Анатольевич	188000	\N	\N	2002-12-12	\N	10	\N	\N	\N	users_photo\\2832_Tsapenko.jpg	2832_Tsapenko	1	2	t	195	\N	\N	\N	f	f	2832_Tsapenko@samspace.ru
Цылёв Владимир Павлович	Цылёв В.П.	Цылёв	Владимир	Павлович	204081	\N	\N	1957-07-25	\N	22	\N	\N	\N	users_photo\\2832_tsylev.jpg	2832_tsylev	1	2	t	196	\N	\N	\N	f	f	tsylev@samspace.ru
Шмойлов Алексей Алексеевич	Шмойлов А.А.	Шмойлов	Алексей	Алексеевич	170825	\N	\N	1988-08-16	\N	19	\N	\N	\N	users_photo\\2832_Shmoylov.jpg	2832_Shmoylov	1	2	t	197	\N	\N	\N	f	f	2832_Shmoylov@samspace.ru
Юдин Алексей Игоревич	Юдин А.И.	Юдин	Алексей	Игоревич	182238	\N	\N	1986-11-30	\N	48	\N	\N	\N	\N	\N	1	2	t	198	\N	\N	\N	f	f	\N
Агильер Виктория Львовна	Агильер В.Л.	Агильер	Виктория	Львовна	172797	\N	\N	1984-05-23	\N	50	\N	\N	\N	users_photo\\2833_Agiler.jpg	2833_Agiler	2	3	t	199	\N	\N	\N	f	f	833_Agiler@samspace.ru
Алешин Сергей Сергеевич	Алешин С.С.	Алешин	Сергей	Сергеевич	177912	\N	\N	1990-06-26	\N	7	\N	\N	\N	users_photo\\2833_Aleshin.jpg	2833_Aleshin	1	3	t	200	\N	\N	\N	f	f	2833_Aleshin@samspace.ru
Антипов Денис Владимирович	Антипов Д.В.	Антипов	Денис	Владимирович	169584	\N	\N	1990-12-08	\N	58	\N	\N	\N	users_photo\\2833_Antipov.jpg	2833_Antipov	1	3	t	201	\N	\N	\N	f	f	2833_Antipov@samspace.ru
Волошин Дмитрий Александрович	Волошин Д.А.	Волошин	Дмитрий	Александрович	200936	\N	\N	1969-02-22	\N	1	\N	\N	\N	users_photo\\2833_Voloshin.jpg	2833_Voloshin	1	3	t	202	\N	\N	\N	f	f	2833_Voloshin@samspace.ru
Гаврилов Михаил Владимирович	Гаврилов М.В.	Гаврилов	Михаил	Владимирович	174776	\N	\N	1988-03-03	\N	22	\N	\N	\N	users_photo\\2833_Gavrilov.jpg	2833_Gavrilov	1	3	t	203	\N	\N	\N	f	f	2833_Gavrilov@samspace.ru
Галкин Илья Анатольевич	Галкин И.А.	Галкин	Илья	Анатольевич	160157	\N	\N	1981-02-14	\N	7	\N	\N	\N	users_photo\\2833_galkinil.jpg	2833_galkinil	1	3	t	204	\N	\N	\N	f	f	2833_galkinil@samspace.ru
Дементьев Василий Алексеевич	Дементьев В.А.	Дементьев	Василий	Алексеевич	154920	\N	\N	1984-08-15	\N	6	\N	\N	\N	users_photo\\2833_Dementev.jpg	2833_Dementev	1	3	t	205	\N	\N	\N	f	f	2833_Dementev@samspace.ru
Дементьева Юлия Леонидовна	Дементьева Ю.Л.	Дементьева	Юлия	Леонидовна	158125	\N	\N	1985-04-18	\N	6	\N	\N	\N	users_photo\\833_Dyatlova.jpg	833_Dyatlova	2	3	t	206	\N	\N	\N	f	f	833_Dyatlova@samspace.ru
Ерхов Павел Алексеевич	Ерхов П.А.	Ерхов	Павел	Алексеевич	163365	\N	\N	1987-08-29	\N	1	\N	\N	\N	users_photo\\2833_Erhov.jpg	2833_Erhov	1	3	t	207	\N	\N	\N	f	f	2833_Erhov@samspace.ru
Ефремов Дмитрий Александрович	Ефремов Д.А.	Ефремов	Дмитрий	Александрович	202758	\N	\N	1981-07-30	\N	26	\N	\N	\N	users_photo\\2833_Efremov.jpg	2833_Efremov	1	3	t	208	\N	\N	\N	f	f	2833_Efremov@samspace.ru
Журавлева Юлия Васильевна	Журавлева Ю.В.	Журавлева	Юлия	Васильевна	186143	\N	\N	1980-03-15	\N	30	\N	\N	\N	users_photo\\2833_Zhuravleva.jpg	2833_Zhuravleva	2	3	t	209	\N	\N	\N	f	f	2833_Zhuravleva@samspace.ru
Зрелов Виталий Владимирович	Зрелов В.В.	Зрелов	Виталий	Владимирович	161440	\N	\N	1983-02-10	\N	11	\N	\N	\N	users_photo\\2833_zrelov.jpg	2833_zrelov	1	3	t	210	\N	\N	\N	f	f	2833_zrelov@samspace.ru
Казаков Валентин Валентинович	Казаков В.В.	Казаков	Валентин	Валентинович	175610	\N	\N	1963-05-14	\N	43	\N	\N	\N	\N	\N	1	3	t	212	\N	\N	\N	f	f	\N
Казакова Юлия Валентиновна	Казакова Ю.В.	Казакова	Юлия	Валентиновна	179136	\N	\N	1987-10-03	\N	72	\N	\N	\N	users_photo\\2833_Kazakova.jpg	2833_Kazakova	2	3	t	213	\N	\N	\N	f	f	2833_Kazakova@samspace.ru
Коновалова Ирина Александровна	Коновалова И.А.	Коновалова	Ирина	Александровна	181156	\N	\N	1968-01-10	\N	55	\N	\N	\N	users_photo\\2833_KonovalovaI.jpg	2833_KonovalovaI	2	3	t	214	\N	\N	\N	f	f	2833_KonovalovaI@samspace.ru
Королев Роман Сергеевич	Королев Р.С.	Королев	Роман	Сергеевич	171403	\N	\N	1987-10-04	\N	1	\N	\N	\N	users_photo\\2833_Korolev.jpg	2833_Korolev	1	3	t	215	\N	\N	\N	f	f	833_Korolev@samspace.ru
Котлова Алла Геннадьевна	Котлова А.Г.	Котлова	Алла	Геннадьевна	184652	\N	\N	1981-04-21	\N	23	\N	\N	\N	users_photo\\2833_Kotlova.jpg	2833_Kotlova	2	3	t	216	\N	\N	\N	f	f	2833_Kotlova@samspace.ru
Криворотов Сергей Николаевич	Криворотов С.Н.	Криворотов	Сергей	Николаевич	179775	\N	\N	1973-07-31	\N	73	\N	\N	\N	\N	\N	1	3	t	217	\N	\N	\N	f	f	\N
Кузнецов Леонид Алексеевич	Кузнецов Л.А.	Кузнецов	Леонид	Алексеевич	161483	\N	\N	1983-10-11	\N	19	\N	\N	\N	users_photo\\2833_Kuznetsov.jpg	2833_Kuznetsov	1	3	t	218	\N	\N	\N	f	f	Kuznetsov.LA@samspace.ru
Лиманский Игорь Анатольевич	Лиманский И.А.	Лиманский	Игорь	Анатольевич	160159	\N	\N	1981-02-17	\N	17	\N	\N	\N	users_photo\\2833_limanskii.jpg	2833_limanskii	1	3	t	219	\N	\N	\N	f	f	Limanskii.IA@samspace.ru
Мельников Антон Сергеевич	Мельников А.С.	Мельников	Антон	Сергеевич	182803	\N	\N	1994-10-12	\N	19	\N	\N	\N	users_photo\\2834_MelnikovA.jpg	2834_MelnikovA	1	3	t	220	\N	\N	\N	f	f	2833_MelnikovA@samspace.ru
Мельников Спартак Николаевич	Мельников С.Н.	Мельников	Спартак	Николаевич	203255	\N	\N	1979-04-14	\N	1	\N	\N	\N	users_photo\\2833_Melnikov.jpg	2833_Melnikov	1	3	t	221	\N	\N	\N	f	f	2833_Melnikov@samspace.ru
Моисеев Виктор Викторович	Моисеев В.В.	Моисеев	Виктор	Викторович	171336	\N	\N	1979-05-18	\N	6	\N	\N	\N	users_photo\\2833_Moiseev.jpg	2833_Moiseev	1	3	t	222	\N	\N	\N	f	f	2833_Moiseev@samspace.ru
Нюхалов Алексей Игоревич	Нюхалов А.И.	Нюхалов	Алексей	Игоревич	181069	\N	\N	1992-08-10	\N	6	\N	\N	\N	users_photo\\2833_Nuhalov.jpg	2833_Nuhalov	1	3	t	223	\N	\N	\N	f	f	2833_Nuhalov@samspace.ru
Пеньков Сергей Александрович	Пеньков С.А.	Пеньков	Сергей	Александрович	177034	\N	\N	1972-11-16	\N	39	\N	\N	\N	users_photo\\2833_Penkov.jpg	2833_Penkov	1	3	t	224	\N	\N	\N	f	f	2833_Penkov@samspace.ru
Пиметов Юрий Георгиевич	Пиметов Ю.Г.	Пиметов	Юрий	Георгиевич	177845	\N	\N	1992-09-18	\N	6	\N	\N	\N	users_photo\\2833_Pimetov.jpg	2833_Pimetov	1	3	t	225	\N	\N	\N	f	f	2833_Pimetov@samspace.ru
Полин Никита Николаевич	Полин Н.Н.	Полин	Никита	Николаевич	187711	\N	\N	2002-11-25	\N	38	\N	\N	\N	users_photo\\2833_Polin.jpg	2833_Polin	1	3	t	226	\N	\N	\N	f	f	2833_Polin@samspace.ru
Поспелов Андрей Геннадьевич	Поспелов А.Г.	Поспелов	Андрей	Геннадьевич	119838	\N	\N	1966-08-03	\N	6	\N	\N	\N	users_photo\\2833_Pospelov.jpg	2833_Pospelov	1	3	t	227	\N	\N	\N	f	f	2833_Pospelov@samspace.ru
Пулькина Дарья Валерьевна	Пулькина Д.В.	Пулькина	Дарья	Валерьевна	187017	\N	\N	1992-01-29	\N	30	\N	\N	\N	users_photo\\2833_Pulkina.jpg	2833_Pulkina	2	3	t	228	\N	\N	\N	f	f	2833_Pulkina@samspace.ru
Разорвин Антон Дмитриевич	Разорвин А.Д.	Разорвин	Антон	Дмитриевич	187956	\N	\N	2003-04-05	\N	74	\N	\N	\N	users_photo\\2833_Razorvin.jpg	2833_Razorvin	1	3	t	229	\N	\N	\N	f	f	2833_Razorvin@samspace.ru
Русова Маргарита Вячеславовна	Русова М.В.	Русова	Маргарита	Вячеславовна	170174	\N	\N	1987-02-06	\N	8	\N	\N	\N	users_photo\\2833_Rusova.jpg	2833_Rusova	2	3	t	230	\N	\N	\N	f	f	2833_Rusova@samspace.ru
Самойлов Артемий Дмитриевич	Самойлов А.Д.	Самойлов	Артемий	Дмитриевич	187702	\N	\N	2003-12-02	\N	38	\N	\N	\N	users_photo\\2833_Samoylov.jpg	2833_Samoylov	1	3	t	231	\N	\N	\N	f	f	2833_Samoylov@samspace.ru
Солдатенко Валерий Александрович	Солдатенко В.А.	Солдатенко	Валерий	Александрович	147166	\N	\N	1975-01-17	\N	6	\N	\N	\N	users_photo\\2833_soldatenko.jpg	2833_soldatenko	1	3	t	232	\N	\N	\N	f	f	Soldatenko.VA@samspace.ru
Стаканов Андрей Олегович	Стаканов А.О.	Стаканов	Андрей	Олегович	178158	\N	\N	1991-12-08	\N	1	\N	\N	\N	users_photo\\2833_Stakanov.jpg	2833_Stakanov	1	3	t	233	\N	\N	\N	f	f	2833_Stakanov@samspace.ru
Сушко Дмитрий Эдуардович	Сушко Д.Э.	Сушко	Дмитрий	Эдуардович	180948	\N	\N	1995-06-30	\N	7	\N	\N	\N	users_photo\\2833_Sushko.jpg	2833_Sushko	1	3	t	234	\N	\N	\N	f	f	2833_Sushko@samspace.ru
Токарева Маргарита Владимировна	Токарева М.В.	Токарева	Маргарита	Владимировна	145309	\N	\N	1977-08-21	\N	51	\N	\N	\N	users_photo\\2833_Tokareva.jpg	2833_Tokareva	2	3	t	235	\N	\N	\N	f	f	2833_Tokareva@samspace.ru
Ушаков Александр Владимирович	Ушаков А.В.	Ушаков	Александр	Владимирович	203533	\N	\N	1976-02-28	\N	19	\N	\N	\N	users_photo\\2833_Ushakov.jpg	2833_Ushakov	1	3	t	236	\N	\N	\N	f	f	Ushakov.AV@samspace.ru
Фадеев Денис Михайлович	Фадеев Д.М.	Фадеев	Денис	Михайлович	184795	\N	\N	1992-11-29	\N	7	\N	\N	\N	users_photo\\2833_Fadeev.jpg	2833_Fadeev	1	3	t	237	\N	\N	\N	f	f	2833_Fadeev@samspace.ru
Федько Глеб Вячеславович	Федько Г.В.	Федько	Глеб	Вячеславович	187601	\N	\N	2002-08-18	\N	38	\N	\N	\N	users_photo\\2833_Fedko.jpg	2833_Fedko	1	3	t	238	\N	\N	\N	f	f	2833_Fedko@samspace.ru
Чернов Данила Алексеевич	Чернов Д.А.	Чернов	Данила	Алексеевич	185438	\N	\N	1987-03-24	\N	7	\N	\N	\N	users_photo\\2833_Chernov.jpg	2833_Chernov	1	3	t	239	\N	\N	\N	f	f	2833_Chernov@samspace.ru
Шиманаев Владимир Юрьевич	Шиманаев В.Ю.	Шиманаев	Владимир	Юрьевич	179738	\N	\N	1990-05-07	\N	6	\N	\N	\N	users_photo\\2833_Shimanaev.jpg	2833_Shimanaev	1	3	t	240	\N	\N	\N	f	f	2833_Shimanaev@samspace.ru
Шмырков Вячеслав Владимирович	Шмырков В.В.	Шмырков	Вячеслав	Владимирович	165216	\N	\N	1979-02-07	\N	1	\N	\N	\N	users_photo\\2833_Shmyrkov.jpg	2833_Shmyrkov	1	3	t	241	\N	\N	\N	f	f	2833_Shmyrkov@samspace.ru
Якимов Вячеслав Николаевич	Якимов В.Н.	Якимов	Вячеслав	Николаевич	176024	\N	\N	1981-08-26	\N	58	\N	\N	\N	users_photo\\2833_Yakimov.jpg	2833_Yakimov	1	3	t	242	\N	\N	\N	f	f	2833_Yakimov@samspace.ru
Яценко Никита Витальевич	Яценко Н.В.	Яценко	Никита	Витальевич	178553	\N	\N	1993-11-03	\N	7	\N	\N	\N	users_photo\\2833_Yatsenko.jpg	2833_Yatsenko	1	3	t	243	\N	\N	\N	f	f	2833_Yatsenko@samspace.ru
Абузяров Фарид Равилович	Абузяров Ф.Р.	Абузяров	Фарид	Равилович	203288	\N	\N	1959-12-05	\N	18	\N	\N	\N	users_photo\\2834_Abuzyarov.jpg	2834_Abuzyarov	1	4	t	244	\N	\N	\N	f	f	2834_Abuzyarov@samspace.ru
Аверьянов Сергей Владимирович	Аверьянов С.В.	Аверьянов	Сергей	Владимирович	179988	\N	\N	1976-09-09	\N	16	\N	\N	\N	\N	\N	1	4	t	245	\N	\N	\N	f	f	\N
Антонов Юрий Владимирович	Антонов Ю.В.	Антонов	Юрий	Владимирович	155727	\N	\N	1979-04-05	\N	18	\N	\N	\N	users_photo\\2834_Antonov.jpg	2834_Antonov	1	4	t	246	\N	\N	\N	f	f	2834_Antonov@samspace.ru
Барищик Светлана Викторовна	Барищик С.В.	Барищик	Светлана	Викторовна	160856	\N	\N	1987-07-07	\N	23	\N	\N	\N	users_photo\\2834_Barishik.jpg	2834_Barishik	2	4	t	247	\N	\N	\N	f	f	2834_Barishik@samspace.ru
Бахтеев Мансур Исмагилович	Бахтеев М.И.	Бахтеев	Мансур	Исмагилович	131754	\N	\N	1970-08-28	\N	43	\N	\N	\N	\N	\N	1	4	t	248	\N	\N	\N	f	f	\N
Блавацкий Игорь Эдуардович	Блавацкий И.Э.	Блавацкий	Игорь	Эдуардович	203811	\N	\N	1960-11-02	\N	16	\N	\N	\N	\N	\N	1	4	t	249	\N	\N	\N	f	f	\N
Вяльцев Максим Евгеньевич	Вяльцев М.Е.	Вяльцев	Максим	Евгеньевич	176586	\N	\N	1975-07-10	\N	16	\N	\N	\N	users_photo\\2834_Vyaltsev.jpg	2834_Vyaltsev	1	4	t	250	\N	\N	\N	f	f	2834_Vyaltsev@samspace.ru
Гаврилов Виталий Александрович	Гаврилов В.А.	Гаврилов	Виталий	Александрович	174365	\N	\N	1989-05-31	\N	2	\N	\N	\N	users_photo\\2834_gavrilovv.jpg	2834_gavrilovv	1	4	t	251	\N	\N	\N	f	f	Gavrilov@samspace.ru
Галкин Юрий Григорьевич	Галкин Ю.Г.	Галкин	Юрий	Григорьевич	163096	\N	\N	1987-10-05	\N	1	\N	\N	\N	users_photo\\2834_galkinyu.jpg	2834_galkinyu	1	4	t	252	\N	\N	\N	f	f	galkinyu@samspace.ru
Гаршин Сергей Юрьевич	Гаршин С.Ю.	Гаршин	Сергей	Юрьевич	166530	\N	\N	1988-03-01	\N	16	\N	\N	\N	users_photo\\2834_garshins.jpg	2834_garshins	1	4	t	253	\N	\N	\N	f	f	garshins@samspace.ru
Гончаров Андрей Максимович	Гончаров А.М.	Гончаров	Андрей	Максимович	185179	\N	\N	2002-08-23	\N	40	\N	\N	\N	users_photo\\2834_Goncharov.jpg	2834_Goncharov	1	4	t	254	\N	\N	\N	f	f	2834_Goncharov@samspace.ru
Гордеев Алексей Анатольевич	Гордеев А.А.	Гордеев	Алексей	Анатольевич	151049	\N	\N	1975-04-12	\N	16	\N	\N	\N	\N	\N	1	4	t	255	\N	\N	\N	f	f	\N
Гришин Михаил Станиславович	Гришин М.С.	Гришин	Михаил	Станиславович	187889	\N	\N	2003-06-07	\N	38	\N	\N	\N	users_photo\\2834_Grishin.jpg	2834_Grishin	1	4	t	256	\N	\N	\N	f	f	2834_Grishin@samspace.ru
Гурин Иван Александрович	Гурин И.А.	Гурин	Иван	Александрович	179631	\N	\N	1991-12-28	\N	6	\N	\N	\N	users_photo\\2834_Gurin.jpg	2834_Gurin	1	4	t	257	\N	\N	\N	f	f	2834_Gurin@samspace.ru
Дубова Светлана Яковлевна	Дубова С.Я.	Дубова	Светлана	Яковлевна	157066	\N	\N	1985-04-21	\N	8	\N	\N	\N	users_photo\\2834_Dubova.jpg	2834_Dubova	2	4	t	258	\N	\N	\N	f	f	2834_Dubova@samspace.ru
Зможный Глеб Андреевич	Зможный Г.А.	Зможный	Глеб	Андреевич	183519	\N	\N	1999-11-05	\N	7	\N	\N	\N	users_photo\\2834_Zmozhnyy.jpg	2834_Zmozhnyy	1	4	t	259	\N	\N	\N	f	f	2834_Zmozhnyy@samspace.ru
Зубов Александр Николаевич	Зубов А.Н.	Зубов	Александр	Николаевич	158893	\N	\N	1983-08-02	\N	6	\N	\N	\N	users_photo\\2834_Zubov.jpg	2834_Zubov	1	4	t	260	\N	\N	\N	f	f	2834_Zubov@samspace.ru
Иовлева Марина Сергеевна	Иовлева М.С.	Иовлева	Марина	Сергеевна	162787	\N	\N	1987-11-22	\N	11	\N	\N	\N	users_photo\\2834_Iovleva.jpg	2834_Iovleva	2	4	t	261	\N	\N	\N	f	f	2834_Iovleva@samspace.ru
Клечкин Григорий Геннадьевич	Клечкин Г.Г.	Клечкин	Григорий	Геннадьевич	174516	\N	\N	1990-11-08	\N	18	\N	\N	\N	users_photo\\2834_Klechkin.jpg	2834_Klechkin	1	4	t	262	\N	\N	\N	f	f	2834_Klechkin@samspace.ru
Комаров Анатолий Иванович	Комаров А.И.	Комаров	Анатолий	Иванович	203159	\N	\N	1955-09-28	\N	1	\N	\N	\N	users_photo\\2834_komarovai.jpg	2834_komarovai	1	4	t	263	\N	\N	\N	f	f	komarovai@samspace.ru
Копцев Антон Сергеевич	Копцев А.С.	Копцев	Антон	Сергеевич	170421	\N	\N	1983-05-26	\N	23	\N	\N	\N	users_photo\\2834_kopcev.jpg	2834_kopcev	1	4	t	264	\N	\N	\N	f	f	2834_kopcev@samspace.ru
Макаров Иван Николаевич	Макаров И.Н.	Макаров	Иван	Николаевич	180808	\N	\N	1994-01-09	\N	6	\N	\N	\N	users_photo\\2834_MakarovIN.jpg	2834_MakarovIN	1	4	t	265	\N	\N	\N	f	f	Makarov.IN@samspace.ru
Макаров Сергей Валентинович	Макаров С.В.	Макаров	Сергей	Валентинович	204117	\N	\N	1968-02-12	\N	16	\N	\N	\N	users_photo\\2834_Makarov.jpg	2834_Makarov	1	4	t	266	\N	\N	\N	f	f	2834_Makarov@samspace.ru
Малакаев Тимур Андреевич	Малакаев Т.А.	Малакаев	Тимур	Андреевич	182632	\N	\N	2000-06-22	\N	38	\N	\N	\N	users_photo\\2834_Malakaev.jpg	2834_Malakaev	1	4	t	267	\N	\N	\N	f	f	2834_Malakaev@samspace.ru
Марков Вячеслав Павлович	Марков В.П.	Марков	Вячеслав	Павлович	204828	\N	\N	1951-05-12	\N	16	\N	\N	\N	\N	\N	1	4	t	268	\N	\N	\N	f	f	\N
Морозов Никита Васильевич	Морозов Н.В.	Морозов	Никита	Васильевич	188112	\N	\N	2003-08-10	\N	38	\N	\N	\N	users_photo\\2834_Morozov.jpg	2834_Morozov	1	4	t	269	\N	\N	\N	f	f	2834_Morozov@samspace.ru
Мусатов Станислав Владимирович	Мусатов С.В.	Мусатов	Станислав	Владимирович	170000	\N	\N	1981-07-14	\N	16	\N	\N	\N	\N	\N	1	4	t	270	\N	\N	\N	f	f	\N
Нестеров Вячеслав Михайлович	Нестеров В.М.	Нестеров	Вячеслав	Михайлович	175639	\N	\N	1988-11-22	\N	18	\N	\N	\N	users_photo\\2834_nesterovv.jpg	2834_nesterovv	1	4	t	271	\N	\N	\N	f	f	nesterovv@samspace.ru
Панов Сергей Эдуардович	Панов С.Э.	Панов	Сергей	Эдуардович	170377	\N	\N	1962-04-28	\N	1	\N	\N	\N	users_photo\\2834_panovs.jpg	2834_panovs	1	4	t	272	\N	\N	\N	f	f	panovs@samspace.ru
Паркаев Артем Валерьевич	Паркаев А.В.	Паркаев	Артем	Валерьевич	187003	\N	\N	1999-12-27	\N	38	\N	\N	\N	users_photo\\2834_Parkaev.jpg	2834_Parkaev	1	4	t	273	\N	\N	\N	f	f	2834_Parkaev@samspace.ru
Попов Александр Дмитриевич	Попов А.Д.	Попов	Александр	Дмитриевич	177539	\N	\N	1989-12-26	\N	1	\N	\N	\N	users_photo\\2834_popoval.jpg	2834_popoval	1	4	t	274	\N	\N	\N	f	f	popoval@samspace.ru
Попов Дмитрий Владимирович	Попов Д.В.	Попов	Дмитрий	Владимирович	118329	\N	\N	1966-01-24	\N	75	\N	\N	\N	users_photo\\2834_Popov.jpg	2834_Popov	1	4	t	275	\N	\N	\N	f	f	2834_Popov@samspace.ru
Росляков Валерий Владимирович	Росляков В.В.	Росляков	Валерий	Владимирович	140925	\N	\N	1971-09-01	\N	1	\N	\N	\N	users_photo\\2834_Roslyakov.jpg	2834_Roslyakov	1	4	t	276	\N	\N	\N	f	f	2834_Roslyakov@samspace.ru
Сомов Андрей Николаевич	Сомов А.Н.	Сомов	Андрей	Николаевич	187178	\N	\N	2003-10-15	\N	37	\N	\N	\N	users_photo\\2834_Somov.jpg	2834_Somov	1	4	t	277	\N	\N	\N	f	f	2834_Somov@samspace.ru
Струев Игорь Юрьевич	Струев И.Ю.	Струев	Игорь	Юрьевич	160539	\N	\N	1986-09-29	\N	1	\N	\N	\N	users_photo\\2834_Struev.jpg	2834_Struev	1	4	t	278	\N	\N	\N	f	f	2834_Struev@samspace.ru
Струев Максим Юрьевич	Струев М.Ю.	Струев	Максим	Юрьевич	158638	\N	\N	1982-07-29	\N	18	\N	\N	\N	users_photo\\2834_struevm.jpg	2834_struevm	1	4	t	279	\N	\N	\N	f	f	struevm@samspace.ru
Телегин Михаил Федорович	Телегин М.Ф.	Телегин	Михаил	Федорович	169344	\N	\N	1985-01-02	\N	2	\N	\N	\N	users_photo\\2834_teleginm.jpg	2834_teleginm	1	4	t	280	\N	\N	\N	f	f	teleginm@samspace.ru
Толокнов Артем Геннадьевич	Толокнов А.Г.	Толокнов	Артем	Геннадьевич	204630	\N	\N	1974-03-07	\N	1	\N	\N	\N	users_photo\\2834_toloknovar.jpg	2834_toloknovar	1	4	t	281	\N	\N	\N	f	f	toloknovar@samspace.ru
Туев Виктор Александрович	Туев В.А.	Туев	Виктор	Александрович	169971	\N	\N	1987-06-08	\N	16	\N	\N	\N	\N	\N	1	4	t	282	\N	\N	\N	f	f	\N
Туев Евгений Александрович	Туев Е.А.	Туев	Евгений	Александрович	169573	\N	\N	1988-08-17	\N	16	\N	\N	\N	\N	\N	1	4	t	283	\N	\N	\N	f	f	\N
Тюкин Андрей Брониславович	Тюкин А.Б.	Тюкин	Андрей	Брониславович	155011	\N	\N	1984-12-24	\N	17	\N	\N	\N	users_photo\\2834_tjukina.jpg	2834_tjukina	1	4	t	284	\N	\N	\N	f	f	tjukina@samspace.ru
Филатов Павел Алексеевич	Филатов П.А.	Филатов	Павел	Алексеевич	176852	\N	\N	1963-03-07	\N	43	\N	\N	\N	\N	\N	1	4	t	285	\N	\N	\N	f	f	\N
Хималовский Павел Сергеевич	Хималовский П.С.	Хималовский	Павел	Сергеевич	175064	\N	\N	1990-10-25	\N	16	\N	\N	\N	users_photo\\2834_Himalovskiy.jpg	2834_Himalovskiy	1	4	t	286	\N	\N	\N	f	f	2834_Himalovskiy@samspace.ru
Чернявская Екатерина Викторовна	Чернявская Е.В.	Чернявская	Екатерина	Викторовна	164658	\N	\N	1984-06-16	\N	23	\N	\N	\N	users_photo\\2834_chernyavskaya.jpg	2834_chernyavskaya	2	4	t	287	\N	\N	\N	f	f	chernyavskaya@samspace.ru
Юсупов Рамиль Исмагилович	Юсупов Р.И.	Юсупов	Рамиль	Исмагилович	186186	\N	\N	1981-05-15	\N	39	\N	\N	\N	users_photo\\2834_Usupov.jpg	2834_Usupov	1	4	t	288	\N	\N	\N	f	f	Usupov.RI@samspace.ru
Ямсков Владимир Владимирович	Ямсков В.В.	Ямсков	Владимир	Владимирович	161481	\N	\N	1988-06-02	\N	23	\N	\N	\N	users_photo\\2834_Yamskov.jpg	2834_Yamskov	1	4	t	289	\N	\N	\N	f	f	2834_Yamskov@samspace.ru
Васенева Юлия Александровна	Васенева Ю.А.	Васенева	Юлия	Александровна	176810	\N	\N	1986-05-23	\N	76	\N	\N	\N	users_photo\\Vaseneva.YA.jpg	Vaseneva.YA	2	5	t	290	\N	\N	\N	f	f	Vaseneva.YA@samspace.ru
Струева Елена Владимировна	Струева Е.В.	Струева	Елена	Владимировна	167523	\N	\N	1986-05-15	\N	23	\N	\N	\N	users_photo\\2837_Strueva.jpg	2837_Strueva	2	5	t	293	\N	\N	\N	f	f	2837_Strueva@samspace.ru
Баюшев Сергей Васильевич	Баюшев С.В.	Баюшев	Сергей	Васильевич	181801	\N	\N	1994-09-26	\N	34	\N	\N	\N	users_photo\\0608_baushev.jpg	0608_baushev	1	7	t	67	t	\N	t	f	f	0608_Baushev@samspace.ru
Воеводин Павел Сергеевич	Воеводин П.С.	Воеводин	Павел	Сергеевич	155055	\N	\N	1988-11-12	\N	53	\N	\N	\N	users_photo\\2832_voevodin.jpg	2832_voevodin	1	6	t	55	\N	\N	t	f	t	Voevodin.PS@samspace.ru
Автина Екатерина Владимировна	Автина Е.В.	Автина	Екатерина	Владимировна	186656	\N	\N	1984-12-14	\N	50	\N	\N	\N	users_photo\\2832_Avtina.jpg	2832_Avtina	2	2	t	137	\N	\N	\N	f	f	2832_Avtina@samspace.ru
Воеводин Алексей Сергеевич	Воеводин А.С.	Воеводин	Алексей	Сергеевич	150739	\N	\N	1980-06-10	\N	1	\N	\N	\N	users_photo\\2837_Voevodin.jpg	2837_voevodin	1	5	t	291	\N	\N	\N	f	f	2837_Voevodin@samspace.ru
Сидоров Иван Сергеевич	Сидоров И.С.	Сидоров	Иван	Сергеевич	158978	\N	\N	1983-02-16	\N	2	\N	\N	\N	users_photo\\sidorov.is.jpg	sidorov.is	1	5	t	292	\N	\N	\N	f	f	sidorov.is@samspace.ru
Сухарева Марина Анатольевна	Сухарева М.А.	Сухарева	Марина	Анатольевна	203777	\N	\N	1958-05-21	\N	23	\N	\N	\N	users_photo\\2832_suharevam.jpg	2832_suharevam	2	2	t	184	\N	\N	\N	f	f	suharevam@samspace.ru
Иванов Андрей Валерьевич	Иванов А.В.	Иванов	Андрей	Валерьевич	166846	\N	\N	1987-02-19	\N	1	\N	\N	\N	users_photo\\2833_Ivanov.jpg	2833_Ivanov	1	3	t	211	\N	\N	\N	f	f	Ivanov.AVa@samspace.ru
\.


--
-- Data for Name: WorkGroupEditors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."WorkGroupEditors" (id_department, id_employee, granted_by, granted_at) FROM stdin;
3	62	3	2026-10-28 12:28:23.344436+04
\.


--
-- Data for Name: WorkGroupMembers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."WorkGroupMembers" (id_member, id_group, id_employee, sort_order, role, leader_sort) FROM stdin;
37	16	3	0	head	0
40	16	7	1	member	0
38	16	5	2	member	0
41	16	8	3	member	0
92	16	4	5	member	0
42	16	10	6	member	0
120	16	16	7	member	0
94	17	17	0	head	0
33	15	1	1	head	0
34	15	2	2	deputy	1
39	16	15	8	member	0
91	16	48	9	member	0
45	26	108	1	head	0
93	16	291	10	member	0
118	16	6	11	member	0
48	26	121	4	member	0
49	26	135	5	member	0
50	27	57	1	head	0
51	27	58	2	deputy	1
52	27	56	3	deputy	2
53	23	63	1	head	0
54	23	62	2	deputy	1
55	25	220	1	head	0
56	24	236	1	head	0
57	24	237	2	member	0
58	24	241	3	member	0
59	24	226	4	member	0
61	25	222	2	member	0
62	25	227	3	member	0
63	25	224	4	member	0
64	25	239	5	member	0
65	25	240	6	member	0
67	21	65	1	head	0
68	21	66	2	deputy	1
69	21	64	3	deputy	2
70	22	71	1	head	0
71	22	260	2	member	0
72	22	259	3	member	0
73	22	257	4	member	0
74	22	252	5	member	0
119	16	13	12	member	0
76	22	278	6	member	0
77	20	68	1	head	0
78	20	272	2	member	0
79	22	271	7	member	0
80	20	276	3	member	0
81	20	281	4	member	0
82	20	274	5	member	0
83	22	264	8	member	0
84	20	253	6	member	0
121	16	12	13	member	0
122	16	45	14	member	0
101	19	46	1	head	0
102	19	43	2	member	0
103	19	42	3	member	0
105	19	41	5	member	0
106	19	50	6	member	0
107	19	39	7	member	0
108	19	36	8	member	0
109	19	35	9	member	0
110	19	34	10	member	0
111	19	31	11	member	0
112	19	33	12	member	0
113	19	30	13	member	0
114	19	29	14	member	0
115	28	59	1	head	0
123	16	9	15	member	0
117	31	197	1	head	0
43	16	11	16	member	0
125	19	37	15	member	0
126	19	38	16	member	0
127	19	40	17	member	0
128	19	44	18	member	0
23	14	51	0	head	0
130	19	47	20	member	0
104	19	49	4	member	0
66	25	243	7	member	0
60	24	215	5	member	0
30	14	53	1	deputy	1
47	26	89	3	member	0
29	14	67	2	member	0
46	26	86	2	member	0
28	14	52	3	member	0
44	14	79	4	member	0
98	17	19	1	member	0
116	28	60	2	deputy	1
100	17	18	2	member	0
131	17	20	3	member	0
95	17	23	4	member	0
97	17	21	5	member	0
85	18	25	0	head	0
86	18	27	1	member	0
87	18	26	2	member	0
89	18	28	3	member	0
90	18	293	4	member	0
88	18	290	5	member	0
99	17	22	6	member	0
96	17	24	7	member	0
35	15	32	3	deputy	2
140	23	211	3	member	0
124	16	292	4	member	0
\.


--
-- Data for Name: WorkGroupSubstitutes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."WorkGroupSubstitutes" (id_pair, substitutes_for_member_id, id_group, id_employee, sort_order) FROM stdin;
3	23	14	53	0
6	30	14	57	0
7	34	15	17	0
8	34	15	25	0
10	33	15	17	0
11	37	16	7	0
12	37	16	5	0
13	33	15	2	0
14	85	18	27	0
15	85	18	26	0
16	94	17	19	0
17	87	18	28	0
\.


--
-- Data for Name: WorkGroups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."WorkGroups" (id_group, id_department, parent_group_id, group_name, sort_order, is_active, created_by, created_at) FROM stdin;
14	7	\N	Управление	0	t	3	2026-08-11 10:52:52.916385+04
15	5	\N	Управление	0	t	1	2026-08-11 14:42:16.139027+04
16	5	15	Лаборатория специальных испытаний	0	t	1	2026-08-12 10:57:59.166504+04
17	5	15	Лаборатория электрических испытаний	0	t	1	2026-08-13 15:43:01.268996+04
19	5	15	Сектор разработки комплексов автоматизации	0	t	1	2026-08-13 15:43:33.977244+04
21	4	\N	Управление	0	t	67	2026-08-13 15:45:21.44732+04
20	4	21	Лаборатория статических испытаний	0	t	1	2026-08-13 15:44:02.737062+04
22	4	21	Лаборатория динамических испытаний	0	t	67	2026-08-13 15:46:07.037082+04
23	3	\N	Управление	0	t	67	2026-08-13 15:46:27.009154+04
24	3	23	Лаборатория термовакуумных испытаний	0	t	67	2026-08-13 15:47:05.885571+04
25	3	23	Лаборатория климатических испытаний	0	t	67	2026-08-13 15:48:05.739558+04
27	1	\N	Управление	0	t	67	2026-08-13 15:51:27.135381+04
26	1	27	Планово-экономическое бюро	0	t	67	2026-08-13 15:51:16.620822+04
28	2	\N	Управление	0	t	67	2026-08-13 15:52:08.98142+04
29	2	28	Участок механообработки	0	t	67	2026-08-13 15:52:26.252014+04
30	2	28	Конструкторское бюро	0	t	67	2026-08-14 09:01:53.579412+04
31	2	28	Лаборатория макетирования	0	t	67	2026-08-14 09:02:38.225264+04
18	5	15	Бюро по подготовке производства	0	t	1	2026-08-13 15:43:16.158284+04
\.


--
-- Data for Name: vacation_jobtitles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vacation_jobtitles (id_jobtitle, title_name, vacation_days) FROM stdin;
1	Ведущий инженер по испытаниям	28
2	Ведущий инженер-конструктор	33
3	Ведущий инженер-программист	33
4	Ведущий системный аналитик	33
5	Зам. начальника отдела	33
6	Инженер по испытаниям 1 кат.	28
7	Инженер по испытаниям 2 кат.	28
8	Инженер по подготовке пр-ва 1 кат.	33
9	Инженер- электроник	33
10	Инженер-конструктор 	33
11	Инженер-конструктор 1 кат.	33
12	Инженер-конструктор 2 кат.	33
13	Инженер-программист 	33
14	Инженер-программист 1 кат.	33
15	Инженер-технолог 2 кат.	33
16	Испытатель АП и ЧЭ 6 разряда	28
17	Начальник бюро	33
18	Начальник группы	33
19	Начальник лаборатории	33
20	Начальник отдела	33
21	Начальник сектора	33
22	Ведущий инженер-технолог	33
23	Инженер-технолог 1 кат.	33
25	Инженер- электроник 3 кат.	33
26	Инженер- электроник 2 кат.	33
27	Инженер- электроник 1 кат.	33
28	Ведущий инженер- электроник	33
24	Инженер-программист 3 кат.	33
29	Инженер-программист 2 кат.	33
30	Инженер-технолог 3 кат.	33
31	Инженер-конструктор 3 кат.	33
32	Техник-программист	33
33	Зам. по нехуй делать	28
34	Ведущий технический специалист	33
35	Заместитель начальника ИЦ	33
37	Инженер-технолог	33
38	Инженер по испытаниям	28
39	Ведущий инженер	33
40	Слесарь механосборочных работ	28
41	Токарь	28
42	Контролер деталей и приборов	28
43	Слесарь-ремонтник	28
44	Инженер первой категории	33
45	Экономист первой категории	33
46	Фрезеровщик	28
47	Сторож	28
48	Модельщик аэрогидродинамических моделей из металла	28
49	Инженер по нормированию труда первой категории	33
50	Секретарь-машинистка	28
51	Старший кладовщик	28
52	Начальник участка первой группы	33
53	Заместитель начальника экспериментального производства	33
54	Монтажник радиоэлектронной аппаратуры и приборов	28
55	Диспетчер	33
56	Оператор станков с программным управлением	28
57	Старший диспетчер	33
58	Слесарь-испытатель	28
59	Заместитель главного инженера-начальник ИЦ	33
60	Секретарь-стенографистка	28
61	Контрольный мастер участка первой группы	33
62	Техник-технолог	33
63	Инженер по нормированию труда второй категории	33
64	Инженер по качеству первой категории	33
65	Начальник центра	33
66	Слесарь-сборщик радиоэлектронной аппаратуры и приборов	28
67	Начальник производства (экспериментального)	33
68	Кладовщик инструментальной кладовой	28
69	Ведущий инженер по наладке и испытаниям	33
70	Шлифовщик (механическая обработка металлов и других материалов)	28
71	Электросварщик ручной сварки	28
72	Инженер по подготовке производства	33
73	Наладчик технологического оборудования	28
74	Инженер по ремонту	33
75	Электромонтер по ремонту и обслуживанию электрооборудования	28
76	Инженер по подготовке производства второй категории	33
77	Ведущий специалист	33
\.


--
-- Name: Departments_id_department_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Departments_id_department_seq"', 11, true);


--
-- Name: Users_id_employee_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Users_id_employee_seq"', 531, true);


--
-- Name: WorkGroupMembers_id_member_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."WorkGroupMembers_id_member_seq"', 150, true);


--
-- Name: WorkGroupSubstitutes_id_pair_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."WorkGroupSubstitutes_id_pair_seq"', 19, true);


--
-- Name: WorkGroups_id_group_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."WorkGroups_id_group_seq"', 39, true);


--
-- Name: vacation_jobtitles_id_jobtitle_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vacation_jobtitles_id_jobtitle_seq', 77, true);


--
-- Name: Departments Departments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Departments"
    ADD CONSTRAINT "Departments_pkey" PRIMARY KEY (id_department);


--
-- Name: Users Users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Users"
    ADD CONSTRAINT "Users_pkey" PRIMARY KEY (id_employee);


--
-- Name: WorkGroupEditors WorkGroupEditors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupEditors"
    ADD CONSTRAINT "WorkGroupEditors_pkey" PRIMARY KEY (id_department, id_employee);


--
-- Name: WorkGroupMembers WorkGroupMembers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers"
    ADD CONSTRAINT "WorkGroupMembers_pkey" PRIMARY KEY (id_member);


--
-- Name: WorkGroupSubstitutes WorkGroupSubstitutes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupSubstitutes"
    ADD CONSTRAINT "WorkGroupSubstitutes_pkey" PRIMARY KEY (id_pair);


--
-- Name: WorkGroups WorkGroups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroups"
    ADD CONSTRAINT "WorkGroups_pkey" PRIMARY KEY (id_group);


--
-- Name: WorkGroupMembers uq_wgm_group_employee; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers"
    ADD CONSTRAINT uq_wgm_group_employee UNIQUE (id_group, id_employee);


--
-- Name: vacation_jobtitles vacation_jobtitles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vacation_jobtitles
    ADD CONSTRAINT vacation_jobtitles_pkey PRIMARY KEY (id_jobtitle);


--
-- Name: WorkGroupMembers wgm_uniq_group_emp; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers"
    ADD CONSTRAINT wgm_uniq_group_emp UNIQUE (id_group, id_employee);


--
-- Name: WorkGroupEditors_employee_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "WorkGroupEditors_employee_idx" ON public."WorkGroupEditors" USING btree (id_employee);


--
-- Name: idx_wgs_for_member; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wgs_for_member ON public."WorkGroupSubstitutes" USING btree (substitutes_for_member_id);


--
-- Name: idx_wgs_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wgs_sort ON public."WorkGroupSubstitutes" USING btree (substitutes_for_member_id, sort_order);


--
-- Name: ix_wg_department; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_wg_department ON public."WorkGroups" USING btree (id_department);


--
-- Name: ix_wg_parent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_wg_parent ON public."WorkGroups" USING btree (parent_group_id);


--
-- Name: ix_wgm_employee; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_wgm_employee ON public."WorkGroupMembers" USING btree (id_employee);


--
-- Name: ix_wgm_group; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_wgm_group ON public."WorkGroupMembers" USING btree (id_group);


--
-- Name: uq_users_first_head_per_dept; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_users_first_head_per_dept ON public."Users" USING btree (id_department) WHERE (is_first_head AND (id_department IS NOT NULL));


--
-- Name: uq_users_lower_username; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_users_lower_username ON public."Users" USING btree (lower((user_name)::text)) WHERE (user_name IS NOT NULL);


--
-- Name: uq_wgm_one_head; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_wgm_one_head ON public."WorkGroupMembers" USING btree (id_group) WHERE ((role)::text = 'head'::text);


--
-- Name: uq_wgs_pair; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_wgs_pair ON public."WorkGroupSubstitutes" USING btree (id_group, id_employee, substitutes_for_member_id);


--
-- Name: WorkGroupEditors WorkGroupEditors_granted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupEditors"
    ADD CONSTRAINT "WorkGroupEditors_granted_by_fkey" FOREIGN KEY (granted_by) REFERENCES public."Users"(id_employee) ON DELETE SET NULL;


--
-- Name: WorkGroupEditors WorkGroupEditors_id_department_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupEditors"
    ADD CONSTRAINT "WorkGroupEditors_id_department_fkey" FOREIGN KEY (id_department) REFERENCES public."Departments"(id_department) ON DELETE CASCADE;


--
-- Name: WorkGroupEditors WorkGroupEditors_id_employee_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupEditors"
    ADD CONSTRAINT "WorkGroupEditors_id_employee_fkey" FOREIGN KEY (id_employee) REFERENCES public."Users"(id_employee) ON DELETE CASCADE;


--
-- Name: WorkGroupMembers WorkGroupMembers_id_employee_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers"
    ADD CONSTRAINT "WorkGroupMembers_id_employee_fkey" FOREIGN KEY (id_employee) REFERENCES public."Users"(id_employee) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: WorkGroupMembers WorkGroupMembers_id_group_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupMembers"
    ADD CONSTRAINT "WorkGroupMembers_id_group_fkey" FOREIGN KEY (id_group) REFERENCES public."WorkGroups"(id_group) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: WorkGroupSubstitutes WorkGroupSubstitutes_id_employee_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupSubstitutes"
    ADD CONSTRAINT "WorkGroupSubstitutes_id_employee_fkey" FOREIGN KEY (id_employee) REFERENCES public."Users"(id_employee) ON DELETE CASCADE;


--
-- Name: WorkGroupSubstitutes WorkGroupSubstitutes_id_group_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupSubstitutes"
    ADD CONSTRAINT "WorkGroupSubstitutes_id_group_fkey" FOREIGN KEY (id_group) REFERENCES public."WorkGroups"(id_group) ON DELETE CASCADE;


--
-- Name: WorkGroupSubstitutes WorkGroupSubstitutes_substitutes_for_member_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroupSubstitutes"
    ADD CONSTRAINT "WorkGroupSubstitutes_substitutes_for_member_id_fkey" FOREIGN KEY (substitutes_for_member_id) REFERENCES public."WorkGroupMembers"(id_member) ON DELETE CASCADE;


--
-- Name: WorkGroups WorkGroups_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroups"
    ADD CONSTRAINT "WorkGroups_created_by_fkey" FOREIGN KEY (created_by) REFERENCES public."Users"(id_employee) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: WorkGroups WorkGroups_id_department_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroups"
    ADD CONSTRAINT "WorkGroups_id_department_fkey" FOREIGN KEY (id_department) REFERENCES public."Departments"(id_department);


--
-- Name: WorkGroups WorkGroups_parent_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."WorkGroups"
    ADD CONSTRAINT "WorkGroups_parent_group_id_fkey" FOREIGN KEY (parent_group_id) REFERENCES public."WorkGroups"(id_group) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--


