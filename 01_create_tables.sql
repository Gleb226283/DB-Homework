-- Структура базы данных службы доставки еды
-- PostgreSQL
-- Все 16 таблиц, первичные и внешние ключи, ограничения и индекс.
-- Скрипт предназначен для запуска в пустой базе данных.

CREATE SCHEMA IF NOT EXISTS public;

-- 1. Создание таблиц и их локальных ограничений

CREATE TABLE public.единица_измерения (
	"код_ОКЕИ" varchar(3) NOT NULL,
	название_единицы varchar(100) NOT NULL,
	CONSTRAINT единица_измерения_pkey PRIMARY KEY ("код_ОКЕИ")
);

CREATE TABLE public.заказ (
	id_заказа int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	id_клиента int4 NOT NULL,
	id_ресторана int4 NOT NULL,
	"код_ОКАТО" varchar(20) NULL,
	дата_создания timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL,
	адрес_доставки varchar(255) NOT NULL,
	id_статуса int4 NOT NULL,
	id_типа_оплаты int4 NOT NULL,
	время_доставки_ожидаемое timestamp NULL,
	время_доставки_фактическое timestamp NULL,
	CONSTRAINT заказ_pkey PRIMARY KEY ("id_заказа")
);

CREATE TABLE public.история_статусов (
	id_истории int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	id_заказа int4 NOT NULL,
	id_статуса int4 NOT NULL,
	время_изменения timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL,
	CONSTRAINT история_статусов_pkey PRIMARY KEY ("id_истории")
);

CREATE TABLE public.история_цен (
	id_блюда int4 NOT NULL,
	дата_начала_действия timestamp NOT NULL,
	цена numeric(10, 2) NOT NULL,
	CONSTRAINT история_цен_pkey PRIMARY KEY ("id_блюда", "дата_начала_действия"),
	CONSTRAINT история_цен_цена_check CHECK (("цена" > (0)::numeric))
);

CREATE TABLE public.категория_блюда (
	id_категории int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_категории varchar(100) NOT NULL,
	CONSTRAINT категория_блюда_pkey PRIMARY KEY ("id_категории"),
	CONSTRAINT категория_блюда_название_катего_key UNIQUE ("название_категории")
);

CREATE TABLE public.клиент (
	id_клиента int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	фамилия varchar(100) NOT NULL,
	имя varchar(100) NOT NULL,
	телефон varchar(20) NOT NULL,
	email varchar(255) NULL,
	"код_ОКАТО" varchar(20) NULL,
	дата_регистрации timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL,
	CONSTRAINT клиент_email_key UNIQUE (email),
	CONSTRAINT клиент_pkey PRIMARY KEY ("id_клиента"),
	CONSTRAINT клиент_телефон_key UNIQUE ("телефон")
);

CREATE TABLE public.курьер (
	id_курьера int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	фамилия varchar(100) NOT NULL,
	имя varchar(100) NOT NULL,
	телефон varchar(20) NOT NULL,
	id_транспорта int4 NULL,
	"код_ОКАТО" varchar(20) NULL,
	статус varchar(50) NULL,
	рейтинг numeric(2, 1) NULL,
	CONSTRAINT курьер_pkey PRIMARY KEY ("id_курьера"),
	CONSTRAINT курьер_рейтинг_check CHECK ((("рейтинг" >= (0)::numeric) AND ("рейтинг" <= (5)::numeric))),
	CONSTRAINT курьер_телефон_key UNIQUE ("телефон")
);

CREATE TABLE public.меню (
	id_блюда int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	id_ресторана int4 NOT NULL,
	название_блюда varchar(150) NOT NULL,
	описание text NULL,
	цена numeric(10, 2) NOT NULL,
	вес_грамм numeric(10, 2) NULL,
	"код_ОКЕИ" varchar(3) NULL,
	id_категории int4 NULL,
	доступно bool DEFAULT true NOT NULL,
	CONSTRAINT меню_pkey PRIMARY KEY ("id_блюда"),
	CONSTRAINT меню_вес_грамм_check CHECK (("вес_грамм" > (0)::numeric)),
	CONSTRAINT меню_цена_check CHECK (("цена" > (0)::numeric))
);

CREATE TABLE public.назначение_курьера (
	id_назначения int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	id_заказа int4 NOT NULL,
	id_курьера int4 NOT NULL,
	время_назначения timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL,
	время_снятия timestamp NULL,
	CONSTRAINT chk_время_назначения CHECK ((("время_снятия" IS NULL) OR ("время_снятия" >= "время_назначения"))),
	CONSTRAINT назначение_курьера_pkey PRIMARY KEY ("id_назначения")
);

CREATE TABLE public.район_доставки (
	"код_ОКАТО" varchar(20) NOT NULL,
	название_района varchar(100) NOT NULL,
	id_родительского_района varchar(20) NULL,
	стоимость_доставки_базовая numeric(10, 2) DEFAULT 0 NOT NULL,
	CONSTRAINT chk_стоимость_доставки CHECK (("стоимость_доставки_базовая" >= (0)::numeric)),
	CONSTRAINT район_доставки_pkey PRIMARY KEY ("код_ОКАТО")
);

CREATE TABLE public.ресторан (
	id_ресторана int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_ресторана varchar(150) NOT NULL,
	адрес varchar(255) NOT NULL,
	телефон varchar(20) NOT NULL,
	id_типа_кухни int4 NOT NULL,
	"код_ОКАТО" varchar(20) NULL,
	время_работы_с time NULL,
	время_работы_по time NULL,
	рейтинг numeric(2, 1) NULL,
	CONSTRAINT ресторан_pkey PRIMARY KEY ("id_ресторана"),
	CONSTRAINT ресторан_рейтинг_check CHECK ((("рейтинг" >= (0)::numeric) AND ("рейтинг" <= (5)::numeric))),
	CONSTRAINT ресторан_телефон_key UNIQUE ("телефон")
);

CREATE TABLE public.состав_заказа (
	id_позиции int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	id_заказа int4 NOT NULL,
	id_блюда int4 NOT NULL,
	количество numeric(10, 2) NOT NULL,
	цена_на_момент_заказа numeric(10, 2) NOT NULL,
	CONSTRAINT состав_заказа_pkey PRIMARY KEY ("id_позиции"),
	CONSTRAINT состав_заказа_количество_check CHECK (("количество" > (0)::numeric)),
	CONSTRAINT состав_заказа_цена_на_момент_за_check CHECK (("цена_на_момент_заказа" > (0)::numeric))
);

CREATE TABLE public.статус_заказа (
	id_статуса int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_статуса varchar(100) NOT NULL,
	CONSTRAINT статус_заказа_pkey PRIMARY KEY ("id_статуса"),
	CONSTRAINT статус_заказа_название_статуса_key UNIQUE ("название_статуса")
);

CREATE TABLE public.тип_кухни (
	id_типа_кухни int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_типа_кухни varchar(100) NOT NULL,
	CONSTRAINT тип_кухни_pkey PRIMARY KEY ("id_типа_кухни"),
	CONSTRAINT тип_кухни_название_типа_кухни_key UNIQUE ("название_типа_кухни")
);

CREATE TABLE public.тип_оплаты (
	id_типа_оплаты int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_типа_оплаты varchar(100) NOT NULL,
	CONSTRAINT тип_оплаты_pkey PRIMARY KEY ("id_типа_оплаты"),
	CONSTRAINT тип_оплаты_название_типа_оплаты_key UNIQUE ("название_типа_оплаты")
);

CREATE TABLE public.тип_транспорта (
	id_транспорта int4 GENERATED ALWAYS AS IDENTITY( INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 START 1 CACHE 1 NO CYCLE) NOT NULL,
	название_транспорта varchar(100) NOT NULL,
	CONSTRAINT тип_транспорта_pkey PRIMARY KEY ("id_транспорта"),
	CONSTRAINT тип_транспорта_название_транспо_key UNIQUE ("название_транспорта")
);

-- 2. Создание внешних ключей

ALTER TABLE public.заказ
    ADD CONSTRAINT заказ_id_клиента_fkey FOREIGN KEY (id_клиента) REFERENCES public.клиент(id_клиента);

ALTER TABLE public.заказ
    ADD CONSTRAINT заказ_id_ресторана_fkey FOREIGN KEY (id_ресторана) REFERENCES public.ресторан(id_ресторана);

ALTER TABLE public.заказ
    ADD CONSTRAINT заказ_id_статуса_fkey FOREIGN KEY (id_статуса) REFERENCES public.статус_заказа(id_статуса);

ALTER TABLE public.заказ
    ADD CONSTRAINT заказ_id_типа_оплаты_fkey FOREIGN KEY (id_типа_оплаты) REFERENCES public.тип_оплаты(id_типа_оплаты);

ALTER TABLE public.заказ
    ADD CONSTRAINT "заказ_код_ОКАТО_fkey" FOREIGN KEY ("код_ОКАТО") REFERENCES public.район_доставки("код_ОКАТО");

ALTER TABLE public.история_статусов
    ADD CONSTRAINT история_статусов_id_заказа_fkey FOREIGN KEY (id_заказа) REFERENCES public.заказ(id_заказа);

ALTER TABLE public.история_статусов
    ADD CONSTRAINT история_статусов_id_статуса_fkey FOREIGN KEY (id_статуса) REFERENCES public.статус_заказа(id_статуса);

ALTER TABLE public.история_цен
    ADD CONSTRAINT история_цен_id_блюда_fkey FOREIGN KEY (id_блюда) REFERENCES public.меню(id_блюда);

ALTER TABLE public.клиент
    ADD CONSTRAINT "клиент_код_ОКАТО_fkey" FOREIGN KEY ("код_ОКАТО") REFERENCES public.район_доставки("код_ОКАТО");

ALTER TABLE public.курьер
    ADD CONSTRAINT курьер_id_транспорта_fkey FOREIGN KEY (id_транспорта) REFERENCES public.тип_транспорта(id_транспорта);

ALTER TABLE public.курьер
    ADD CONSTRAINT "курьер_код_ОКАТО_fkey" FOREIGN KEY ("код_ОКАТО") REFERENCES public.район_доставки("код_ОКАТО");

ALTER TABLE public.меню
    ADD CONSTRAINT меню_id_категории_fkey FOREIGN KEY (id_категории) REFERENCES public.категория_блюда(id_категории);

ALTER TABLE public.меню
    ADD CONSTRAINT меню_id_ресторана_fkey FOREIGN KEY (id_ресторана) REFERENCES public.ресторан(id_ресторана);

ALTER TABLE public.меню
    ADD CONSTRAINT "меню_код_ОКЕИ_fkey" FOREIGN KEY ("код_ОКЕИ") REFERENCES public.единица_измерения("код_ОКЕИ");

ALTER TABLE public.назначение_курьера
    ADD CONSTRAINT назначение_курьера_id_заказа_fkey FOREIGN KEY (id_заказа) REFERENCES public.заказ(id_заказа);

ALTER TABLE public.назначение_курьера
    ADD CONSTRAINT назначение_курьера_id_курьера_fkey FOREIGN KEY (id_курьера) REFERENCES public.курьер(id_курьера);

ALTER TABLE public.район_доставки
    ADD CONSTRAINT fk_родительский_район FOREIGN KEY (id_родительского_района) REFERENCES public.район_доставки("код_ОКАТО");

ALTER TABLE public.ресторан
    ADD CONSTRAINT ресторан_id_типа_кухни_fkey FOREIGN KEY (id_типа_кухни) REFERENCES public.тип_кухни(id_типа_кухни);

ALTER TABLE public.ресторан
    ADD CONSTRAINT "ресторан_код_ОКАТО_fkey" FOREIGN KEY ("код_ОКАТО") REFERENCES public.район_доставки("код_ОКАТО");

ALTER TABLE public.состав_заказа
    ADD CONSTRAINT состав_заказа_id_блюда_fkey FOREIGN KEY (id_блюда) REFERENCES public.меню(id_блюда);

ALTER TABLE public.состав_заказа
    ADD CONSTRAINT состав_заказа_id_заказа_fkey FOREIGN KEY (id_заказа) REFERENCES public.заказ(id_заказа);

-- 3. Частичный уникальный индекс для активного назначения курьера

CREATE UNIQUE INDEX "uq_активное_назначение_заказа" ON public."назначение_курьера" USING btree ("id_заказа") WHERE ("время_снятия" IS NULL);
