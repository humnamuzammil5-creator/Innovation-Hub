# The Innovation Hub

Startup incubation portal with AI pitch evaluation, volunteer skill-matching and community validation.
BSCS Final Year Project, University of Lahore.

| Folder | Technology | Port |
|---|---|---|
| `frontend/` | React, Tailwind, Axios, Recharts (Vite) | 5173 |
| `backend/` | Node.js, Express, JWT, bcrypt | 5000 |
| `ai-service/` | Python FastAPI, scikit-learn, pandas, NumPy | 8000 |
| PostgreSQL | main relational data | 5432 |
| MongoDB | `telemetry_logs` event stream | 27017 |

## 1. Install these first (Windows 10/11)

1. **Node.js 20.19 or newer (LTS)**: https://nodejs.org
2. **Python 3.11, 3.12 or 3.13**: https://www.python.org/downloads/ (tick **Add python.exe to PATH**)
3. **PostgreSQL 16**: https://www.postgresql.org/download/windows/ (remember the `postgres` password you choose)
4. **MongoDB Community Server**: https://www.mongodb.com/try/download/community (keep **Install as a Service** ticked)

## 2. One-time setup

1. Unzip the project, for example to `C:\Projects\innovation-hub`.
2. Double-click **`setup.bat`**. It installs all packages and creates the `.env` files.
3. Open `backend\.env` in Notepad and put your PostgreSQL password in `DATABASE_URL`:
   `postgresql://postgres:YOUR_PASSWORD@127.0.0.1:5432/innovation_hub`
   (if the password contains `@`, `#`, `:` or `/`, write it URL-encoded, e.g. `@` as `%40`).
   Also change `JWT_SECRET` to any long random text.

## 3. Run

1. Double-click **`start.bat`**. Three windows open (AI, API, web).
2. The first time only, open a terminal in `backend` and run `npm run seed`
   (it creates the database and tables, and loads demo data).
3. Open http://localhost:5173

> `npm run seed` **deletes and recreates** all data. Use it to reset before a demo.

### Manual start (instead of the .bat files)

```bat
:: Terminal 1
cd ai-service
py -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python -m uvicorn main:app --port 8000

:: Terminal 2
cd backend
npm install
copy .env.example .env
npm run seed
npm start

:: Terminal 3
cd frontend
npm install
copy .env.example .env
npm run dev
```

## Demo accounts

| Role | Email | Password |
|---|---|---|
| Admin | admin@innovationhub.pk | Admin@123 |
| Founder | ayesha@innovationhub.pk (also bilal@, hira@, usman@) | Founder@123 |
| Volunteer | sara@innovationhub.pk (also hamza@, mariam@, ali@) | Volunteer@123 |
| Suspended | suspended@innovationhub.pk | Volunteer@123 |
| Pending verification | zain@innovationhub.pk | Volunteer@123 |

## Demo script for the specification strings

| Requirement | What to do | Result |
|---|---|---|
| FR-01 | Sign up with `ayesha@innovationhub.pk` | Email already registered under another account |
| FR-02 | Log in with a wrong password / as the suspended user | Invalid Email or Password / Account Disabled - Contact Hub Support |
| FR-03 | Marketplace: search `zzzz` | No Active Ventures Found Matching Criteria |
| FR-04 | Add Listing: submit an empty form | Field errors |
| FR-05 | As Bilal, open CropSense AI, add `/edit` to the address, press Save Changes | Access Denied (tampering alert logged) |
| FR-06 | My Listings: Delete | Confirm Deletion / Cancel, then ARCHIVED |
| FR-07 | Visit `http://localhost:5173/ventures/abc` | Requested Profile Unavailable |
| FR-08 | As Sara, press Endorsed on CropSense AI | Endorsement already registered for this project |
| FR-09 | Close the AI window, then Execute Evaluation | AI Engine Offline - Analysis Delayed |
| FR-10 | Call an admin API with a non-admin token (see below) | 403, `SECURITY_BREACH` in the audit log |

FR-10 from PowerShell:

```powershell
$login = Invoke-RestMethod -Method Post http://localhost:5000/api/auth/login -ContentType 'application/json' -Body '{"email":"sara@innovationhub.pk","password":"Volunteer@123"}'
Invoke-RestMethod http://localhost:5000/api/admin/metrics -Headers @{ Authorization = "Bearer $($login.token)" }
```

## Automated checks

With the AI service and API running, in `backend`:

```bat
npm run seed
npm run test:api
:: stop the AI window, then:
node scripts/acceptance.js --ai-offline
:: reset the data afterwards
npm run seed
```

## Business rules

- New accounts start as `PENDING_VERIFICATION`. They can use the app; an admin presses **Verify**.
- New listings start as `PENDING_REVIEW` (or `DRAFT`). Only `VERIFIED` listings appear in the Marketplace.
- Editing a `FLAGGED` listing sends it back to review.
- A vote gives the venture +10 trust, its founder +10 points and the voter +5 points.
- An approved collaboration gives the volunteer +20 points; a completed one +30.
- Levels: Explorer (0), Contributor (50), Innovator (150), Trailblazer (300).

## Troubleshooting

| Problem | Fix |
|---|---|
| `password authentication failed` | Correct the password in `backend\.env` |
| `ECONNREFUSED ...5432` | Start the `postgresql-x64-16` service (Win+R, `services.msc`) |
| Live event log is empty, "MongoDB not reachable" | Start the `MongoDB` service, then restart the API |
| `py` is not recognised | Reinstall Python with "Add to PATH" |
| Port already in use | Close the old windows, or change the port in the matching `.env` / command |

---

## Single-website deployment (Docker)

One container runs everything: the Express server serves the built React app **and** the `/api`, and the Python AI service runs inside it on port 8000.

You only need a PostgreSQL database (Neon/Supabase/Render) and, optionally, MongoDB Atlas.

Environment variables for the container:

| Variable | Value |
|---|---|
| `DATABASE_URL` | your PostgreSQL connection string |
| `JWT_SECRET` | a long random string |
| `MONGO_URI` | optional, MongoDB Atlas string |
| `PORT` | set automatically by most hosts (default 5000) |

On first start the tables and demo data are created automatically if the database is empty.

Test locally: `docker build -t innovation-hub .` then
`docker run -p 5000:5000 -e DATABASE_URL=... -e JWT_SECRET=... innovation-hub` and open http://localhost:5000
