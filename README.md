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
| `index.html` | The full web dashboard (open in any browser / host on Pages) |
| `supabase_setup_full.sql` | **Use this** — creates tables with open (anon) RLS access |
| `supabase_setup.sql` | Old Sales-only reference schema (superseded) |
| `Webapp_Usage_Guide.docx` | Arabic usage guide for the web app |
| `KPI_Scorecard.xlsx` / `tools/gen_excel.py` | Legacy Excel reference (optional) |

---

## Setup (one time, ~10 minutes)

### 1. Create the Supabase project
1. Go to [supabase.com](https://supabase.com) → **Sign up** (free).
2. **New project** → name `majaara-kpi`, set a password, choose a region → **Create**. Wait ~2 min.

### 2. Create the tables
1. Left sidebar → **SQL Editor** → **New query**.
2. Open `supabase_setup_full.sql`, copy **all**, paste, **Run**. Should show "Success".
3. This creates `employees` + `entries` with open (anon) RLS access.

### 3. Get your credentials
1. **Project Settings** (gear) → **API**.
2. Copy **Project URL** (`https://abcd1234.supabase.co`).
3. Copy the **anon public** key (`eyJ...`). Do **not** use `service_role`.

---

## Deploy for free on GitHub Pages

1. Put `index.html` (plus the `.sql`/README/docs) in a GitHub repo. E.g. from this folder:
   ```
   git init
   git add .
   git commit -m "Majaara KPI dashboard"
   git branch -M main
   git remote add origin https://github.com/<you>/majaara-kpi.git
   git push -u origin main
   ```
   (or create the repo at github.com first and push).
2. On GitHub: repo → **Settings** → **Pages** → Source: **Deploy from a branch** → branch `main`, folder `/ (root)` → **Save**.
3. Wait ~1 minute, then open `https://<you>.github.io/majaara-kpi/`.

> Free GitHub Pages sites are **public** — anyone who finds the URL and has the anon key could read/edit the data. For a low-sensitivity internal tool this is acceptable. If that's a concern, switch the RLS policies in `supabase_setup_full.sql` to `authenticated` and add login instead (see the Security note at the bottom).

### First launch in the browser
1. Open the site (or double-click `index.html` locally).
2. **Connect Database** dialog → paste **Project URL** + **anon key** → **Test** → **Save**.
3. The dashboard loads directly.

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

This version uses **open anon access** — the app reads/writes Supabase directly with the public anon key and there is **no login**. That is the simplest option and works fine when:

- The data is **low sensitivity** (or a demo), and
- You trust that only team members will find/open the URL and key.

If you need to restrict who can see the data, switch the RLS policies in `supabase_setup_full.sql` from `to anon` to `to authenticated`, then:

1. Enable Supabase Auth (Authentication → Providers → Email on; turn off self sign-up).
2. Create user accounts in Authentication → Users.
3. Add a login (email/password) form to the app (the app was originally built with this; ask to re-enable it).

Do **not** use the `service_role` key in the app — it bypasses all RLS.
