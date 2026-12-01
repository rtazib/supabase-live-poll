# Stappenplan – Supabase Live Poll demo

**Wat de demo doet:** je klasgenoten scannen een QR-code en stemmen live met hun gsm:
*"Welke backend kies jij voor een startup-MVP?"* De balken op het grote scherm bewegen meteen,
ze sturen emoji-reacties die over je scherm vliegen, en met één knop toon je dat
"hacken" niet lukt door Row Level Security.

Hiermee demonstreer je **5 Supabase-features**: Database, Auto-API, Auth (anoniem), Realtime
(Postgres Changes + Broadcast) en RLS.

Bestanden:
- `setup.sql`: tabel, beveiliging (RLS) en realtime
- `index.html`: de volledige app (stemscherm + presentatiescherm in één bestand)

---

## Deel 1: Opzetten (± 30 min, één keer)

### 1. Supabase-project aanmaken
1. Ga naar **supabase.com** → *Start your project* → log in met GitHub.
2. *New project* → naam: `live-poll` → kies een sterk databasewachtwoord.
3. **Region: Central EU (Frankfurt)** zodat data in de EU blijft. Dit kun je vermelden als link met de GDPR-les.
4. Plan: **Free**. Wacht ± 1 minuut tot het project klaar is.

### 2. Database opzetten
1. Links in het menu: **SQL Editor** → *New query*.
2. Plak de volledige inhoud van `setup.sql` → **Run**. Je moet "Success. No rows returned" zien.
3. Controleer bij **Table Editor** dat de tabel `votes` bestaat, met een groen slotje (RLS aan).

> `setup.sql` bevat ook een `grant`-regel. Die is nodig: sinds mei 2026 maakt Supabase nieuwe
> tabellen niet meer automatisch bereikbaar via de API. Zonder die regel krijg je de fout
> *"permission denied for table votes"*.

### 3. Anoniem inloggen aanzetten
1. **Authentication** → **Sign In / Providers** → zet **Allow anonymous sign-ins** aan → Save.
2. **Authentication** → **Rate Limits** → verhoog de limiet voor **anonymous users** naar bv. **200 per uur**.
   ⚠️ Standaard is dit **30 per uur per IP-adres**. Op de schoolwifi delen alle gsm's hetzelfde IP,
   dus zonder deze aanpassing loopt het mis vanaf ± 30 studenten.

### 4. Keys invullen
1. **Project Settings** → **API** (of *API Keys*).
2. Kopieer de **Project URL** en de **anon / publishable key**.
3. Vul ze in bovenaan `index.html`:
   ```js
   const SUPABASE_URL = 'https://abcdefgh.supabase.co';
   const SUPABASE_KEY = 'eyJhbGciOi...';  // of sb_publishable_...
   ```
   ⚠️ Gebruik **nooit** de `service_role` / secret key: die omzeilt RLS volledig.
   De anon key mag publiek zijn, want RLS beschermt de data.

### 5. Online zetten (GitHub Pages, gratis)
1. Maak op GitHub een nieuwe **public** repo, bv. `supabase-live-poll`.
2. *Add file → Upload files* → upload `index.html` → Commit.
3. **Settings → Pages** → Source: *Deploy from a branch* → `main` / `root` → Save.
4. Na ± 1 minuut staat je app op `https://<jouw-gebruikersnaam>.github.io/supabase-live-poll/`.

Alternatief: **app.netlify.com/drop**. Sleep een map met `index.html` erin en je krijgt meteen een link.

### 6. Testen
1. Open op je laptop: `https://.../supabase-live-poll/?screen` (het presentatiescherm).
2. Controleer: badge rechtsboven = **● live** (groen).
3. Scan de QR-code met je gsm → stem → de balk beweegt meteen.
4. Tik op een emoji → die vliegt over je laptopscherm.
5. Klik **🔓 Probeer de data te hacken** → beide aanvallen moeten **geweigerd** worden.
6. Vraag een vriend om ook te stemmen (of gebruik een tweede browser of incognito).

### 7. Vlak voor je presentatie: resetten
SQL Editor → `truncate public.votes;` → Run. De teller staat terug op 0.

---

## Deel 2: Draaiboek live demo (± 3 min)

**Voorbereiding:** drie tabbladen open naast je slides:
- Tab 1: `.../?screen` (presentatiescherm, fullscreen met F11)
- Tab 2: Supabase Dashboard → Table Editor → `votes`
- Tab 3: `index.html` op GitHub, gescrold naar de `upsert`-regel (zoek met Ctrl+F op `upsert`)

| Tijd | Wat je doet | Wat je zegt |
|---|---|---|
| Begin presentatie | QR tonen, iedereen stemt | "Haal jullie gsm boven en scan deze code." |
| 0:00 | Terug naar tab 1 (balken staan er al) | "Deze app heeft geen eigen backend: geen server, geen API-code. Alleen een HTML-bestand en Supabase." |
| 0:30 | Laat emoji's vliegen | "Stuur gerust een reactie." Dit is **Broadcast**: berichten gaan direct van gsm naar scherm, zonder database. |
| 1:00 | Tab 2: Table Editor → dubbelklik op een `choice` en verander die (alleen `supabase`, `firebase`, `springboot` of `unsure` zijn toegelaten) → terug naar tab 1 | "Ik pas iets aan in de database… en het scherm past zich meteen aan. Dat is **Realtime** via de WAL van Postgres." |
| 1:30 | Tab 3: toon de `upsert`-regel | "Dit is de volledige 'API-call' om te stemmen. Eén regel." |
| 2:00 | Klik **🔓 Probeer de data te hacken** | "Mijn key staat publiek in de code. Kan ik dan alles wissen? Nee: **Row Level Security** blokkeert het." |
| 2:30 | Toon de policy in `setup.sql` | "Deze ene regel SQL beslist wie wat mag. Vergeet je ze, dan ligt alles open. Dat is meteen het grootste risico." |

**Op het einde van je presentatie:** "Stem nu nog eens. Is jullie mening veranderd?" → toon de balken.

---

## Problemen oplossen

| Wat je ziet | Oorzaak | Oplossing |
|---|---|---|
| Badge blijft op "● verbinden…" of toont een fout | Verkeerde URL of key | Controleer stap 4; open de console met F12 |
| `permission denied for table votes` | Grant ontbreekt | Voer `setup.sql` opnieuw uit (of enkel de `grant`-regel) |
| `Anonymous sign-ins are disabled` | Anoniem inloggen staat uit | Stap 3.1 |
| `Request rate limit reached` op gsm's | Limiet van anonieme logins | Stap 3.2: verhoog de limiet |
| Stemmen lukt, maar de balken bewegen niet | Realtime staat niet aan voor de tabel | Voer de regel `alter publication supabase_realtime add table public.votes;` uit |
| QR-code verschijnt niet | Script geblokkeerd | Herlaad; de URL onder de QR werkt ook gewoon |

## Plan B (als de wifi faalt)
- Zet een **hotspot** op met je gsm voor je laptop.
- Neem vooraf een **schermopname** van een volledige test (Win + Alt + R op Windows).
- Zet screenshots van de demo als backup in je slides.

---

## Eigen ervaring: noteer dit tijdens het bouwen
Je lectoren beoordelen "je deelt je eigen ervaring". Noteer eerlijk:
- Hoe lang duurde de setup echt?
- Wat ging vlot? (bv. de API die vanzelf bestaat)
- Waar liep je vast? (bv. rate limit, RLS-fout, realtime die niet werkte)
- Hoe lang zou dit geduurd hebben met Spring Boot (controller, service, repository, security, websockets, hosting)?
