--
-- PostgreSQL database dump
--


-- Dumped from database version 17.7
-- Dumped by pg_dump version 17.7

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: branch_stocks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branch_stocks (
    id bigint NOT NULL,
    branch_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity bigint DEFAULT '0'::bigint NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT branch_stocks_nonnegative CHECK ((quantity >= 0))
);


--
-- Name: branch_stocks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.branch_stocks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: branch_stocks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.branch_stocks_id_seq OWNED BY public.branch_stocks.id;


--
-- Name: branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branches (
    id bigint NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(160) NOT NULL,
    address character varying(255),
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


--
-- Name: branches_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.branches_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.branches_id_seq OWNED BY public.branches.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration bigint NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration bigint NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    name character varying(160) NOT NULL,
    description character varying(255),
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id bigint NOT NULL,
    name character varying(160) NOT NULL,
    document character varying(40),
    email character varying(255),
    phone character varying(40),
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection character varying(255) NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id bigint NOT NULL,
    sale_id bigint NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    cuf character varying(128),
    reception_code character varying(128),
    message character varying(500),
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT invoices_valid_state CHECK ((((status)::text = ANY ((ARRAY['pending'::character varying, 'processing'::character varying, 'accepted'::character varying, 'rejected'::character varying])::text[])) AND (((status)::text <> 'accepted'::text) OR ((cuf IS NOT NULL) AND (reception_code IS NOT NULL)))))
);


--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    sku character varying(40) NOT NULL,
    name character varying(160) NOT NULL,
    description character varying(500),
    price_cents integer NOT NULL,
    minimum_stock integer DEFAULT 0 NOT NULL,
    stock bigint DEFAULT '0'::bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    category_id bigint,
    requires_serial boolean DEFAULT false NOT NULL,
    CONSTRAINT products_valid_values CHECK ((((price_cents >= 1) AND (price_cents <= 10000000)) AND ((minimum_stock >= 0) AND (minimum_stock <= 100000)) AND (stock >= 0)))
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receipts (
    id bigint NOT NULL,
    sale_id bigint NOT NULL,
    details json NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: receipts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.receipts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: receipts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.receipts_id_seq OWNED BY public.receipts.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    permissions json
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: sale_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_lines (
    id bigint NOT NULL,
    sale_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity integer NOT NULL,
    unit_price_cents integer NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    CONSTRAINT sale_lines_valid_values CHECK ((((quantity >= 1) AND (quantity <= 100000)) AND ((unit_price_cents >= 1) AND (unit_price_cents <= 10000000))))
);


--
-- Name: sale_lines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sale_lines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sale_lines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sale_lines_id_seq OWNED BY public.sale_lines.id;


--
-- Name: sales; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sales (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    customer character varying(160),
    total_cents bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    branch_id bigint,
    customer_id bigint,
    CONSTRAINT sales_valid_total CHECK ((total_cents > 0))
);


--
-- Name: sales_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sales_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sales_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sales_id_seq OWNED BY public.sales.id;


--
-- Name: serial_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.serial_units (
    id bigint NOT NULL,
    branch_id bigint NOT NULL,
    product_id bigint NOT NULL,
    stock_entry_id bigint NOT NULL,
    sale_line_id bigint,
    serial character varying(120) NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: serial_units_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.serial_units_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: serial_units_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.serial_units_id_seq OWNED BY public.serial_units.id;


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: stock_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_entries (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    user_id bigint NOT NULL,
    quantity integer NOT NULL,
    note character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint,
    branch_id bigint,
    CONSTRAINT stock_entries_valid_quantity CHECK (((quantity >= 1) AND (quantity <= 100000)))
);


--
-- Name: stock_entries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_entries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_entries_id_seq OWNED BY public.stock_entries.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    role_id bigint,
    deleted_at timestamp(0) without time zone,
    usuario_registro_id bigint,
    usuario_modificador_id bigint,
    usuario_eliminador_id bigint
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: branch_stocks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks ALTER COLUMN id SET DEFAULT nextval('public.branch_stocks_id_seq'::regclass);


--
-- Name: branches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches ALTER COLUMN id SET DEFAULT nextval('public.branches_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: receipts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts ALTER COLUMN id SET DEFAULT nextval('public.receipts_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: sale_lines id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines ALTER COLUMN id SET DEFAULT nextval('public.sale_lines_id_seq'::regclass);


--
-- Name: sales id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales ALTER COLUMN id SET DEFAULT nextval('public.sales_id_seq'::regclass);


--
-- Name: serial_units id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units ALTER COLUMN id SET DEFAULT nextval('public.serial_units_id_seq'::regclass);


--
-- Name: stock_entries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries ALTER COLUMN id SET DEFAULT nextval('public.stock_entries_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: branch_stocks branch_stocks_branch_id_product_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_branch_id_product_id_unique UNIQUE (branch_id, product_id);


--
-- Name: branch_stocks branch_stocks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_pkey PRIMARY KEY (id);


--
-- Name: branches branches_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_code_unique UNIQUE (code);


--
-- Name: branches branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: categories categories_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_unique UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: customers customers_document_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_document_unique UNIQUE (document);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: invoices invoices_cuf_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_cuf_unique UNIQUE (cuf);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_sale_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_sale_id_unique UNIQUE (sale_id);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_sku_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_unique UNIQUE (sku);


--
-- Name: receipts receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_pkey PRIMARY KEY (id);


--
-- Name: receipts receipts_sale_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_sale_id_unique UNIQUE (sale_id);


--
-- Name: roles roles_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_unique UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: sale_lines sale_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_pkey PRIMARY KEY (id);


--
-- Name: sale_lines sale_lines_sale_id_product_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_sale_id_product_id_unique UNIQUE (sale_id, product_id);


--
-- Name: sales sales_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_pkey PRIMARY KEY (id);


--
-- Name: serial_units serial_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_pkey PRIMARY KEY (id);


--
-- Name: serial_units serial_units_serial_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_serial_unique UNIQUE (serial);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: stock_entries stock_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_pkey PRIMARY KEY (id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- Name: failed_jobs_connection_queue_failed_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX failed_jobs_connection_queue_failed_at_index ON public.failed_jobs USING btree (connection, queue, failed_at);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: sale_lines_product_id_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sale_lines_product_id_id_index ON public.sale_lines USING btree (product_id, id);


--
-- Name: sales_branch_id_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sales_branch_id_id_index ON public.sales USING btree (branch_id, id);


--
-- Name: serial_units_branch_id_product_id_sale_line_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX serial_units_branch_id_product_id_sale_line_id_index ON public.serial_units USING btree (branch_id, product_id, sale_line_id);


--
-- Name: sessions_last_activity_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);


--
-- Name: sessions_user_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);


--
-- Name: stock_entries_branch_id_product_id_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_entries_branch_id_product_id_id_index ON public.stock_entries USING btree (branch_id, product_id, id);


--
-- Name: stock_entries_product_id_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_entries_product_id_id_index ON public.stock_entries USING btree (product_id, id);


--
-- Name: users_role_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_role_id_index ON public.users USING btree (role_id);


--
-- Name: branch_stocks branch_stocks_branch_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_branch_id_foreign FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON DELETE RESTRICT;


--
-- Name: branch_stocks branch_stocks_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: branch_stocks branch_stocks_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: branch_stocks branch_stocks_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: branch_stocks branch_stocks_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_stocks
    ADD CONSTRAINT branch_stocks_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: branches branches_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: branches branches_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: branches branches_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache_locks cache_locks_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache_locks cache_locks_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache_locks cache_locks_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache cache_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache cache_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cache cache_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: categories categories_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: categories categories_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: categories categories_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: customers customers_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: customers customers_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: customers customers_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: failed_jobs failed_jobs_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: failed_jobs failed_jobs_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: failed_jobs failed_jobs_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_sale_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_sale_id_foreign FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON DELETE RESTRICT;


--
-- Name: invoices invoices_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: job_batches job_batches_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: job_batches job_batches_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: job_batches job_batches_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: jobs jobs_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: jobs jobs_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: jobs jobs_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: migrations migrations_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: migrations migrations_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: migrations migrations_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: password_reset_tokens password_reset_tokens_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: password_reset_tokens password_reset_tokens_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: password_reset_tokens password_reset_tokens_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: products products_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_foreign FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE RESTRICT;


--
-- Name: products products_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: products products_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: products products_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: receipts receipts_sale_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_sale_id_foreign FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON DELETE RESTRICT;


--
-- Name: receipts receipts_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: receipts receipts_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: receipts receipts_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: roles roles_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: roles roles_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: roles roles_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sale_lines sale_lines_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: sale_lines sale_lines_sale_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_sale_id_foreign FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON DELETE RESTRICT;


--
-- Name: sale_lines sale_lines_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sale_lines sale_lines_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sale_lines sale_lines_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_lines
    ADD CONSTRAINT sale_lines_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sales sales_branch_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_branch_id_foreign FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON DELETE RESTRICT;


--
-- Name: sales sales_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE RESTRICT;


--
-- Name: sales sales_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: sales sales_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sales sales_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sales sales_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: serial_units serial_units_branch_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_branch_id_foreign FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON DELETE RESTRICT;


--
-- Name: serial_units serial_units_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: serial_units serial_units_sale_line_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_sale_line_id_foreign FOREIGN KEY (sale_line_id) REFERENCES public.sale_lines(id) ON DELETE RESTRICT;


--
-- Name: serial_units serial_units_stock_entry_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_stock_entry_id_foreign FOREIGN KEY (stock_entry_id) REFERENCES public.stock_entries(id) ON DELETE RESTRICT;


--
-- Name: serial_units serial_units_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: serial_units serial_units_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: serial_units serial_units_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.serial_units
    ADD CONSTRAINT serial_units_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: stock_entries stock_entries_branch_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_branch_id_foreign FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON DELETE RESTRICT;


--
-- Name: stock_entries stock_entries_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: stock_entries stock_entries_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: stock_entries stock_entries_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: stock_entries stock_entries_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: stock_entries stock_entries_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_entries
    ADD CONSTRAINT stock_entries_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: users users_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE RESTRICT;


--
-- Name: users users_usuario_eliminador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_usuario_eliminador_id_foreign FOREIGN KEY (usuario_eliminador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: users users_usuario_modificador_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_usuario_modificador_id_foreign FOREIGN KEY (usuario_modificador_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: users users_usuario_registro_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_usuario_registro_id_foreign FOREIGN KEY (usuario_registro_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

-- Estado inicial de las migraciones correspondientes a este DDL.
INSERT INTO public.migrations (migration, batch) VALUES
('0001_01_01_000000_create_users_table', 1),
('0001_01_01_000001_create_cache_table', 1),
('0001_01_01_000002_create_jobs_table', 1),
('2026_12_02_221723_add_roles_and_soft_deletes', 1),
('2026_12_02_223357_create_inventory_tables', 2),
('2026_12_03_002336_add_actor_audit_columns', 3),
('2026_12_03_002755_align_with_importadora_click_prd', 4);

SET search_path TO public;

INSERT INTO branches (code, name, created_at, updated_at)
VALUES ('PRINCIPAL', 'Sucursal Principal', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);
