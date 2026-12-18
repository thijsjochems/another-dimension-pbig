# Supabase-export: powerBI-Murder-Mystery

Export van 18 december 2026 (Postgres 17), bedoeld om de database opnieuw op te bouwen.

- `schema.sql`: tabellen, views, relaties, indexen, rechten en RLS-policies van het schema `public`
- `data/`: één CSV per tabel
- `load.sql`: laadt de CSV's in de juiste volgorde en zet de id-tellers goed
- `storage/`: het bestand uit de publieke bucket `pbig-murder-mystery-agent-chat`
- De edge functions staan in `supabase/functions/`

## Geanonimiseerd

- `games.player_name` is vervangen door `Team 001`, `Team 002`, enzovoort; `player_email` is leeg
- `contacts` bevat alleen de kolomnamen, geen rijen

## Herstellen

1. Maak een nieuw, leeg Supabase-project.
2. Voer uit vanuit deze map, met `psql` en de connection string van het nieuwe project:

   ```
   psql "<connection string>" -v ON_ERROR_STOP=1 -f schema.sql
   psql "<connection string>" -f load.sql
   ```

3. Deploy de functies: `supabase functions deploy agent-chat` en `supabase functions deploy contact-submit --no-verify-jwt`.
4. Stel de omgevingsvariabelen van de functies in (de `SUPABASE_`-variabelen vult Supabase zelf):

- `ALLOWED_ORIGINS`
- `OPENAI_API_KEY`
- `SERVICE_ROLE_KEY`
- `SUPABASE_URL`

5. Maak zo nodig de publieke bucket `pbig-murder-mystery-agent-chat` aan en upload het bestand uit `storage/`.
6. Zet de nieuwe `SUPABASE_URL` en `SUPABASE_KEY` in `.env` en in Vercel. Vervang ook de oude project-URL en anon key waar die in de code staan (`git grep eiynfrgezfyncoqaemfr`).

## Let op: beveiliging

In het oorspronkelijke project stond RLS alleen aan op `contacts`. Dit schema neemt dat over: wie de anon key heeft, kan de overige tabellen lezen en aanpassen. Zet RLS met passende policies aan voordat je een nieuw project publiek gebruikt.

De export is teruggezet in een lokale Postgres 17; alle tabellen kwamen identiek terug. Herstel in een nieuw Supabase-project is niet getest.
