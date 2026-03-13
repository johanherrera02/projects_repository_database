--
-- PostgreSQL database dump
--

\restrict aTzUtsDb1lqzHYpPXzbIdwCheijshOC9ZfPm7K4JCxfyAfo12I8cAcIBcJ5sjxm

-- Dumped from database version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)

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

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: update_modified_column(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_modified_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $_$
DECLARE
    col text;
    has_changed boolean;
BEGIN
    -- Recorre todas las columnas, excepto las de auditoría
    FOR col IN
        SELECT c.column_name
        FROM information_schema.columns c
        WHERE c.table_schema = TG_TABLE_SCHEMA
          AND c.table_name = TG_TABLE_NAME
          AND c.column_name NOT IN ('created_at', 'updated_at')
    LOOP
        -- Compara dinámicamente cada campo
        EXECUTE format('SELECT ($1).%I IS DISTINCT FROM ($2).%I', col, col)
        INTO has_changed
        USING NEW, OLD;

        -- Si algún campo cambia, actualiza updated_at
        IF has_changed THEN
            NEW.updated_at := CURRENT_TIMESTAMP;
            RETURN NEW;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$_$;


ALTER FUNCTION public.update_modified_column() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: document_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.document_types (
    id integer NOT NULL,
    code character varying(10) NOT NULL,
    description character varying(100) NOT NULL,
    active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);


ALTER TABLE public.document_types OWNER TO postgres;

--
-- Name: document_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.document_types_id_seq OWNER TO postgres;

--
-- Name: document_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_types_id_seq OWNED BY public.document_types.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    description text,
    active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: system_process_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_process_logs (
    id bigint NOT NULL,
    service_name character varying(150) NOT NULL,
    endpoint character varying(255),
    process_name character varying(150),
    user_id character varying(100),
    username character varying(150),
    http_method character varying(10),
    ip_address character varying(50),
    request_payload jsonb,
    response_payload jsonb,
    status character varying(20) NOT NULL,
    http_status integer,
    error_message text,
    stack_trace text,
    execution_time_ms bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.system_process_logs OWNER TO postgres;

--
-- Name: system_process_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_process_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_process_logs_id_seq OWNER TO postgres;

--
-- Name: system_process_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_process_logs_id_seq OWNED BY public.system_process_logs.id;


--
-- Name: user_account; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_account (
    id integer NOT NULL,
    user_id uuid NOT NULL,
    username character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    role_id integer NOT NULL,
    active boolean DEFAULT true,
    last_login timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);


ALTER TABLE public.user_account OWNER TO postgres;

--
-- Name: user_account_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_account_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_account_id_seq OWNER TO postgres;

--
-- Name: user_account_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_account_id_seq OWNED BY public.user_account.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    document_type_id integer NOT NULL,
    document_number character varying(30) NOT NULL,
    first_name character varying(100) NOT NULL,
    second_name character varying(100),
    last_name character varying(100) NOT NULL,
    second_last_name character varying(100),
    email character varying(150) NOT NULL,
    phone character varying(20),
    birth_date date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone,
    active boolean DEFAULT true
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: document_types id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_types ALTER COLUMN id SET DEFAULT nextval('public.document_types_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: system_process_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_process_logs ALTER COLUMN id SET DEFAULT nextval('public.system_process_logs_id_seq'::regclass);


--
-- Name: user_account id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_account ALTER COLUMN id SET DEFAULT nextval('public.user_account_id_seq'::regclass);


--
-- Data for Name: document_types; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_types (id, code, description, active, created_at, updated_at) FROM stdin;
1	CC	Cédula de ciudadanía	t	2025-11-10 19:26:26.453084	2025-11-10 19:26:26.453084
2	RC	Registro civil	t	2025-11-10 19:27:08.190325	2025-11-10 19:27:08.190325
3	TI	Tarjeta de identidad	t	2025-11-10 19:27:22.838504	2025-11-10 19:27:22.838504
4	TE	\tTarjeta de extranjería	t	2025-11-10 19:31:08.424362	\N
5	CE	\tCédula de extranjería	t	2025-11-10 19:32:23.287302	\N
8	PEP	Permiso especial de permanencia	t	2025-11-10 19:33:04.83929	\N
9	DIE	\tDocumento de identificación extranjero	t	2025-11-10 19:33:39.222545	\N
10	NUIP	NUIP	t	2025-11-10 19:33:51.542069	2025-11-10 19:35:43.995542
6	NIT	\tNúmero de identificación tributaria	t	2025-11-10 19:32:37.103977	\N
7	PP	Pasaporte	t	2025-11-10 19:32:49.738861	2025-11-10 19:43:52.839724
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, description, active, created_at, updated_at) FROM stdin;
1	USER	Usuario generico del aplicativo	\N	2025-11-10 20:19:23.088707	2025-11-10 20:19:29.713084
\.


--
-- Data for Name: system_process_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_process_logs (id, service_name, endpoint, process_name, user_id, username, http_method, ip_address, request_payload, response_payload, status, http_status, error_message, stack_trace, execution_time_ms, created_at) FROM stdin;
1	LoginController	/api-core-dev/v1/local/auth/login	login	\N	ANONYMOUS	POST	0:0:0:0:0:0:0:1	{"loginRequest": {"password": "Simple5613*", "username": "juanperez"}}	{"code": 200, "data": {"role": "USER", "type": "Bearer", "email": "juan.perez@email.com", "token": "eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqdWFucGVyZXoiLCJ1c2VySWQiOiJjZTA2YzJlZS1iZjVlLTRkZmYtYmRmYy01MWNkNmVjNzRlNzgiLCJpYXQiOjE3NzMyNzU1NjcsImV4cCI6MTc3MzI3NjQ2N30.-hPnW_q3VOjH5B8fwgTOTYSFhkAHYfQtnjUeq9nhHbipxiYMi2xq_SA6YHrZmvn9", "user_id": "ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78", "username": "juanperez", "last_name": "Perez", "first_name": "Juan"}, "message": "Inicio de sesión exitoso.", "success": true, "description": null}	SUCCESS	200	\N	\N	176	2026-03-11 19:32:47.656223
2	LoginController	/api-core-dev/v1/local/auth/login	login	\N	ANONYMOUS	POST	0:0:0:0:0:0:0:1	{"loginRequest": {"password": "Simple5613*", "username": "juanprez"}}	{"code": 401, "data": null, "message": "Credenciales inválidas", "success": false, "description": "No existe una cuenta con el nombre de usuario proporcionado"}	ERROR	401	\N	\N	23	2026-03-11 19:37:42.983365
3	LoginService	/api-core-dev/v1/local/auth/login	POST /api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanprez"}	"Credenciales inválidas"	ERROR	401	No existe una cuenta con el nombre de usuario proporcionado	\N	\N	2026-03-11 19:55:16.500107
4	LoginService	/api-core-dev/v1/local/auth/register	POST /api-core-dev/v1/local/auth/register	\N	\N	POST	0:0:0:0:0:0:0:1	{"email": "juan.perez@email.com", "phone": "3001234567", "role_id": 1, "password": "SecurePass123", "username": "juanperez", "last_name": "Perez", "birth_date": "1995-08-15", "first_name": "Juan", "second_name": "Carlos", "document_number": "1020304050", "document_type_id": 1, "second_last_name": "Gomez"}	"El nombre de usuario ya está en uso"	ERROR	409	Ya existe una cuenta con el username: juanperez	\N	\N	2026-03-11 19:57:24.778466
5	LoginService	/api-core-dev/v1/local/auth/change-password	POST /api-core-dev/v1/local/auth/change-password	\N	\N	POST	0:0:0:0:0:0:0:1	""	"Cuenta no encontrada"	ERROR	404	No existe una cuenta con el nombre de usuario: juanpez	\N	\N	2026-03-11 19:57:59.551908
6	LoginService	/api-core-dev/v1/local/auth/change-password	POST /api-core-dev/v1/local/auth/change-password	\N	\N	POST	0:0:0:0:0:0:0:1	""	"Cuenta no encontrada"	ERROR	404	No existe una cuenta con el nombre de usuario: juanpez	\N	\N	2026-03-11 20:01:13.088306
7	LoginService	/api-core-dev/v1/local/auth/login	POST /api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanprez"}	"Credenciales inválidas"	ERROR	401	No existe una cuenta con el nombre de usuario proporcionado	\N	\N	2026-03-11 20:05:17.817245
8	LoginController	/api-core-dev/v1/local/auth/login	POST /api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanperez"}	{"role": "USER", "type": "Bearer", "email": "juan.perez@email.com", "token": "eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqdWFucGVyZXoiLCJ1c2VySWQiOiJjZTA2YzJlZS1iZjVlLTRkZmYtYmRmYy01MWNkNmVjNzRlNzgiLCJpYXQiOjE3NzMyNzc1NDgsImV4cCI6MTc3MzI3ODQ0OH0.W2AdjEoiFY4LuWo-yTqtG_uS4czloMvQQxO-HK1z9o2EU0VFNO9eWDa-ytOxYtOa", "user_id": "ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78", "username": "juanperez", "last_name": "Perez", "first_name": "Juan"}	SUCCESS	200	\N	\N	\N	2026-03-11 20:05:48.983994
9	UserController	/api-core-dev/v1/local/users/find-by-id/b36c5643-14e3-4974-9706-319ce610141e	GET /api-core-dev/v1/local/users/find-by-id/b36c5643-14e3-4974-9706-319ce610141e	\N	\N	GET	0:0:0:0:0:0:0:1	"ID: b36c5643-14e3-4974-9706-319ce610141e"	{"id": "b36c5643-14e3-4974-9706-319ce610141e", "email": "Johan@gmail.com", "phone": "3214657801", "active": true, "last_name": "Herrera", "birth_date": "1998-12-25", "created_at": "2025-11-10 20:47:10", "first_name": "Johan", "updated_at": "2025-11-10 20:47:29", "second_name": "Estiben", "document_number": "1234567890", "document_type_id": 1, "second_last_name": "Godoy"}	SUCCESS	200	\N	\N	\N	2026-03-11 20:06:14.333343
10	UserController	/api-core-dev/v1/local/users/find-by-id/b36c5643-14e3-4974-9706-319ce610141e	GET /api-core-dev/v1/local/users/find-by-id/b36c5643-14e3-4974-9706-319ce610141e	\N	\N	GET	0:0:0:0:0:0:0:1	"ID: b36c5643-14e3-4974-9706-319ce610141e"	{"id": "b36c5643-14e3-4974-9706-319ce610141e", "email": "Johan@gmail.com", "phone": "3214657801", "active": true, "last_name": "Herrera", "birth_date": "1998-12-25", "created_at": "2025-11-10 20:47:10", "first_name": "Johan", "updated_at": "2025-11-10 20:47:29", "second_name": "Estiben", "document_number": "1234567890", "document_type_id": 1, "second_last_name": "Godoy"}	SUCCESS	200	\N	\N	\N	2026-03-11 20:07:37.555095
11	LoginController	/api-core-dev/v1/local/auth/login	POST /api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanperez"}	{"role": "USER", "type": "Bearer", "email": "juan.perez@email.com", "token": "eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqdWFucGVyZXoiLCJ1c2VySWQiOiJjZTA2YzJlZS1iZjVlLTRkZmYtYmRmYy01MWNkNmVjNzRlNzgiLCJpYXQiOjE3NzMyNzc2NzcsImV4cCI6MTc3MzI3ODU3N30.MqRBdnCnFGw1OEHcb8LbiWD7s3cCY58wo_XAOWmAARaBjjyMzGhaH82qrg3rxJ7d", "user_id": "ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78", "username": "juanperez", "last_name": "Perez", "first_name": "Juan"}	SUCCESS	200	\N	\N	\N	2026-03-11 20:07:57.369961
12	Security	/api-core-dev/v1/local/users/find-by-document/1/1234567890	GET /api-core-dev/v1/local/users/find-by-document/1/1234567890	\N	\N	GET	0:0:0:0:0:0:0:1	"JWT Check"	"Token no enviado"	ERROR	401	No se ha proporcionado un token de autorización en la petición.	\N	\N	2026-03-11 20:10:11.408639
13	UserController	/api-core-dev/v1/local/users/find-by-document/1/1234567890	GET /api-core-dev/v1/local/users/find-by-document/1/1234567890	\N	\N	GET	0:0:0:0:0:0:0:1	"Doc: 1-1234567890"	{"id": "b36c5643-14e3-4974-9706-319ce610141e", "email": "Johan@gmail.com", "phone": "3214657801", "active": true, "last_name": "Herrera", "birth_date": "1998-12-25", "created_at": "2025-11-10 20:47:10", "first_name": "Johan", "updated_at": "2025-11-10 20:47:29", "second_name": "Estiben", "document_number": "1234567890", "document_type_id": 1, "second_last_name": "Godoy"}	SUCCESS	200	\N	\N	\N	2026-03-11 20:10:27.017579
14	UserController	/api-core-dev/v1/local/users/find-by-document/1/1234567890	GET /api-core-dev/v1/local/users/find-by-document/1/1234567890	ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78	juanperez	GET	0:0:0:0:0:0:0:1	"Doc: 1-1234567890"	{"id": "b36c5643-14e3-4974-9706-319ce610141e", "email": "Johan@gmail.com", "phone": "3214657801", "active": true, "last_name": "Herrera", "birth_date": "1998-12-25", "created_at": "2025-11-10 20:47:10", "first_name": "Johan", "updated_at": "2025-11-10 20:47:29", "second_name": "Estiben", "document_number": "1234567890", "document_type_id": 1, "second_last_name": "Godoy"}	SUCCESS	200	\N	\N	14	2026-03-11 20:14:32.091508
15	TestController	/api-core-dev/v1/local/test	GET /api-core-dev/v1/local/test	\N	\N	GET	0:0:0:0:0:0:0:1	\N	"Application is running successfully in environment: development"	SUCCESS	200	\N	\N	0	2026-03-11 20:16:41.793792
16	TestController	/api-core-dev/v1/local/test	/api-core-dev/v1/local/test	\N	\N	GET	0:0:0:0:0:0:0:1	\N	"Application is running successfully in environment: development"	SUCCESS	200	\N	\N	0	2026-03-11 20:20:29.20227
17	TestController	/api-core-dev/v1/local/test	/api-core-dev/v1/local/test	\N	\N	GET	0:0:0:0:0:0:0:1	\N	"Application is running successfully in environment: development"	SUCCESS	200	\N	\N	1	2026-03-12 09:11:57.027704
18	LoginController	/api-core-dev/v1/local/auth/login	/api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanperez"}	{"role": "USER", "type": "Bearer", "email": "juan.perez@email.com", "token": "eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqdWFucGVyZXoiLCJ1c2VySWQiOiJjZTA2YzJlZS1iZjVlLTRkZmYtYmRmYy01MWNkNmVjNzRlNzgiLCJpYXQiOjE3NzMzMjQ3MjksImV4cCI6MTc3MzMyNTYyOX0.PXxcqLoP0gzkluGKlhL3hiMfoFKmy9otRkLbTiqw8mK8SvcokZyq0RvFy3tCR1oY", "user_id": "ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78", "username": "juanperez", "last_name": "Perez", "first_name": "Juan"}	SUCCESS	200	\N	\N	312	2026-03-12 09:12:09.33969
19	LoginService	/api-core-dev/v1/local/auth/login	/api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanperez"}	"Formato de contraseña inválido"	ERROR	400	La contraseña debe estar codificada en Base64	\N	30	2026-03-12 09:17:48.827362
20	LoginService	/api-core-dev/v1/local/auth/login	/api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "Simple5613*", "username": "juanperez"}	"Credenciales inválidas"	ERROR	400	La contraseña proporcionada es incorrecta	\N	28	2026-03-12 09:19:01.51071
21	LoginController	/api-core-dev/v1/local/auth/login	/api-core-dev/v1/local/auth/login	\N	\N	POST	0:0:0:0:0:0:0:1	{"password": "U2ltcGxlNTYxMyo=", "username": "juanperez"}	{"role": "USER", "type": "Bearer", "email": "juan.perez@email.com", "token": "eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqdWFucGVyZXoiLCJ1c2VySWQiOiJjZTA2YzJlZS1iZjVlLTRkZmYtYmRmYy01MWNkNmVjNzRlNzgiLCJpYXQiOjE3NzMzMjUyMTYsImV4cCI6MTc3MzMyNjExNn0.xisUuBUM6IWSGP2dpJvES2OEPOdUTIXZ43Tb0hlqLPnJ5la4scbcOlquoGSQS6n6", "user_id": "ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78", "username": "juanperez", "last_name": "Perez", "first_name": "Juan"}	SUCCESS	200	\N	\N	169	2026-03-12 09:20:16.500404
\.


--
-- Data for Name: user_account; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_account (id, user_id, username, password, role_id, active, last_login, created_at, updated_at) FROM stdin;
1	b36c5643-14e3-4974-9706-319ce610141e	jherrera	abc123	1	t	\N	2025-11-10 20:54:00.236706	\N
2	ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78	juanperez	$2a$10$cZStoTYg0LbZL0UhWqsRMOHL2Hinx9tqJvfgrIVaz41h71WkM6bsC	1	t	2026-03-12 09:20:16.481	2026-03-10 20:00:10.943083	2026-03-12 09:20:16.48281
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, document_type_id, document_number, first_name, second_name, last_name, second_last_name, email, phone, birth_date, created_at, updated_at, active) FROM stdin;
b36c5643-14e3-4974-9706-319ce610141e	1	1234567890	Johan	Estiben	Herrera	Godoy	Johan@gmail.com	3214657801	1998-12-25	2025-11-10 20:47:10.800911	2025-11-10 20:47:29.1743	t
f05b575a-4986-4c36-a4ad-12778eaf42af	1	1023456789	Juan	Carlos	Pérez	Gómez	juan.perez@example.com	3004567890	\N	2025-11-12 21:34:04.298637	\N	t
23ed17f7-1708-4690-89b3-b360cb8dbc8f	1	1023456700	Juan	Carlos	Pérez	Gómez	juan.pereza@example.com	3004567890	1995-08-12	2025-11-12 22:08:03.35245	\N	t
24d9a70a-4ed8-4c4c-aff0-15e8558b4ca5	1	1023456711	Juan	Carlos	Pérez	Gómez	juan.pereza1@example.com	3004567890	1995-08-12	2025-11-13 14:26:36.649495	\N	t
ed4d57b5-b5cb-4d5e-94d2-9119a68beae4	1	1023456722	Juan	Carlos	Pérez	Gómez	juan.pereza12@example.com	3004567890	1995-08-12	2025-11-13 14:33:25.210537	\N	t
33525fdb-d30e-476a-b0db-2870d767c1bb	1	212345678	Pepe	\N	Trujilloss	\N	pruebaa@gmail.com	3124657891	2000-12-12	2025-11-10 20:49:06.52859	2025-11-25 20:10:45.128129	t
ce06c2ee-bf5e-4dff-bdfc-51cd6ec74e78	1	1020304050	Juan	Carlos	Perez	Gomez	juan.perez@email.com	3001234567	1995-08-15	2026-03-10 20:00:10.861661	\N	t
\.


--
-- Name: document_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_types_id_seq', 10, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 1, true);


--
-- Name: system_process_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_process_logs_id_seq', 21, true);


--
-- Name: user_account_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_account_id_seq', 2, true);


--
-- Name: document_types document_types_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_types
    ADD CONSTRAINT document_types_code_key UNIQUE (code);


--
-- Name: document_types document_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_types
    ADD CONSTRAINT document_types_pkey PRIMARY KEY (id);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: system_process_logs system_process_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_process_logs
    ADD CONSTRAINT system_process_logs_pkey PRIMARY KEY (id);


--
-- Name: users uq_user_document; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT uq_user_document UNIQUE (document_type_id, document_number);


--
-- Name: user_account user_account_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_account
    ADD CONSTRAINT user_account_pkey PRIMARY KEY (id);


--
-- Name: user_account user_account_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_account
    ADD CONSTRAINT user_account_username_key UNIQUE (username);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_logs_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_logs_created_at ON public.system_process_logs USING btree (created_at);


--
-- Name: idx_logs_service_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_logs_service_name ON public.system_process_logs USING btree (service_name);


--
-- Name: idx_logs_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_logs_status ON public.system_process_logs USING btree (status);


--
-- Name: idx_user_account_is_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_user_account_is_active ON public.user_account USING btree (active);


--
-- Name: idx_user_account_username; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_user_account_username ON public.user_account USING btree (username);


--
-- Name: idx_users_document; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_document ON public.users USING btree (document_type_id, document_number);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_uuid ON public.users USING btree (id);


--
-- Name: document_types trg_update_document_types; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_document_types BEFORE UPDATE ON public.document_types FOR EACH ROW EXECUTE FUNCTION public.update_modified_column();


--
-- Name: roles trg_update_roles; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_roles BEFORE UPDATE ON public.roles FOR EACH ROW EXECUTE FUNCTION public.update_modified_column();


--
-- Name: user_account trg_update_user_account; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_user_account BEFORE UPDATE ON public.user_account FOR EACH ROW EXECUTE FUNCTION public.update_modified_column();


--
-- Name: users trg_update_users; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_users BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_modified_column();


--
-- Name: user_account user_account_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_account
    ADD CONSTRAINT user_account_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: user_account user_account_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_account
    ADD CONSTRAINT user_account_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: users users_document_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_document_type_id_fkey FOREIGN KEY (document_type_id) REFERENCES public.document_types(id);


--
-- PostgreSQL database dump complete
--

\unrestrict aTzUtsDb1lqzHYpPXzbIdwCheijshOC9ZfPm7K4JCxfyAfo12I8cAcIBcJ5sjxm

