--
-- PostgreSQL database dump
--

\restrict 4bp5na6ZBGZppgug0vDncaTrfOlWeztkAeOJagvOgebWfvoFM6PtgP8X0cO99iD

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-08 17:20:43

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

DROP DATABASE IF EXISTS "v.gubenko";
--
-- TOC entry 5291 (class 1262 OID 18433)
-- Name: v.gubenko; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "v.gubenko" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


\unrestrict 4bp5na6ZBGZppgug0vDncaTrfOlWeztkAeOJagvOgebWfvoFM6PtgP8X0cO99iD
\connect "v.gubenko"
\restrict 4bp5na6ZBGZppgug0vDncaTrfOlWeztkAeOJagvOgebWfvoFM6PtgP8X0cO99iD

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
-- TOC entry 2 (class 3079 OID 18434)
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- TOC entry 5292 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 19189)
-- Name: counselor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.counselor (
    counselor_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    shifts_worked integer DEFAULT 0 NOT NULL,
    phone character varying(20),
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_counselor_experience CHECK ((shifts_worked >= 0))
);


--
-- TOC entry 224 (class 1259 OID 19188)
-- Name: counselor_counselor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.counselor ALTER COLUMN counselor_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.counselor_counselor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 19205)
-- Name: event; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event (
    event_id integer NOT NULL,
    title character varying(100) NOT NULL,
    event_date date NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    event_type_id integer NOT NULL,
    venue_id integer NOT NULL,
    CONSTRAINT ck_event_time CHECK ((start_time < end_time))
);


--
-- TOC entry 231 (class 1259 OID 19244)
-- Name: event_assignment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_assignment (
    event_assignment_id integer NOT NULL,
    event_id integer NOT NULL,
    counselor_id integer NOT NULL,
    responsibility character varying(100) NOT NULL,
    assigned_at date DEFAULT CURRENT_DATE NOT NULL
);


--
-- TOC entry 230 (class 1259 OID 19243)
-- Name: event_assignment_event_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.event_assignment ALTER COLUMN event_assignment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.event_assignment_event_assignment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 19204)
-- Name: event_event_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.event ALTER COLUMN event_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.event_event_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 233 (class 1259 OID 19268)
-- Name: event_participation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_participation (
    event_participation_id integer NOT NULL,
    event_id integer NOT NULL,
    squad_id integer NOT NULL,
    score numeric(6,2),
    place integer,
    result_comment text,
    CONSTRAINT ck_participation_place CHECK (((place IS NULL) OR (place > 0))),
    CONSTRAINT ck_participation_score CHECK (((score IS NULL) OR (score >= (0)::numeric)))
);


--
-- TOC entry 232 (class 1259 OID 19267)
-- Name: event_participation_event_participation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.event_participation ALTER COLUMN event_participation_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.event_participation_event_participation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 19161)
-- Name: event_type; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_type (
    event_type_id integer NOT NULL,
    name character varying(80) NOT NULL,
    description text,
    is_competitive boolean DEFAULT false NOT NULL
);


--
-- TOC entry 220 (class 1259 OID 19160)
-- Name: event_type_event_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.event_type ALTER COLUMN event_type_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.event_type_event_type_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 229 (class 1259 OID 19229)
-- Name: squad; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.squad (
    squad_id integer NOT NULL,
    name character varying(50) NOT NULL,
    age_group character varying(30) NOT NULL,
    capacity integer NOT NULL,
    shift_number integer NOT NULL,
    CONSTRAINT ck_squad_capacity CHECK ((capacity > 0)),
    CONSTRAINT ck_squad_shift CHECK ((shift_number > 0))
);


--
-- TOC entry 228 (class 1259 OID 19228)
-- Name: squad_squad_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.squad ALTER COLUMN squad_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.squad_squad_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 19175)
-- Name: venue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.venue (
    venue_id integer NOT NULL,
    name character varying(100) NOT NULL,
    capacity integer NOT NULL,
    location_description text,
    CONSTRAINT ck_venue_capacity CHECK ((capacity > 0))
);


--
-- TOC entry 222 (class 1259 OID 19174)
-- Name: venue_venue_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.venue ALTER COLUMN venue_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.venue_venue_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5277 (class 0 OID 19189)
-- Dependencies: 225
-- Data for Name: counselor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.counselor (counselor_id, first_name, last_name, shifts_worked, phone, is_active) FROM stdin;
1	Анна	Иванова	1	\N	t
2	Мария	Петрова	3	\N	t
3	Екатерина	Соколова	5	\N	t
4	Ольга	Попова	4	\N	t
5	Дарья	Морозова	1	\N	t
6	Полина	Фёдорова	3	\N	t
7	София	Алексеева	2	\N	t
8	Алиса	Семёнова	1	\N	t
9	Виктория	Орлова	6	\N	t
10	Ксения	Павлова	2	\N	t
11	Анастасия	Борисова	4	\N	t
12	Алексей	Смирнов	2	\N	t
13	Дмитрий	Кузнецов	0	\N	t
14	Максим	Новиков	6	\N	t
15	Илья	Васильев	3	\N	t
\.


--
-- TOC entry 5279 (class 0 OID 19205)
-- Dependencies: 227
-- Data for Name: event; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.event (event_id, title, event_date, start_time, end_time, event_type_id, venue_id) FROM stdin;
1	Открытие смены	2026-06-01	18:00:00	19:30:00	7	1
2	Футбольный турнир	2026-06-02	10:00:00	12:00:00	1	3
3	Конкурс рисунков	2026-06-03	15:00:00	16:30:00	2	7
4	Вечер знакомств	2026-06-04	19:00:00	20:30:00	7	1
5	Интеллектуальная игра	2026-06-05	16:00:00	17:30:00	4	8
6	Танцевальный вечер	2026-06-06	20:00:00	22:00:00	5	6
7	Эстафета	2026-06-07	10:00:00	11:30:00	8	2
8	Концерт	2026-06-08	19:00:00	21:00:00	3	4
9	Квест	2026-06-09	15:00:00	17:00:00	6	1
10	Мастер-класс по фотографии	2026-06-10	14:00:00	15:30:00	9	7
11	Волейбольный турнир	2026-06-11	10:00:00	12:00:00	1	2
12	Тематический вечер	2026-06-12	19:00:00	20:30:00	7	4
13	Конкурс талантов	2026-06-13	18:00:00	20:00:00	2	4
14	Спортивная викторина	2026-06-14	16:00:00	17:00:00	4	8
15	Закрытие смены	2026-06-15	19:00:00	21:00:00	3	4
16	Спортивная эстафета для отрядов	2026-06-02	14:00:00	15:00:00	1	2
17	Вечерняя интеллектуальная игра	2026-06-05	18:30:00	19:30:00	4	9
\.


--
-- TOC entry 5283 (class 0 OID 19244)
-- Dependencies: 231
-- Data for Name: event_assignment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.event_assignment (event_assignment_id, event_id, counselor_id, responsibility, assigned_at) FROM stdin;
1	1	1	Общая организация	2026-12-08
2	1	2	Подготовка площадки	2026-12-08
3	2	3	Судейство	2026-12-08
4	2	4	Подготовка инвентаря	2026-12-08
5	3	5	Организация конкурса	2026-12-08
6	4	6	Проведение программы	2026-12-08
7	5	7	Подготовка вопросов	2026-12-08
8	6	8	Музыкальное сопровождение	2026-12-08
9	7	9	Организация эстафеты	2026-12-08
10	8	10	Подготовка концерта	2026-12-08
11	9	11	Разработка заданий	2026-12-08
12	10	12	Проведение мастер-класса	2026-12-08
13	11	13	Судейство	2026-12-08
14	12	14	Подготовка программы	2026-12-08
15	13	15	Организация конкурса	2026-12-08
16	14	14	Подготовка вопросов	2026-12-08
17	15	15	Организация закрытия смены	2026-12-08
\.


--
-- TOC entry 5285 (class 0 OID 19268)
-- Dependencies: 233
-- Data for Name: event_participation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.event_participation (event_participation_id, event_id, squad_id, score, place, result_comment) FROM stdin;
1	1	1	\N	\N	Участие в открытии смены
2	1	2	\N	\N	Участие в открытии смены
3	1	3	\N	\N	Участие в открытии смены
4	2	1	85.00	2	Второе место
5	2	2	92.00	1	Первое место
6	2	3	76.00	3	Третье место
7	5	1	78.00	3	Третье место
8	5	2	88.00	2	Второе место
9	5	3	95.00	1	Первое место
10	7	1	90.00	1	Первое место
11	7	2	82.00	2	Второе место
12	7	3	75.00	3	Третье место
13	9	1	80.00	2	Второе место
14	9	2	94.00	1	Первое место
15	9	3	73.00	3	Третье место
16	11	1	87.00	2	Второе место
17	11	2	79.00	3	Третье место
18	11	3	96.00	1	Первое место
\.


--
-- TOC entry 5273 (class 0 OID 19161)
-- Dependencies: 221
-- Data for Name: event_type; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.event_type (event_type_id, name, description, is_competitive) FROM stdin;
1	Спортивное соревнование	Состязания по футболу, волейболу и другим видам спорта	t
2	Творческий конкурс	Выступления, песни, танцы и поделки	t
3	Концерт	Музыкальная программа	f
4	Интеллектуальная игра	Вопросы на логику и эрудицию	t
5	Танцевальный вечер	Музыка и свободные танцы	f
6	Квест	Поиск ответов и выполнение заданий на разных площадках	t
7	Тематический вечер	Игры и выступления на выбранную тему	f
8	Эстафета	Командные задания на скорость и ловкость	t
9	Мастер-класс	Знакомство с новым навыком на практике	f
\.


--
-- TOC entry 5281 (class 0 OID 19229)
-- Dependencies: 229
-- Data for Name: squad; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.squad (squad_id, name, age_group, capacity, shift_number) FROM stdin;
1	Отряд 1	7–9 лет	25	1
2	Отряд 2	10–12 лет	25	1
3	Отряд 3	13–15 лет	20	1
4	Отряд 4	7–9 лет	25	2
5	Отряд 5	10–12 лет	25	2
6	Отряд 6	13–15 лет	20	2
7	Отряд 7	7–9 лет	25	3
8	Отряд 8	10–12 лет	25	3
9	Отряд 9	13–15 лет	20	3
\.


--
-- TOC entry 5275 (class 0 OID 19175)
-- Dependencies: 223
-- Data for Name: venue; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.venue (venue_id, name, capacity, location_description) FROM stdin;
1	Главная площадь	200	Перед административным корпусом
2	Спортивная площадка	80	Рядом с футбольным полем
3	Футбольное поле	60	В спортивной части лагеря
4	Концертный зал	150	В здании клуба
5	Столовая	120	На территории жилого комплекса
6	Танцевальный зал	100	На втором этаже клуба
7	Учебный корпус	50	Рядом с жилыми корпусами
8	Лесная поляна	70	В лесной зоне лагеря
9	Актовый зал	100	В административном корпусе
\.


--
-- TOC entry 5293 (class 0 OID 0)
-- Dependencies: 224
-- Name: counselor_counselor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.counselor_counselor_id_seq', 15, true);


--
-- TOC entry 5294 (class 0 OID 0)
-- Dependencies: 230
-- Name: event_assignment_event_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.event_assignment_event_assignment_id_seq', 17, true);


--
-- TOC entry 5295 (class 0 OID 0)
-- Dependencies: 226
-- Name: event_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.event_event_id_seq', 17, true);


--
-- TOC entry 5296 (class 0 OID 0)
-- Dependencies: 232
-- Name: event_participation_event_participation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.event_participation_event_participation_id_seq', 18, true);


--
-- TOC entry 5297 (class 0 OID 0)
-- Dependencies: 220
-- Name: event_type_event_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.event_type_event_type_id_seq', 9, true);


--
-- TOC entry 5298 (class 0 OID 0)
-- Dependencies: 228
-- Name: squad_squad_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.squad_squad_id_seq', 9, true);


--
-- TOC entry 5299 (class 0 OID 0)
-- Dependencies: 222
-- Name: venue_venue_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.venue_venue_id_seq', 9, true);


--
-- TOC entry 5098 (class 2606 OID 19293)
-- Name: event ex_event_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT ex_event_no_overlap EXCLUDE USING gist (venue_id WITH =, tsrange((event_date + start_time), (event_date + end_time), '[)'::text) WITH &&);


--
-- TOC entry 5094 (class 2606 OID 19201)
-- Name: counselor pk_counselor; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.counselor
    ADD CONSTRAINT pk_counselor PRIMARY KEY (counselor_id);


--
-- TOC entry 5102 (class 2606 OID 19217)
-- Name: event pk_event; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT pk_event PRIMARY KEY (event_id);


--
-- TOC entry 5110 (class 2606 OID 19254)
-- Name: event_assignment pk_event_assignment; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_assignment
    ADD CONSTRAINT pk_event_assignment PRIMARY KEY (event_assignment_id);


--
-- TOC entry 5116 (class 2606 OID 19279)
-- Name: event_participation pk_event_participation; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_participation
    ADD CONSTRAINT pk_event_participation PRIMARY KEY (event_participation_id);


--
-- TOC entry 5086 (class 2606 OID 19171)
-- Name: event_type pk_event_type; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_type
    ADD CONSTRAINT pk_event_type PRIMARY KEY (event_type_id);


--
-- TOC entry 5104 (class 2606 OID 19240)
-- Name: squad pk_squad; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squad
    ADD CONSTRAINT pk_squad PRIMARY KEY (squad_id);


--
-- TOC entry 5090 (class 2606 OID 19185)
-- Name: venue pk_venue; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.venue
    ADD CONSTRAINT pk_venue PRIMARY KEY (venue_id);


--
-- TOC entry 5096 (class 2606 OID 19203)
-- Name: counselor uq_counselor_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.counselor
    ADD CONSTRAINT uq_counselor_phone UNIQUE (phone);


--
-- TOC entry 5112 (class 2606 OID 19256)
-- Name: event_assignment uq_event_assignment; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_assignment
    ADD CONSTRAINT uq_event_assignment UNIQUE (event_id, counselor_id);


--
-- TOC entry 5118 (class 2606 OID 19281)
-- Name: event_participation uq_event_participation; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_participation
    ADD CONSTRAINT uq_event_participation UNIQUE (event_id, squad_id);


--
-- TOC entry 5088 (class 2606 OID 19173)
-- Name: event_type uq_event_type_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_type
    ADD CONSTRAINT uq_event_type_name UNIQUE (name);


--
-- TOC entry 5106 (class 2606 OID 19242)
-- Name: squad uq_squad_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squad
    ADD CONSTRAINT uq_squad_name UNIQUE (name);


--
-- TOC entry 5092 (class 2606 OID 19187)
-- Name: venue uq_venue_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.venue
    ADD CONSTRAINT uq_venue_name UNIQUE (name);


--
-- TOC entry 5107 (class 1259 OID 19297)
-- Name: ix_event_assignment_counselor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_assignment_counselor_id ON public.event_assignment USING btree (counselor_id);


--
-- TOC entry 5108 (class 1259 OID 19296)
-- Name: ix_event_assignment_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_assignment_event_id ON public.event_assignment USING btree (event_id);


--
-- TOC entry 5113 (class 1259 OID 19298)
-- Name: ix_event_participation_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_participation_event_id ON public.event_participation USING btree (event_id);


--
-- TOC entry 5114 (class 1259 OID 19299)
-- Name: ix_event_participation_squad_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_participation_squad_id ON public.event_participation USING btree (squad_id);


--
-- TOC entry 5099 (class 1259 OID 19294)
-- Name: ix_event_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_type_id ON public.event USING btree (event_type_id);


--
-- TOC entry 5100 (class 1259 OID 19295)
-- Name: ix_event_venue_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_event_venue_id ON public.event USING btree (venue_id);


--
-- TOC entry 5121 (class 2606 OID 19262)
-- Name: event_assignment fk_assignment_counselor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_assignment
    ADD CONSTRAINT fk_assignment_counselor FOREIGN KEY (counselor_id) REFERENCES public.counselor(counselor_id);


--
-- TOC entry 5122 (class 2606 OID 19257)
-- Name: event_assignment fk_assignment_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_assignment
    ADD CONSTRAINT fk_assignment_event FOREIGN KEY (event_id) REFERENCES public.event(event_id);


--
-- TOC entry 5119 (class 2606 OID 19218)
-- Name: event fk_event_type; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT fk_event_type FOREIGN KEY (event_type_id) REFERENCES public.event_type(event_type_id);


--
-- TOC entry 5120 (class 2606 OID 19223)
-- Name: event fk_event_venue; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT fk_event_venue FOREIGN KEY (venue_id) REFERENCES public.venue(venue_id);


--
-- TOC entry 5123 (class 2606 OID 19282)
-- Name: event_participation fk_participation_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_participation
    ADD CONSTRAINT fk_participation_event FOREIGN KEY (event_id) REFERENCES public.event(event_id);


--
-- TOC entry 5124 (class 2606 OID 19287)
-- Name: event_participation fk_participation_squad; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_participation
    ADD CONSTRAINT fk_participation_squad FOREIGN KEY (squad_id) REFERENCES public.squad(squad_id);


-- Completed on 2026-12-08 17:20:44

--
-- PostgreSQL database dump complete
--

\unrestrict 4bp5na6ZBGZppgug0vDncaTrfOlWeztkAeOJagvOgebWfvoFM6PtgP8X0cO99iD

