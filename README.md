# Majaara KPI Dashboard | لوحة مؤشرات الأداء

Bilingual (English / العربية) KPI dashboard implementing the official Majaara KPI system for both departments and all four scorecards:

| Scorecard | Max pts | Department |
|---|---|---|
| Sales Representative | 100 | Sales |
| TeleSales Representative | 105 | TeleSales |
| Sales Leader | 110 | Sales |
| TeleSales Leader | 75 | TeleSales |

Data lives in a **Supabase cloud database** and is **protected by login** (Supabase Auth) — the data is locked down, so the public anon key cannot read or write it. Runs directly in the browser, and can be deployed free on GitHub Pages.

---

## Files

| File | Purpose |
|---|---|
| `index.html` | The full web dashboard (open in any browser / host on Pages) |
| `supabase_setup_full.sql` | **Use this** — creates tables + **locked RLS** (authenticated users only) |
| `supabase_setup.sql` | Old Sales-only reference schema (superseded) |
| `Webapp_Usage_Guide.docx` | Arabic usage guide for the web app |
| `KPI_Scorecard.xlsx` / `tools/gen_excel.py` | Legacy Excel reference (optional) |

---

## Setup (one time, ~10 minutes)

### 1. Create the Supabase project
1. Go to [supabase.com](https://supabase.com) → **Sign up** (free).
2. **New project** → name `majaara-kpi`, set a password, choose a region → **Create**. Wait ~2 min.

### 2. Create the tables (locked down)
1. Left sidebar → **SQL Editor** → **New query**.
2. Open `supabase_setup_full.sql`, copy **all**, paste, **Run**. Should show "Success".
3. This creates `employees` + `entries` **with Row Level Security enabled for authenticated users only** — there are **no anon policies**, so the public anon key cannot access any data.

### 3. Enable Auth + create user accounts
1. Left sidebar → **Authentication** → **Providers** → make sure **Email** is enabled.
2. **Authentication** → **Users** → **Add user** to create each login (email + password).
   - Create one account for yourself (admin) and one for each team member.
3. **Important security setting:** Authentication → **Providers** → turn **OFF** "Allow new users to sign up" so only you can create accounts (otherwise anyone can self-register).

### 4. Get your credentials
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

> Free GitHub Pages sites are **public** — anyone can see the app shell, but they **cannot see your KPI data** because the Supabase RLS only allows logged-in users. This is why the login step matters.

### First launch in the browser
1. Open the site (or double-click `index.html` locally).
2. **Connect Database** dialog → paste **Project URL** + **anon key** → **Test** → **Save**.
3. The **login screen** appears → sign in with the user account you created in Supabase.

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
