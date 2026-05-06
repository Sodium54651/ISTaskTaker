--
-- PostgreSQL database dump
--

\restrict jquMv5rLJQBWVcPXTN87nuG1yB70aV31rtDZfuVWb9dKojEtlnf73a3b2ANqeJg

-- Dumped from database version 17.6
-- Dumped by pg_dump version 18.0

-- Started on 2026-05-06 22:22:31

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 243 (class 1255 OID 17059)
-- Name: fn_auto_status_work(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_auto_status_work() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE zakazi 
    SET id_status = (SELECT id_status FROM status WHERE name = 'В работе' LIMIT 1)
    WHERE id_zakaz = NEW.id_zakaz;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_auto_status_work() OWNER TO postgres;

--
-- TOC entry 242 (class 1255 OID 17057)
-- Name: fn_check_cost(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_check_cost() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.cost <= 0 THEN
        RAISE EXCEPTION 'Ты помоему перепутал, я про цену %', NEW.cost;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_check_cost() OWNER TO postgres;

--
-- TOC entry 239 (class 1255 OID 17041)
-- Name: sp_add_customer(character varying, character varying); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.sp_add_customer(IN p_name character varying, IN p_phone character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Создаем клиента и получаем его новый ID в переменную (автоматически через INSERT)
    INSERT INTO customer (name) VALUES (p_name);
    
    -- Добавляем телефон, используя только что созданного клиента
    -- currval вернет последний сгенерированный ID для таблицы customer
    INSERT INTO numbercustomer (id_customer, number) 
    VALUES (currval(pg_get_serial_sequence('customer','id_customer')), p_phone);
END;
$$;


ALTER PROCEDURE public.sp_add_customer(IN p_name character varying, IN p_phone character varying) OWNER TO postgres;

--
-- TOC entry 240 (class 1255 OID 17042)
-- Name: sp_close_zakaz(integer); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.sp_close_zakaz(IN p_zakaz_id integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE zakazi 
    SET id_status = 3, 
        close_date = CURRENT_TIMESTAMP 
    WHERE id_zakaz = p_zakaz_id;
END;
$$;


ALTER PROCEDURE public.sp_close_zakaz(IN p_zakaz_id integer) OWNER TO postgres;

--
-- TOC entry 241 (class 1255 OID 17043)
-- Name: sp_update_service_cost(integer, numeric); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.sp_update_service_cost(IN p_service_id integer, IN p_new_cost numeric)
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE service 
    SET cost = p_new_cost 
    WHERE id_service = p_service_id;
END;
$$;


ALTER PROCEDURE public.sp_update_service_cost(IN p_service_id integer, IN p_new_cost numeric) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 236 (class 1259 OID 16975)
-- Name: cheque; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cheque (
    id_cheque integer NOT NULL,
    id_service integer NOT NULL,
    id_zakaz integer NOT NULL,
    name character varying(50) NOT NULL,
    descipt text NOT NULL,
    count integer NOT NULL,
    cost numeric(10,2)
);


ALTER TABLE public.cheque OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16974)
-- Name: cheque_id_cheque_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cheque_id_cheque_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cheque_id_cheque_seq OWNER TO postgres;

--
-- TOC entry 5023 (class 0 OID 0)
-- Dependencies: 235
-- Name: cheque_id_cheque_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cheque_id_cheque_seq OWNED BY public.cheque.id_cheque;


--
-- TOC entry 228 (class 1259 OID 16905)
-- Name: customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer (
    id_customer integer NOT NULL,
    name character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.customer OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16904)
-- Name: customer_id_customer_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customer_id_customer_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customer_id_customer_seq OWNER TO postgres;

--
-- TOC entry 5026 (class 0 OID 0)
-- Dependencies: 227
-- Name: customer_id_customer_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customer_id_customer_seq OWNED BY public.customer.id_customer;


--
-- TOC entry 234 (class 1259 OID 16950)
-- Name: goal; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goal (
    id_goal integer NOT NULL,
    id_worker integer NOT NULL,
    id_status integer NOT NULL,
    id_zakaz integer NOT NULL,
    name character varying(100) NOT NULL,
    discript text,
    created_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    close_date timestamp without time zone
);


ALTER TABLE public.goal OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16949)
-- Name: goal_id_goal_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.goal_id_goal_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.goal_id_goal_seq OWNER TO postgres;

--
-- TOC entry 5029 (class 0 OID 0)
-- Dependencies: 233
-- Name: goal_id_goal_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.goal_id_goal_seq OWNED BY public.goal.id_goal;


--
-- TOC entry 230 (class 1259 OID 16913)
-- Name: numbercustomer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.numbercustomer (
    id_num_customer integer NOT NULL,
    id_customer integer NOT NULL,
    number character varying(20) NOT NULL,
    messenger character varying(50),
    email character varying(100),
    mail_index character varying(20)
);


ALTER TABLE public.numbercustomer OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16912)
-- Name: numbercustomer_id_num_customer_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.numbercustomer_id_num_customer_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.numbercustomer_id_num_customer_seq OWNER TO postgres;

--
-- TOC entry 5032 (class 0 OID 0)
-- Dependencies: 229
-- Name: numbercustomer_id_num_customer_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.numbercustomer_id_num_customer_seq OWNED BY public.numbercustomer.id_num_customer;


--
-- TOC entry 238 (class 1259 OID 17036)
-- Name: rem_zakazi; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.rem_zakazi AS
SELECT
    NULL::integer AS "ID",
    NULL::character varying(100) AS "Наименование",
    NULL::numeric AS "Стоимость",
    NULL::numeric AS "Нынешняя стоимость",
    NULL::bigint AS "Колличетсво не совпадений",
    NULL::timestamp without time zone AS "Дата основания";


ALTER VIEW public.rem_zakazi OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16862)
-- Name: role; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role (
    id_role integer NOT NULL,
    name character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.role OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16861)
-- Name: role_id_role_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.role_id_role_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.role_id_role_seq OWNER TO postgres;

--
-- TOC entry 5036 (class 0 OID 0)
-- Dependencies: 219
-- Name: role_id_role_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.role_id_role_seq OWNED BY public.role.id_role;


--
-- TOC entry 226 (class 1259 OID 16890)
-- Name: service; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service (
    id_service integer NOT NULL,
    id_type_service integer NOT NULL,
    name character varying(100) NOT NULL,
    discript text,
    cost numeric(10,2) NOT NULL,
    create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    close_date timestamp without time zone
);


ALTER TABLE public.service OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16889)
-- Name: service_id_service_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.service_id_service_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.service_id_service_seq OWNER TO postgres;

--
-- TOC entry 5039 (class 0 OID 0)
-- Dependencies: 225
-- Name: service_id_service_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.service_id_service_seq OWNED BY public.service.id_service;


--
-- TOC entry 218 (class 1259 OID 16854)
-- Name: status; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.status (
    id_status integer NOT NULL,
    name character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.status OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16853)
-- Name: status_id_status_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.status_id_status_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.status_id_status_seq OWNER TO postgres;

--
-- TOC entry 5042 (class 0 OID 0)
-- Dependencies: 217
-- Name: status_id_status_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.status_id_status_seq OWNED BY public.status.id_status;


--
-- TOC entry 224 (class 1259 OID 16883)
-- Name: type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.type (
    id_type_service integer NOT NULL,
    name character varying(100) NOT NULL
);


ALTER TABLE public.type OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16882)
-- Name: type_id_type_service_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.type_id_type_service_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.type_id_type_service_seq OWNER TO postgres;

--
-- TOC entry 5045 (class 0 OID 0)
-- Dependencies: 223
-- Name: type_id_type_service_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.type_id_type_service_seq OWNED BY public.type.id_type_service;


--
-- TOC entry 222 (class 1259 OID 16870)
-- Name: worker; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.worker (
    id_worker integer NOT NULL,
    id_role integer NOT NULL,
    fio character varying(150) NOT NULL,
    number character varying(20) NOT NULL,
    messenger character varying(50),
    email character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    login character varying(25) NOT NULL,
    pipwosk character varying(64) NOT NULL,
    nimisole character varying(32)
);


ALTER TABLE public.worker OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16869)
-- Name: worker_id_worker_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.worker_id_worker_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.worker_id_worker_seq OWNER TO postgres;

--
-- TOC entry 5048 (class 0 OID 0)
-- Dependencies: 221
-- Name: worker_id_worker_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.worker_id_worker_seq OWNED BY public.worker.id_worker;


--
-- TOC entry 232 (class 1259 OID 16925)
-- Name: zakazi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.zakazi (
    id_zakaz integer NOT NULL,
    id_customer integer NOT NULL,
    id_status integer NOT NULL,
    name character varying(100) NOT NULL,
    discript text,
    create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    close_date timestamp without time zone
);


ALTER TABLE public.zakazi OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 17031)
-- Name: workers_table; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.workers_table AS
 SELECT gg.id_goal AS "ID",
    gg.name AS "Наименование",
    gg.discript AS "Описание",
    st.name AS "Статус задания",
    w.fio AS "На сотруднике",
    cusco.name AS "Имя заказчика в системе"
   FROM ((((public.goal gg
     JOIN public.status st ON ((gg.id_status = st.id_status)))
     JOIN public.worker w ON ((w.id_worker = gg.id_worker)))
     JOIN public.zakazi z ON ((z.id_zakaz = gg.id_zakaz)))
     JOIN public.customer cusco ON ((z.id_customer = cusco.id_customer)));


ALTER VIEW public.workers_table OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16924)
-- Name: zakazi_id_zakaz_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.zakazi_id_zakaz_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.zakazi_id_zakaz_seq OWNER TO postgres;

--
-- TOC entry 5052 (class 0 OID 0)
-- Dependencies: 231
-- Name: zakazi_id_zakaz_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.zakazi_id_zakaz_seq OWNED BY public.zakazi.id_zakaz;


--
-- TOC entry 4816 (class 2604 OID 16978)
-- Name: cheque id_cheque; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cheque ALTER COLUMN id_cheque SET DEFAULT nextval('public.cheque_id_cheque_seq'::regclass);


--
-- TOC entry 4809 (class 2604 OID 16908)
-- Name: customer id_customer; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer ALTER COLUMN id_customer SET DEFAULT nextval('public.customer_id_customer_seq'::regclass);


--
-- TOC entry 4814 (class 2604 OID 16953)
-- Name: goal id_goal; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal ALTER COLUMN id_goal SET DEFAULT nextval('public.goal_id_goal_seq'::regclass);


--
-- TOC entry 4811 (class 2604 OID 16916)
-- Name: numbercustomer id_num_customer; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbercustomer ALTER COLUMN id_num_customer SET DEFAULT nextval('public.numbercustomer_id_num_customer_seq'::regclass);


--
-- TOC entry 4802 (class 2604 OID 16865)
-- Name: role id_role; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role ALTER COLUMN id_role SET DEFAULT nextval('public.role_id_role_seq'::regclass);


--
-- TOC entry 4807 (class 2604 OID 16893)
-- Name: service id_service; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service ALTER COLUMN id_service SET DEFAULT nextval('public.service_id_service_seq'::regclass);


--
-- TOC entry 4800 (class 2604 OID 16857)
-- Name: status id_status; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.status ALTER COLUMN id_status SET DEFAULT nextval('public.status_id_status_seq'::regclass);


--
-- TOC entry 4806 (class 2604 OID 16886)
-- Name: type id_type_service; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.type ALTER COLUMN id_type_service SET DEFAULT nextval('public.type_id_type_service_seq'::regclass);


--
-- TOC entry 4804 (class 2604 OID 16873)
-- Name: worker id_worker; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.worker ALTER COLUMN id_worker SET DEFAULT nextval('public.worker_id_worker_seq'::regclass);


--
-- TOC entry 4812 (class 2604 OID 16928)
-- Name: zakazi id_zakaz; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zakazi ALTER COLUMN id_zakaz SET DEFAULT nextval('public.zakazi_id_zakaz_seq'::regclass);


--
-- TOC entry 5015 (class 0 OID 16975)
-- Dependencies: 236
-- Data for Name: cheque; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cheque (id_cheque, id_service, id_zakaz, name, descipt, count, cost) FROM stdin;
1	2	3	Лендинг2	Дизайн главной страницы для сайтика	1	20000.00
2	1	1	Логотип	Разработка 1 варианта логотипа и 2 правок.	1	14000.00
3	2	2	Брендбук	Полный комплект фирменного стиля и правил использования.	1	30000.00
4	3	3	Лендинг	Дизайн главной страницы и адаптивной версии.	1	25000.00
\.


--
-- TOC entry 5007 (class 0 OID 16905)
-- Dependencies: 228
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer (id_customer, name, created_at) FROM stdin;
1	ООО «Атлас»	2026-04-29 19:01:13.940827
2	Кофейня «Лист»	2026-04-29 19:01:13.940827
3	Студия красоты «Aura»	2026-04-29 19:01:13.940827
4	ИП Новиков	2026-05-01 15:28:58.615917
5	ИП Кобанов	2026-05-01 15:32:15.996196
\.


--
-- TOC entry 5013 (class 0 OID 16950)
-- Dependencies: 234
-- Data for Name: goal; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.goal (id_goal, id_worker, id_status, id_zakaz, name, discript, created_date, close_date) FROM stdin;
1	2	1	1	Сбор референсов	Подобрать примеры логотипов и стилистики.	2026-04-29 19:01:13.940827	\N
2	2	2	2	Разработка макета брендбука	Собрать структуру документа и оформить основные страницы.	2026-04-29 19:01:13.940827	\N
3	3	3	3	Подготовка финального макета лендинга	Собрать финальный дизайн и передать в верстку.	2026-04-29 19:01:13.940827	2026-04-29 19:01:13.940827
4	1	1	1	Важная работа	Делать вид что работаешь и не палиться	2026-04-29 19:19:11.415489	\N
7	7	1	1	Сбор референсов2	Подобрать примеры логотипов и стилистики. для сайта http://	2026-05-01 13:17:04.845628	\N
9	7	1	2	Работать, работать	просто описание	2026-05-01 17:26:56.97556	\N
10	7	1	2	Работать, работать	просто описание	2026-05-01 17:28:33.854604	\N
11	7	1	2	Работать, работать	просто описание	2026-05-01 17:28:51.550336	\N
12	7	1	2	Работать, работать	просто описание	2026-05-01 17:28:52.914493	\N
13	7	1	2	Работать, работать	просто описание	2026-05-01 17:31:16.525774	\N
\.


--
-- TOC entry 5009 (class 0 OID 16913)
-- Dependencies: 230
-- Data for Name: numbercustomer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.numbercustomer (id_num_customer, id_customer, number, messenger, email, mail_index) FROM stdin;
1	1	+7 (901) 100-10-10	Telegram	atlas@company.ru	125001
2	2	+7 (901) 200-20-20	WhatsApp	list@coffee.ru	117105
3	3	+7 (901) 300-30-30	Telegram	aura@beauty.ru	190000
4	4	+7 (999) 000-11-22	\N	\N	\N
5	5	+128 (777) 130-31-32	\N	\N	\N
\.


--
-- TOC entry 4999 (class 0 OID 16862)
-- Dependencies: 220
-- Data for Name: role; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.role (id_role, name, created_at) FROM stdin;
1	Директор студии	2026-04-29 19:01:13.940827
2	Дизайнер	2026-04-29 19:01:13.940827
3	Менеджер по работе с клиентами	2026-04-29 19:01:13.940827
5	Joth Doe	2026-05-01 13:13:00.112882
6	Joth Doe	2026-05-01 13:14:53.290687
\.


--
-- TOC entry 5005 (class 0 OID 16890)
-- Dependencies: 226
-- Data for Name: service; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service (id_service, id_type_service, name, discript, cost, create_date, close_date) FROM stdin;
1	1	Разработка логотипа	Создание логотипа и базового фирменного стиля для компании.	1.99	2026-04-29 19:01:13.940827	\N
3	3	Дизайн лендинга	Создание современного дизайна одностраничного сайта.	1500.60	2026-04-29 19:01:13.940827	\N
2	1	Брендбук	Разработка правил использования логотипа, шрифтов и цветов.	160.10	2026-04-29 19:01:13.940827	\N
\.


--
-- TOC entry 4997 (class 0 OID 16854)
-- Dependencies: 218
-- Data for Name: status; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.status (id_status, name, created_at) FROM stdin;
1	Новый	2026-04-29 19:01:13.940827
2	В работе	2026-04-29 19:01:13.940827
3	Завершён	2026-04-29 19:01:13.940827
\.


--
-- TOC entry 5003 (class 0 OID 16883)
-- Dependencies: 224
-- Data for Name: type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.type (id_type_service, name) FROM stdin;
1	Айдентика
2	Полиграфия
3	UI/UX
\.


--
-- TOC entry 5001 (class 0 OID 16870)
-- Dependencies: 222
-- Data for Name: worker; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.worker (id_worker, id_role, fio, number, messenger, email, created_at, login, pipwosk, nimisole) FROM stdin;
1	1	Иванов Артём Сергеевич	+7 (900) 111-11-11	Telegram	artem.ivanov@design-studio.ru	2026-04-29 19:01:13.940827	IvanovASS	w#f3wf*7	\N
2	2	Петрова Мария Олеговна	+7 (900) 222-22-22	WhatsApp	maria.petrova@design-studio.ru	2026-04-29 19:01:13.940827	PertovaMOL	p4F0(wid	\N
3	3	Смирнов Илья Андреевич	+7 (900) 333-33-33	Telegram	ilya.smirnov@design-studio.ru	2026-04-29 19:01:13.940827	SmirnovIA	p4F0(w1d	\N
7	5	Не назначено	- --- -- --	mes	nikto	2026-05-01 13:16:08.514851			\N
221027	1	509214	10692	\N	\N	2026-05-06 01:41:34.38698	rae	263C347632C3E7B022145A447F083E4D3FA3024BFEBF0C65A325328FEE464DC0	4217EB8C632F9CA32552AA5C3ED6B92E
293520	1	Рахман Абдурахман Абдурахманович	45675432	\N	\N	2026-05-06 16:40:55.555564	admin	6CA763034638FE8322B0E3F3E27ADA79B04526579625095ED69485B9D1D02831	C6FA75E17E0A66910F3AD25501E85DA4
578803	2	Дулькаме Владимир Евгенивич	4567	\N	\N	2026-05-06 21:07:22.063457	new	848F9417BDF6FD70E64E67AA72BC953A5A8ED45B4C6CE06700E3AFE6BE15C033	894406A83DA3F280BE26167E5563EED8
\.


--
-- TOC entry 5011 (class 0 OID 16925)
-- Dependencies: 232
-- Data for Name: zakazi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.zakazi (id_zakaz, id_customer, id_status, name, discript, create_date, close_date) FROM stdin;
3	3	3	Дизайн лендинга для студии «Aura»	Нужно сделать чистый и стильный лендинг для записи клиентов.	2026-04-29 19:01:13.940827	\N
1	1	3	Логотип для компании «Атлас»	Нужно создать современный логотип в минималистичном стиле.	2026-04-29 19:01:13.940827	2026-05-01 15:37:59.466718
2	2	3	Брендбук для кофейни «Лист»	Нужен фирменный стиль для новой кофейни.	2026-04-29 19:01:13.940827	2026-05-03 14:11:15.05923
\.


--
-- TOC entry 5054 (class 0 OID 0)
-- Dependencies: 235
-- Name: cheque_id_cheque_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cheque_id_cheque_seq', 4, true);


--
-- TOC entry 5055 (class 0 OID 0)
-- Dependencies: 227
-- Name: customer_id_customer_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customer_id_customer_seq', 5, true);


--
-- TOC entry 5056 (class 0 OID 0)
-- Dependencies: 233
-- Name: goal_id_goal_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.goal_id_goal_seq', 13, true);


--
-- TOC entry 5057 (class 0 OID 0)
-- Dependencies: 229
-- Name: numbercustomer_id_num_customer_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.numbercustomer_id_num_customer_seq', 5, true);


--
-- TOC entry 5058 (class 0 OID 0)
-- Dependencies: 219
-- Name: role_id_role_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.role_id_role_seq', 6, true);


--
-- TOC entry 5059 (class 0 OID 0)
-- Dependencies: 225
-- Name: service_id_service_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.service_id_service_seq', 3, true);


--
-- TOC entry 5060 (class 0 OID 0)
-- Dependencies: 217
-- Name: status_id_status_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.status_id_status_seq', 3, true);


--
-- TOC entry 5061 (class 0 OID 0)
-- Dependencies: 223
-- Name: type_id_type_service_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.type_id_type_service_seq', 3, true);


--
-- TOC entry 5062 (class 0 OID 0)
-- Dependencies: 221
-- Name: worker_id_worker_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.worker_id_worker_seq', 7, true);


--
-- TOC entry 5063 (class 0 OID 0)
-- Dependencies: 231
-- Name: zakazi_id_zakaz_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.zakazi_id_zakaz_seq', 3, true);


--
-- TOC entry 4836 (class 2606 OID 16982)
-- Name: cheque cheque_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cheque
    ADD CONSTRAINT cheque_pkey PRIMARY KEY (id_cheque);


--
-- TOC entry 4828 (class 2606 OID 16911)
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (id_customer);


--
-- TOC entry 4834 (class 2606 OID 16958)
-- Name: goal goal_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal
    ADD CONSTRAINT goal_pkey PRIMARY KEY (id_goal);


--
-- TOC entry 4830 (class 2606 OID 16918)
-- Name: numbercustomer numbercustomer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbercustomer
    ADD CONSTRAINT numbercustomer_pkey PRIMARY KEY (id_num_customer);


--
-- TOC entry 4820 (class 2606 OID 16868)
-- Name: role role_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role
    ADD CONSTRAINT role_pkey PRIMARY KEY (id_role);


--
-- TOC entry 4826 (class 2606 OID 16898)
-- Name: service service_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_pkey PRIMARY KEY (id_service);


--
-- TOC entry 4818 (class 2606 OID 16860)
-- Name: status status_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.status
    ADD CONSTRAINT status_pkey PRIMARY KEY (id_status);


--
-- TOC entry 4824 (class 2606 OID 16888)
-- Name: type type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.type
    ADD CONSTRAINT type_pkey PRIMARY KEY (id_type_service);


--
-- TOC entry 4822 (class 2606 OID 16876)
-- Name: worker worker_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.worker
    ADD CONSTRAINT worker_pkey PRIMARY KEY (id_worker);


--
-- TOC entry 4832 (class 2606 OID 16933)
-- Name: zakazi zakazi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zakazi
    ADD CONSTRAINT zakazi_pkey PRIMARY KEY (id_zakaz);


--
-- TOC entry 4995 (class 2618 OID 17039)
-- Name: rem_zakazi _RETURN; Type: RULE; Schema: public; Owner: postgres
--

CREATE OR REPLACE VIEW public.rem_zakazi AS
 SELECT z.id_zakaz AS "ID",
    z.name AS "Наименование",
    sum(q.cost) AS "Стоимость",
    sum(sis.cost) AS "Нынешняя стоимость",
    countchi.cuc AS "Колличетсво не совпадений",
    z.create_date AS "Дата основания"
   FROM (((public.zakazi z
     JOIN public.cheque q ON ((z.id_zakaz = q.id_zakaz)))
     JOIN public.service sis ON ((sis.id_service = q.id_service)))
     JOIN ( SELECT sum(
                CASE
                    WHEN (servant.cost <> quq.cost) THEN 1
                    ELSE 0
                END) AS cuc,
            quq.id_zakaz
           FROM (public.cheque quq
             JOIN public.service servant ON ((servant.id_service = quq.id_service)))
          GROUP BY quq.id_zakaz) countchi ON ((countchi.id_zakaz = z.id_zakaz)))
  GROUP BY z.id_zakaz, countchi.cuc
  ORDER BY (sum(q.cost)) DESC;


--
-- TOC entry 4848 (class 2620 OID 17061)
-- Name: goal trg_auto_status; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auto_status AFTER INSERT ON public.goal FOR EACH ROW EXECUTE FUNCTION public.fn_auto_status_work();


--
-- TOC entry 4847 (class 2620 OID 17058)
-- Name: service trg_check_cost; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_check_cost BEFORE INSERT OR UPDATE ON public.service FOR EACH ROW EXECUTE FUNCTION public.fn_check_cost();


--
-- TOC entry 4845 (class 2606 OID 16983)
-- Name: cheque cheque_id_service_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cheque
    ADD CONSTRAINT cheque_id_service_fkey FOREIGN KEY (id_service) REFERENCES public.service(id_service);


--
-- TOC entry 4846 (class 2606 OID 16988)
-- Name: cheque cheque_id_zakaz_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cheque
    ADD CONSTRAINT cheque_id_zakaz_fkey FOREIGN KEY (id_zakaz) REFERENCES public.zakazi(id_zakaz);


--
-- TOC entry 4842 (class 2606 OID 16964)
-- Name: goal goal_id_status_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal
    ADD CONSTRAINT goal_id_status_fkey FOREIGN KEY (id_status) REFERENCES public.status(id_status);


--
-- TOC entry 4843 (class 2606 OID 16959)
-- Name: goal goal_id_worker_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal
    ADD CONSTRAINT goal_id_worker_fkey FOREIGN KEY (id_worker) REFERENCES public.worker(id_worker);


--
-- TOC entry 4844 (class 2606 OID 16969)
-- Name: goal goal_id_zakaz_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal
    ADD CONSTRAINT goal_id_zakaz_fkey FOREIGN KEY (id_zakaz) REFERENCES public.zakazi(id_zakaz);


--
-- TOC entry 4839 (class 2606 OID 16919)
-- Name: numbercustomer numbercustomer_id_customer_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbercustomer
    ADD CONSTRAINT numbercustomer_id_customer_fkey FOREIGN KEY (id_customer) REFERENCES public.customer(id_customer);


--
-- TOC entry 4838 (class 2606 OID 16899)
-- Name: service service_id_type_service_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_id_type_service_fkey FOREIGN KEY (id_type_service) REFERENCES public.type(id_type_service);


--
-- TOC entry 4837 (class 2606 OID 16877)
-- Name: worker worker_id_role_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.worker
    ADD CONSTRAINT worker_id_role_fkey FOREIGN KEY (id_role) REFERENCES public.role(id_role);


--
-- TOC entry 4840 (class 2606 OID 16939)
-- Name: zakazi zakazi_id_customer_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zakazi
    ADD CONSTRAINT zakazi_id_customer_fkey FOREIGN KEY (id_customer) REFERENCES public.customer(id_customer);


--
-- TOC entry 4841 (class 2606 OID 16944)
-- Name: zakazi zakazi_id_status_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zakazi
    ADD CONSTRAINT zakazi_id_status_fkey FOREIGN KEY (id_status) REFERENCES public.status(id_status);


--
-- TOC entry 5021 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT USAGE ON SCHEMA public TO r_worker;
GRANT USAGE ON SCHEMA public TO r_worker_lead;


--
-- TOC entry 5022 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE cheque; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.cheque TO r_admin;


--
-- TOC entry 5024 (class 0 OID 0)
-- Dependencies: 235
-- Name: SEQUENCE cheque_id_cheque_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.cheque_id_cheque_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.cheque_id_cheque_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.cheque_id_cheque_seq TO r_admin;


--
-- TOC entry 5025 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE customer; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.customer TO r_worker;
GRANT SELECT,INSERT,UPDATE ON TABLE public.customer TO r_worker_lead;
GRANT ALL ON TABLE public.customer TO r_admin;


--
-- TOC entry 5027 (class 0 OID 0)
-- Dependencies: 227
-- Name: SEQUENCE customer_id_customer_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.customer_id_customer_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.customer_id_customer_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.customer_id_customer_seq TO r_admin;


--
-- TOC entry 5028 (class 0 OID 0)
-- Dependencies: 234
-- Name: TABLE goal; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,INSERT,UPDATE ON TABLE public.goal TO r_worker;
GRANT SELECT,INSERT,UPDATE ON TABLE public.goal TO r_worker_lead;
GRANT ALL ON TABLE public.goal TO r_admin;


--
-- TOC entry 5030 (class 0 OID 0)
-- Dependencies: 233
-- Name: SEQUENCE goal_id_goal_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.goal_id_goal_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.goal_id_goal_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.goal_id_goal_seq TO r_admin;


--
-- TOC entry 5031 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE numbercustomer; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.numbercustomer TO r_worker;
GRANT SELECT,INSERT,UPDATE ON TABLE public.numbercustomer TO r_worker_lead;
GRANT ALL ON TABLE public.numbercustomer TO r_admin;


--
-- TOC entry 5033 (class 0 OID 0)
-- Dependencies: 229
-- Name: SEQUENCE numbercustomer_id_num_customer_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.numbercustomer_id_num_customer_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.numbercustomer_id_num_customer_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.numbercustomer_id_num_customer_seq TO r_admin;


--
-- TOC entry 5034 (class 0 OID 0)
-- Dependencies: 238
-- Name: TABLE rem_zakazi; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.rem_zakazi TO r_admin;


--
-- TOC entry 5035 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE role; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.role TO r_admin;


--
-- TOC entry 5037 (class 0 OID 0)
-- Dependencies: 219
-- Name: SEQUENCE role_id_role_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.role_id_role_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.role_id_role_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.role_id_role_seq TO r_admin;


--
-- TOC entry 5038 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE service; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.service TO r_worker;
GRANT SELECT ON TABLE public.service TO r_worker_lead;
GRANT ALL ON TABLE public.service TO r_admin;


--
-- TOC entry 5040 (class 0 OID 0)
-- Dependencies: 225
-- Name: SEQUENCE service_id_service_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.service_id_service_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.service_id_service_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.service_id_service_seq TO r_admin;


--
-- TOC entry 5041 (class 0 OID 0)
-- Dependencies: 218
-- Name: TABLE status; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.status TO r_worker;
GRANT SELECT ON TABLE public.status TO r_worker_lead;
GRANT ALL ON TABLE public.status TO r_admin;


--
-- TOC entry 5043 (class 0 OID 0)
-- Dependencies: 217
-- Name: SEQUENCE status_id_status_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.status_id_status_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.status_id_status_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.status_id_status_seq TO r_admin;


--
-- TOC entry 5044 (class 0 OID 0)
-- Dependencies: 224
-- Name: TABLE type; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.type TO r_worker;
GRANT SELECT ON TABLE public.type TO r_worker_lead;
GRANT ALL ON TABLE public.type TO r_admin;


--
-- TOC entry 5046 (class 0 OID 0)
-- Dependencies: 223
-- Name: SEQUENCE type_id_type_service_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.type_id_type_service_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.type_id_type_service_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.type_id_type_service_seq TO r_admin;


--
-- TOC entry 5047 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE worker; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.worker TO r_worker;
GRANT SELECT,INSERT,UPDATE ON TABLE public.worker TO r_worker_lead;
GRANT ALL ON TABLE public.worker TO r_admin;


--
-- TOC entry 5049 (class 0 OID 0)
-- Dependencies: 221
-- Name: SEQUENCE worker_id_worker_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.worker_id_worker_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.worker_id_worker_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.worker_id_worker_seq TO r_admin;


--
-- TOC entry 5050 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE zakazi; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.zakazi TO r_worker;
GRANT SELECT,INSERT,UPDATE ON TABLE public.zakazi TO r_worker_lead;
GRANT ALL ON TABLE public.zakazi TO r_admin;


--
-- TOC entry 5051 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE workers_table; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.workers_table TO r_admin;


--
-- TOC entry 5053 (class 0 OID 0)
-- Dependencies: 231
-- Name: SEQUENCE zakazi_id_zakaz_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.zakazi_id_zakaz_seq TO r_worker;
GRANT SELECT,USAGE ON SEQUENCE public.zakazi_id_zakaz_seq TO r_worker_lead;
GRANT ALL ON SEQUENCE public.zakazi_id_zakaz_seq TO r_admin;


-- Completed on 2026-05-06 22:22:32

--
-- PostgreSQL database dump complete
--

\unrestrict jquMv5rLJQBWVcPXTN87nuG1yB70aV31rtDZfuVWb9dKojEtlnf73a3b2ANqeJg

