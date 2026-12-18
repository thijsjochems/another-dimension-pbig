--
-- PostgreSQL database dump
--

\restrict rCEkAB5mnHmuEghnRBgxJCbYQ4ZfKvNhEv7So6oYf0zhu5amC3u2p5MovR3hK64

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA IF NOT EXISTS public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: locaties; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locaties (
    id integer NOT NULL,
    naam character varying(100) NOT NULL,
    nfc_code character varying(50) NOT NULL,
    beschrijving text,
    created_at timestamp without time zone DEFAULT now(),
    nfc_codes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: personen; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.personen (
    id integer NOT NULL,
    naam character varying(100) NOT NULL,
    nfc_code character varying(50) NOT NULL,
    beschrijving text,
    avatar_url character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    geslacht character varying(10),
    nfc_codes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: scenarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scenarios (
    id integer NOT NULL,
    persoon_id integer NOT NULL,
    wapen_id integer NOT NULL,
    locatie_id integer NOT NULL,
    beschrijving text,
    active boolean DEFAULT false,
    started_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now(),
    naam character varying(255),
    situatie_beschrijving text,
    archive_flag integer DEFAULT 1
);


--
-- Name: wapens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wapens (
    id integer NOT NULL,
    naam character varying(100) NOT NULL,
    nfc_code character varying(50) NOT NULL,
    beschrijving text,
    technische_uitleg text,
    created_at timestamp without time zone DEFAULT now(),
    nfc_codes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: active_scenario; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.active_scenario AS
 SELECT s.id AS scenario_id,
    s.persoon_id AS dader_id,
    s.wapen_id,
    s.locatie_id,
    p.naam AS dader_naam,
    p.nfc_code AS dader_nfc,
    w.naam AS wapen_naam,
    w.nfc_code AS wapen_nfc,
    l.naam AS locatie_naam,
    l.nfc_code AS locatie_nfc,
    s.beschrijving AS verhaal,
    s.started_at
   FROM (((public.scenarios s
     LEFT JOIN public.personen p ON ((s.persoon_id = p.id)))
     LEFT JOIN public.wapens w ON ((s.wapen_id = w.id)))
     LEFT JOIN public.locaties l ON ((s.locatie_id = l.id)))
  WHERE (s.active = true);


--
-- Name: agent_clue_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agent_clue_state (
    id integer NOT NULL,
    game_id integer NOT NULL,
    agent_id integer NOT NULL,
    phase integer DEFAULT 1 NOT NULL,
    updated_at timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT agent_clue_state_phase_check CHECK (((phase >= 1) AND (phase <= 3)))
);


--
-- Name: agent_clue_state_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.agent_clue_state_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: agent_clue_state_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.agent_clue_state_id_seq OWNED BY public.agent_clue_state.id;


--
-- Name: agents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agents (
    id integer NOT NULL,
    naam character varying(100) NOT NULL,
    nfc_code character varying(50) NOT NULL,
    achtergrond text,
    tone_of_voice text,
    avatar_url character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    nfc_codes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: agents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.agents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: agents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.agents_id_seq OWNED BY public.agents.id;


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id integer NOT NULL,
    game_id integer NOT NULL,
    agent_id integer NOT NULL,
    message text NOT NULL,
    sender character varying(20) NOT NULL,
    message_number integer NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT chat_messages_sender_check CHECK (((sender)::text = ANY ((ARRAY['player'::character varying, 'agent'::character varying])::text[])))
);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.chat_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: chat_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.chat_messages_id_seq OWNED BY public.chat_messages.id;


--
-- Name: contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contacts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    naam text NOT NULL,
    bedrijf text NOT NULL,
    email text NOT NULL,
    telefoon text,
    interesse_powerbi_training boolean DEFAULT false,
    interesse_powerbi_rapportage boolean DEFAULT false,
    interesse_ai_training boolean DEFAULT false,
    interesse_ai_automation boolean DEFAULT false,
    interesse_samenwerken boolean DEFAULT false,
    interesse_overig text,
    created_at timestamp with time zone DEFAULT now(),
    bron text DEFAULT 'beurs_qr'::text,
    CONSTRAINT contacts_email_check CHECK ((email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'::text))
);


--
-- Name: contacts_summary; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.contacts_summary AS
 SELECT date(created_at) AS datum,
    count(*) AS aantal_leads,
    count(
        CASE
            WHEN interesse_powerbi_training THEN 1
            ELSE NULL::integer
        END) AS powerbi_training,
    count(
        CASE
            WHEN interesse_powerbi_rapportage THEN 1
            ELSE NULL::integer
        END) AS powerbi_rapportage,
    count(
        CASE
            WHEN interesse_ai_training THEN 1
            ELSE NULL::integer
        END) AS ai_training,
    count(
        CASE
            WHEN interesse_ai_automation THEN 1
            ELSE NULL::integer
        END) AS ai_automation,
    count(
        CASE
            WHEN interesse_samenwerken THEN 1
            ELSE NULL::integer
        END) AS samenwerken,
    count(
        CASE
            WHEN ((interesse_overig IS NOT NULL) AND (interesse_overig <> ''::text)) THEN 1
            ELSE NULL::integer
        END) AS overig
   FROM public.contacts
  GROUP BY (date(created_at))
  ORDER BY (date(created_at)) DESC;


--
-- Name: games; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.games (
    id integer NOT NULL,
    session_code character varying(10) NOT NULL,
    scenario_id integer NOT NULL,
    start_time timestamp without time zone NOT NULL,
    end_time timestamp without time zone,
    penalty_seconds integer DEFAULT 0,
    total_time_seconds integer,
    completed boolean DEFAULT false,
    aborted boolean DEFAULT false,
    player_name character varying(100),
    player_email character varying(255),
    player_submitted_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now(),
    persoon_answer character varying(100),
    wapen_answer character varying(100),
    locatie_answer character varying(100),
    status text DEFAULT 'active'::text,
    visited_agents integer[] DEFAULT '{}'::integer[]
);


--
-- Name: COLUMN games.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.games.status IS 'Game status: active, completed, abandoned';


--
-- Name: COLUMN games.visited_agents; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.games.visited_agents IS 'Array van agent IDs die bezoeker heeft bezocht';


--
-- Name: games_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.games_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: games_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.games_id_seq OWNED BY public.games.id;


--
-- Name: leaderboard; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.leaderboard AS
 SELECT id,
    session_code,
    player_name,
    total_time_seconds,
    penalty_seconds,
    (total_time_seconds - penalty_seconds) AS actual_time_seconds,
    start_time,
    end_time,
    player_submitted_at
   FROM public.games
  WHERE ((completed = true) AND (aborted = false))
  ORDER BY total_time_seconds;


--
-- Name: locaties_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locaties_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: locaties_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locaties_id_seq OWNED BY public.locaties.id;


--
-- Name: personen_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.personen_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: personen_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.personen_id_seq OWNED BY public.personen.id;


--
-- Name: scenario_hints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scenario_hints (
    id integer NOT NULL,
    scenario_id integer NOT NULL,
    agent_id integer NOT NULL,
    hint_context text NOT NULL,
    alibi_info text,
    created_at timestamp without time zone DEFAULT now(),
    hint_phase_1 text,
    hint_phase_2 text,
    hint_phase_3 text
);


--
-- Name: scenario_hints_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scenario_hints_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scenario_hints_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scenario_hints_id_seq OWNED BY public.scenario_hints.id;


--
-- Name: scenarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scenarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scenarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scenarios_id_seq OWNED BY public.scenarios.id;


--
-- Name: special_nfc_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.special_nfc_codes (
    id integer NOT NULL,
    code_type character varying(50) NOT NULL,
    nfc_code character varying(50) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT now(),
    nfc_codes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: special_nfc_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.special_nfc_codes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: special_nfc_codes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.special_nfc_codes_id_seq OWNED BY public.special_nfc_codes.id;


--
-- Name: wapens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.wapens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: wapens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.wapens_id_seq OWNED BY public.wapens.id;


--
-- Name: agent_clue_state id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_clue_state ALTER COLUMN id SET DEFAULT nextval('public.agent_clue_state_id_seq'::regclass);


--
-- Name: agents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agents ALTER COLUMN id SET DEFAULT nextval('public.agents_id_seq'::regclass);


--
-- Name: chat_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages ALTER COLUMN id SET DEFAULT nextval('public.chat_messages_id_seq'::regclass);


--
-- Name: games id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.games ALTER COLUMN id SET DEFAULT nextval('public.games_id_seq'::regclass);


--
-- Name: locaties id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locaties ALTER COLUMN id SET DEFAULT nextval('public.locaties_id_seq'::regclass);


--
-- Name: personen id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personen ALTER COLUMN id SET DEFAULT nextval('public.personen_id_seq'::regclass);


--
-- Name: scenario_hints id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenario_hints ALTER COLUMN id SET DEFAULT nextval('public.scenario_hints_id_seq'::regclass);


--
-- Name: scenarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenarios ALTER COLUMN id SET DEFAULT nextval('public.scenarios_id_seq'::regclass);


--
-- Name: special_nfc_codes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_nfc_codes ALTER COLUMN id SET DEFAULT nextval('public.special_nfc_codes_id_seq'::regclass);


--
-- Name: wapens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wapens ALTER COLUMN id SET DEFAULT nextval('public.wapens_id_seq'::regclass);


--
-- Name: agent_clue_state agent_clue_state_game_id_agent_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_clue_state
    ADD CONSTRAINT agent_clue_state_game_id_agent_id_key UNIQUE (game_id, agent_id);


--
-- Name: agent_clue_state agent_clue_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_clue_state
    ADD CONSTRAINT agent_clue_state_pkey PRIMARY KEY (id);


--
-- Name: agents agents_nfc_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agents
    ADD CONSTRAINT agents_nfc_code_key UNIQUE (nfc_code);


--
-- Name: agents agents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agents
    ADD CONSTRAINT agents_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: contacts contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contacts
    ADD CONSTRAINT contacts_pkey PRIMARY KEY (id);


--
-- Name: games games_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.games
    ADD CONSTRAINT games_pkey PRIMARY KEY (id);


--
-- Name: games games_session_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.games
    ADD CONSTRAINT games_session_code_key UNIQUE (session_code);


--
-- Name: locaties locaties_nfc_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locaties
    ADD CONSTRAINT locaties_nfc_code_key UNIQUE (nfc_code);


--
-- Name: locaties locaties_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locaties
    ADD CONSTRAINT locaties_pkey PRIMARY KEY (id);


--
-- Name: personen personen_nfc_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personen
    ADD CONSTRAINT personen_nfc_code_key UNIQUE (nfc_code);


--
-- Name: personen personen_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personen
    ADD CONSTRAINT personen_pkey PRIMARY KEY (id);


--
-- Name: scenario_hints scenario_hints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenario_hints
    ADD CONSTRAINT scenario_hints_pkey PRIMARY KEY (id);


--
-- Name: scenario_hints scenario_hints_scenario_id_agent_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenario_hints
    ADD CONSTRAINT scenario_hints_scenario_id_agent_id_key UNIQUE (scenario_id, agent_id);


--
-- Name: scenarios scenarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT scenarios_pkey PRIMARY KEY (id);


--
-- Name: special_nfc_codes special_nfc_codes_code_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_nfc_codes
    ADD CONSTRAINT special_nfc_codes_code_type_key UNIQUE (code_type);


--
-- Name: special_nfc_codes special_nfc_codes_nfc_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_nfc_codes
    ADD CONSTRAINT special_nfc_codes_nfc_code_key UNIQUE (nfc_code);


--
-- Name: special_nfc_codes special_nfc_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_nfc_codes
    ADD CONSTRAINT special_nfc_codes_pkey PRIMARY KEY (id);


--
-- Name: wapens wapens_nfc_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wapens
    ADD CONSTRAINT wapens_nfc_code_key UNIQUE (nfc_code);


--
-- Name: wapens wapens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wapens
    ADD CONSTRAINT wapens_pkey PRIMARY KEY (id);


--
-- Name: idx_agent_clue_state_game_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_agent_clue_state_game_agent ON public.agent_clue_state USING btree (game_id, agent_id);


--
-- Name: idx_agents_nfc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_agents_nfc ON public.agents USING btree (nfc_code);


--
-- Name: idx_agents_nfc_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_agents_nfc_codes ON public.agents USING gin (nfc_codes);


--
-- Name: idx_chat_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_agent ON public.chat_messages USING btree (agent_id);


--
-- Name: idx_chat_game; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_game ON public.chat_messages USING btree (game_id);


--
-- Name: idx_contacts_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_contacts_created_at ON public.contacts USING btree (created_at DESC);


--
-- Name: idx_contacts_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_contacts_email ON public.contacts USING btree (email);


--
-- Name: idx_games_answers; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_answers ON public.games USING btree (persoon_answer, wapen_answer, locatie_answer);


--
-- Name: idx_games_completed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_completed ON public.games USING btree (completed);


--
-- Name: idx_games_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_created_at ON public.games USING btree (created_at DESC);


--
-- Name: idx_games_scenario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_scenario ON public.games USING btree (scenario_id);


--
-- Name: idx_games_session_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_session_code ON public.games USING btree (session_code);


--
-- Name: idx_games_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_status ON public.games USING btree (status);


--
-- Name: idx_games_total_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_games_total_time ON public.games USING btree (total_time_seconds) WHERE (completed = true);


--
-- Name: idx_locaties_nfc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_locaties_nfc ON public.locaties USING btree (nfc_code);


--
-- Name: idx_locaties_nfc_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_locaties_nfc_codes ON public.locaties USING gin (nfc_codes);


--
-- Name: idx_personen_nfc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_personen_nfc ON public.personen USING btree (nfc_code);


--
-- Name: idx_personen_nfc_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_personen_nfc_codes ON public.personen USING gin (nfc_codes);


--
-- Name: idx_scenarios_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_scenarios_active ON public.scenarios USING btree (active);


--
-- Name: idx_special_nfc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_special_nfc ON public.special_nfc_codes USING btree (nfc_code);


--
-- Name: idx_special_nfc_codes_nfc_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_special_nfc_codes_nfc_codes ON public.special_nfc_codes USING gin (nfc_codes);


--
-- Name: idx_wapens_nfc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wapens_nfc ON public.wapens USING btree (nfc_code);


--
-- Name: idx_wapens_nfc_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wapens_nfc_codes ON public.wapens USING gin (nfc_codes);


--
-- Name: agent_clue_state agent_clue_state_agent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_clue_state
    ADD CONSTRAINT agent_clue_state_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES public.agents(id);


--
-- Name: agent_clue_state agent_clue_state_game_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agent_clue_state
    ADD CONSTRAINT agent_clue_state_game_id_fkey FOREIGN KEY (game_id) REFERENCES public.games(id) ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_agent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES public.agents(id);


--
-- Name: chat_messages chat_messages_game_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_game_id_fkey FOREIGN KEY (game_id) REFERENCES public.games(id) ON DELETE CASCADE;


--
-- Name: games games_scenario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.games
    ADD CONSTRAINT games_scenario_id_fkey FOREIGN KEY (scenario_id) REFERENCES public.scenarios(id);


--
-- Name: scenario_hints scenario_hints_agent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenario_hints
    ADD CONSTRAINT scenario_hints_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES public.agents(id);


--
-- Name: scenario_hints scenario_hints_scenario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenario_hints
    ADD CONSTRAINT scenario_hints_scenario_id_fkey FOREIGN KEY (scenario_id) REFERENCES public.scenarios(id) ON DELETE CASCADE;


--
-- Name: scenarios scenarios_dader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT scenarios_dader_id_fkey FOREIGN KEY (persoon_id) REFERENCES public.personen(id);


--
-- Name: scenarios scenarios_locatie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT scenarios_locatie_id_fkey FOREIGN KEY (locatie_id) REFERENCES public.locaties(id);


--
-- Name: scenarios scenarios_wapen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT scenarios_wapen_id_fkey FOREIGN KEY (wapen_id) REFERENCES public.wapens(id);


--
-- Name: contacts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;

--
-- Name: contacts contacts_no_direct_anon; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY contacts_no_direct_anon ON public.contacts TO anon USING (false) WITH CHECK (false);


--
-- Name: contacts contacts_no_direct_authenticated; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY contacts_no_direct_authenticated ON public.contacts TO authenticated USING (false) WITH CHECK (false);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA public TO postgres;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;


--
-- Name: TABLE locaties; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.locaties TO anon;
GRANT ALL ON TABLE public.locaties TO authenticated;
GRANT ALL ON TABLE public.locaties TO service_role;


--
-- Name: TABLE personen; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.personen TO anon;
GRANT ALL ON TABLE public.personen TO authenticated;
GRANT ALL ON TABLE public.personen TO service_role;


--
-- Name: TABLE scenarios; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.scenarios TO anon;
GRANT ALL ON TABLE public.scenarios TO authenticated;
GRANT ALL ON TABLE public.scenarios TO service_role;


--
-- Name: TABLE wapens; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.wapens TO anon;
GRANT ALL ON TABLE public.wapens TO authenticated;
GRANT ALL ON TABLE public.wapens TO service_role;


--
-- Name: TABLE active_scenario; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.active_scenario TO anon;
GRANT ALL ON TABLE public.active_scenario TO authenticated;
GRANT ALL ON TABLE public.active_scenario TO service_role;


--
-- Name: TABLE agent_clue_state; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.agent_clue_state TO anon;
GRANT ALL ON TABLE public.agent_clue_state TO authenticated;
GRANT ALL ON TABLE public.agent_clue_state TO service_role;


--
-- Name: SEQUENCE agent_clue_state_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.agent_clue_state_id_seq TO anon;
GRANT ALL ON SEQUENCE public.agent_clue_state_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.agent_clue_state_id_seq TO service_role;


--
-- Name: TABLE agents; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.agents TO anon;
GRANT ALL ON TABLE public.agents TO authenticated;
GRANT ALL ON TABLE public.agents TO service_role;


--
-- Name: SEQUENCE agents_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.agents_id_seq TO anon;
GRANT ALL ON SEQUENCE public.agents_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.agents_id_seq TO service_role;


--
-- Name: TABLE chat_messages; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.chat_messages TO anon;
GRANT ALL ON TABLE public.chat_messages TO authenticated;
GRANT ALL ON TABLE public.chat_messages TO service_role;


--
-- Name: SEQUENCE chat_messages_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.chat_messages_id_seq TO anon;
GRANT ALL ON SEQUENCE public.chat_messages_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.chat_messages_id_seq TO service_role;


--
-- Name: TABLE contacts; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.contacts TO service_role;


--
-- Name: TABLE contacts_summary; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.contacts_summary TO anon;
GRANT ALL ON TABLE public.contacts_summary TO authenticated;
GRANT ALL ON TABLE public.contacts_summary TO service_role;


--
-- Name: TABLE games; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.games TO anon;
GRANT ALL ON TABLE public.games TO authenticated;
GRANT ALL ON TABLE public.games TO service_role;


--
-- Name: SEQUENCE games_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.games_id_seq TO anon;
GRANT ALL ON SEQUENCE public.games_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.games_id_seq TO service_role;


--
-- Name: TABLE leaderboard; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.leaderboard TO anon;
GRANT ALL ON TABLE public.leaderboard TO authenticated;
GRANT ALL ON TABLE public.leaderboard TO service_role;


--
-- Name: SEQUENCE locaties_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.locaties_id_seq TO anon;
GRANT ALL ON SEQUENCE public.locaties_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.locaties_id_seq TO service_role;


--
-- Name: SEQUENCE personen_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.personen_id_seq TO anon;
GRANT ALL ON SEQUENCE public.personen_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.personen_id_seq TO service_role;


--
-- Name: TABLE scenario_hints; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.scenario_hints TO anon;
GRANT ALL ON TABLE public.scenario_hints TO authenticated;
GRANT ALL ON TABLE public.scenario_hints TO service_role;


--
-- Name: SEQUENCE scenario_hints_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.scenario_hints_id_seq TO anon;
GRANT ALL ON SEQUENCE public.scenario_hints_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.scenario_hints_id_seq TO service_role;


--
-- Name: SEQUENCE scenarios_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.scenarios_id_seq TO anon;
GRANT ALL ON SEQUENCE public.scenarios_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.scenarios_id_seq TO service_role;


--
-- Name: TABLE special_nfc_codes; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TABLE public.special_nfc_codes TO anon;
GRANT ALL ON TABLE public.special_nfc_codes TO authenticated;
GRANT ALL ON TABLE public.special_nfc_codes TO service_role;


--
-- Name: SEQUENCE special_nfc_codes_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.special_nfc_codes_id_seq TO anon;
GRANT ALL ON SEQUENCE public.special_nfc_codes_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.special_nfc_codes_id_seq TO service_role;


--
-- Name: SEQUENCE wapens_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON SEQUENCE public.wapens_id_seq TO anon;
GRANT ALL ON SEQUENCE public.wapens_id_seq TO authenticated;
GRANT ALL ON SEQUENCE public.wapens_id_seq TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--



--
-- PostgreSQL database dump complete
--

\unrestrict rCEkAB5mnHmuEghnRBgxJCbYQ4ZfKvNhEv7So6oYf0zhu5amC3u2p5MovR3hK64

