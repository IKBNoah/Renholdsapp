# Renholdsapp
Jeg skal utvikle min første fullstack-applikasjon på egen hånd: en app som holder oversikt over renhold på skolen. Prosjektet gjennomføres individuelt.

# Utlånssystem

System for utlån av utstyr på skolen.

## Kom i gang

1. Klon prosjektet
2. Installer avhengigheter: `npm install`
3. Kopier `.env.example` til `.env` og fyll inn verdiene
4. Start serveren: `npm run dev`

## API-kart

| Metode | URL | Hva det gjør | Hvem får bruke det |
| --- | --- | --- | --- |
| GET | `/api/test` | Tester at serveren svarer | Alle |
| GET | `/api/rooms` | Viser alle rooms | Alle |
| POST | `/api/rooms` | Legger til rooms | Admin |
| POST | `/api/users` | Oppretter en bruker | Admin |
| POST | `/api/login` | Logger inn | Alle |
| POST | `/api/logout` | Logger ut | Alle |
| GET | `/api/me` | Viser hvem som er logget inn | Innlogget |
| POST | `/api/assigments` | oppretter nytt oppdrag | Admin |
| GET | `/api/my-assigments` | Viser mine assigments | Innlogget |
| PUT | `/api/assigments/:id/complete` | Markerer oppdrag som vasket | Innlogget |