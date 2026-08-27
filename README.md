# Majaara KPI Dashboard | لوحة مؤشرات الأداء

Bilingual (English / العربية) KPI dashboard implementing the official Majaara KPI system for both departments and all four scorecards:

| Scorecard | Max pts | Department |
|---|---|---|
| Sales Representative | 100 | Sales |
| TeleSales Representative | 105 | TeleSales |
| Sales Leader | 110 | Sales |
| TeleSales Leader | 75 | TeleSales |

Data lives in a **Supabase cloud database**, so daily entries are permanent and available for long-term analysis from any PC. Runs directly in the browser, and can be deployed free on GitHub Pages.

> **Note on access:** this setup uses open (anon) access — anyone with the public URL and the anon key can read/write data. Fine for an internal/low-sensitivity tool or demo. See the Security note below before publishing to a public URL.

---

## Files

| File | Purpose |
|---|---|
| `index.html` | **Open-access** dashboard (works immediately with the anon key, no login) |
| `index_auth.html` | **Login + signup** version (requires Supabase Auth; protected data) |
| `supabase_setup_full.sql` | Tables with **open (anon)** RLS — use with `index.html` |
| `supabase_setup_auth.sql` | Tables with **authenticated-only** RLS — use with `index_auth.html` |
| `supabase_setup.sql` | Old Sales-only reference schema (superseded) |
| `Webapp_Usage_Guide.docx` | Arabic usage guide for the web app |
| `KPI_Scorecard.xlsx` / `tools/gen_excel.py` | Legacy Excel reference (optional) |

> **Two versions.** Pick one:
> - **No login** → use `index.html` + `supabase_setup_full.sql`.
> - **With login** → use `index_auth.html` + `supabase_setup_auth.sql`.

---

## Setup (one time, ~10 minutes)

### 1. Create the Supabase project
1. Go to [supabase.com](https://supabase.com) → **Sign up** (free).
2. **New project** → name `majaara-kpi`, set a password, choose a region → **Create**. Wait ~2 min.

### 2. Create the tables — pick your version
Use the SQL that matches the dashboard version you chose:

- **No login (`index.html`)** → run **`supabase_setup_full.sql`** (open anon access).
- **With login (`index_auth.html`)** → run **`supabase_setup_auth.sql`** (authenticated-only access).

Either way: **SQL Editor** → **New query** → paste contents → **Run** → "Success".

**If you have the login version, you must also:**
1. **Authentication → Providers** → enable **Email**. To keep it controlled, turn **OFF** "Allow new users to sign up" (then add accounts yourself from the dashboard), or leave it ON if you want self-signup.
2. **Authentication → Users** → **Add user** to create accounts (or let team members sign up via the app).
3. Because email confirmation is on by default, new users must click the confirmation email before their first login.

### 3. Get your credentials
1. **Project Settings** (gear) → **API**.
2. Copy **Project URL** (`https://abcd1234.supabase.co`).
3. Copy the **anon public** key (`eyJ...`). Do **not** use `service_role`.

---

## Deploy for free on GitHub Pages

1. Put your files (e.g. `index.html` **or** `index_auth.html`, plus the `.sql`s/docs) in a GitHub repo:
   ```
   git init
   git add .
   git commit -m "Majaara KPI dashboard"
   git branch -M main
   git remote add origin https://github.com/<you>/majaara-kpi.git
   git push -u origin main
   ```
2. On GitHub: repo → **Settings** → **Pages** → Source: **Deploy from a branch** → branch `main`, folder `/ (root)` → **Save**.
3. Your site: `https://<you>.github.io/majaara-kpi/` → if you named the auth version differently (e.g. `index_auth.html`), it's at `.../index_auth.html`.

> Free GitHub Pages sites are **public**. With `index.html` (open access) anyone with the URL + anon key could read/edit data — fine for low-sensitivity/demo. With `index_auth.html` the data is protected because the RLS requires login.

### First launch in the browser
1. Open the site (or double-click the HTML file locally).
2. **Connect Database** dialog → paste **Project URL** + **anon key** → **Test** → **Save**.
3. `index.html` → dashboard loads directly. `index_auth.html` → **sign in** (or sign up) appears; log in to see data.

---

## First steps

### Add your teams (Employees tab)
Add each person once with monthly targets, department (Sales / TeleSales) and role (Rep / Leader):
- Sales Rep: sales target (e.g. 20,000), meetings target (35), target cycle days.
- TeleSales Rep: daily call target (50/day), meeting/conversion targets.
- Leader: team sales target and team meetings target.

Suggested seed (adjust as needed):

| Name | Department | Role | Sales target | Meetings | Daily calls |
|---|---|---|---|---|---|
| Abd El Rahman Taha | Sales | Leader | 20,000 | 35 | – |
| Salma Mohamed | TeleSales | Rep | – | 35 | 50 |
| Marwa Ragab | TeleSales | Rep | – | 35 | 50 |
| Rahma El Sayed | TeleSales | Rep | – | 35 | 50 |
| Samantha Sameh | TeleSales | Rep | – | 35 | 50 |

> Alternatively insert employees directly with SQL (see `INSERT` at the bottom of `supabase_setup_full.sql`).

### Daily workflow
1. **Daily Entry** tab → employee + date → fill numbers → **Save Entry**.
   - *Sales Rep:* sales, meetings, deals, cycle days, rating, CRM checkbox.
   - *TeleSales Rep:* calls, cold/warm/converted leads, response time (min), CRM %, rating.
   - *Leader:* team sales, meetings led, team totals, members achieving goals, CRM status & initiative status dropdowns.
2. **Scorecards** tab → month + employee → **Calculate** (total ring, rating badge, per-KPI tiers & points).
3. **Dashboard** tab → staff, recent entries, quick stats.
4. **Analysis & Export** tab → trend chart, monthly ranking, **Export Excel**, **Backup JSON** (monthly).

---

## Scoring rules (as per the official document)

Tiers implemented verbatim from the PDF:

- **Sales Rep (100 pts):** revenue (max 40; "≥115%" tier awards 40 though section caps at 35), meetings (20), closure rate (20), cycle efficiency (15), CRM (10), CSAT (10).
- **TeleSales Rep (105 pts):** conversion (30), cold leads (20), warm leads (20), response time (10), daily activities (10), CRM (5), CSAT (10).
- **Sales Leader (110 pts):** team goal (30), meetings (20), member development (20), team closure (15), CRM tools (15), initiatives (10).
- **TeleSales Leader (75 pts):** team goal (30), member development (20), time management (10), management tools (5), initiatives (10).

Rating bands differ per department/role (`ratingFor` in `index.html`); ambiguous-source interpretations are documented inline in the scoring engines.

---

## Security note

Two versions ship in this repo:

- **`index.html` — open anon access.** Reads/writes Supabase directly with the public anon key; **no login**. Simplest option, fine when the data is low sensitivity/demo and you trust only team members will open the URL.
- **`index_auth.html` — login + signup.** Users must sign in (Supabase Auth). Data is locked via `supabase_setup_auth.sql` (RLS `to authenticated`), so public visitors with the anon key get nothing. Email confirmation is on by default in Supabase.

If you switch versions, re-run the matching SQL file (both drop the old policies, so re-running replaces them safely).

Do **not** use the `service_role` key in the app — it bypasses all RLS.
