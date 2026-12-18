\set ON_ERROR_STOP on
begin;
\copy public.personen (id,naam,nfc_code,beschrijving,avatar_url,created_at,geslacht,nfc_codes) from 'data/personen.csv' with (format csv, header)
\copy public.wapens (id,naam,nfc_code,beschrijving,technische_uitleg,created_at,nfc_codes) from 'data/wapens.csv' with (format csv, header)
\copy public.locaties (id,naam,nfc_code,beschrijving,created_at,nfc_codes) from 'data/locaties.csv' with (format csv, header)
\copy public.agents (id,naam,nfc_code,achtergrond,tone_of_voice,avatar_url,created_at,nfc_codes) from 'data/agents.csv' with (format csv, header)
\copy public.scenarios (id,persoon_id,wapen_id,locatie_id,beschrijving,active,started_at,created_at,naam,situatie_beschrijving,archive_flag) from 'data/scenarios.csv' with (format csv, header)
\copy public.scenario_hints (id,scenario_id,agent_id,hint_context,alibi_info,created_at,hint_phase_1,hint_phase_2,hint_phase_3) from 'data/scenario_hints.csv' with (format csv, header)
\copy public.games (id,session_code,scenario_id,start_time,end_time,penalty_seconds,total_time_seconds,completed,aborted,player_name,player_email,player_submitted_at,created_at,persoon_answer,wapen_answer,locatie_answer,status,visited_agents) from 'data/games.csv' with (format csv, header)
\copy public.chat_messages (id,game_id,agent_id,message,sender,message_number,created_at) from 'data/chat_messages.csv' with (format csv, header)
\copy public.agent_clue_state (id,game_id,agent_id,phase,updated_at,created_at) from 'data/agent_clue_state.csv' with (format csv, header)
\copy public.special_nfc_codes (id,code_type,nfc_code,description,created_at,nfc_codes) from 'data/special_nfc_codes.csv' with (format csv, header)
\copy public.contacts (id,naam,bedrijf,email,telefoon,interesse_powerbi_training,interesse_powerbi_rapportage,interesse_ai_training,interesse_ai_automation,interesse_samenwerken,interesse_overig,created_at,bron) from 'data/contacts.csv' with (format csv, header)
select setval('public.agent_clue_state_id_seq', coalesce((select max(id) from public.agent_clue_state),0)+1, false);
select setval('public.agents_id_seq', coalesce((select max(id) from public.agents),0)+1, false);
select setval('public.chat_messages_id_seq', coalesce((select max(id) from public.chat_messages),0)+1, false);
select setval('public.games_id_seq', coalesce((select max(id) from public.games),0)+1, false);
select setval('public.locaties_id_seq', coalesce((select max(id) from public.locaties),0)+1, false);
select setval('public.personen_id_seq', coalesce((select max(id) from public.personen),0)+1, false);
select setval('public.scenario_hints_id_seq', coalesce((select max(id) from public.scenario_hints),0)+1, false);
select setval('public.scenarios_id_seq', coalesce((select max(id) from public.scenarios),0)+1, false);
select setval('public.special_nfc_codes_id_seq', coalesce((select max(id) from public.special_nfc_codes),0)+1, false);
select setval('public.wapens_id_seq', coalesce((select max(id) from public.wapens),0)+1, false);
commit;
