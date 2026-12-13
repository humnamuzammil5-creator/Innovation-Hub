# Code walkthrough for the viva

## How one request travels

`React page` → `Axios (src/api/client.js, adds the JWT)` → `Express route` → `middleware/auth.js` → `controller` → `PostgreSQL` (+ `MongoDB` event) → JSON → React.

AI evaluation: `AIAnalytics.jsx` → `POST /api/predict/readiness` → `predictController.js` → `POST :8000/predict` → `model.py` → saved in `ai_evaluations` and `telemetry_logs`.

## Where things are

| Topic | File |
|---|---|
| Exact error strings | `backend/utils/messages.js` |
| Tables and constraints | `backend/models/schema.sql` |
| MongoDB model | `backend/models/TelemetryLog.js` |
| JWT check, roles, admin guard | `backend/middleware/auth.js` |
| Register / login, bcrypt | `backend/controllers/authController.js` |
| Ventures and ownership | `backend/controllers/ventureController.js` |
| Voting in a transaction | `backend/controllers/voteController.js` |
| Skill match formula | `backend/utils/scoring.js` |
| AI scoring | `ai-service/model.py` |
| Screens | `frontend/src/pages/` |

## How the AI score works

1. **Text model.** `TfidfVectorizer` (single words and word pairs) turns the pitch into numbers. `Ridge` regression, trained at start-up on `data/pitch_dataset.csv` (600 rows), predicts a score.
2. **Structure checks.** Length, sentences, coverage of problem / solution / market / business model, numbers and metrics, traction, technology terms and milestone quality.
3. **Blend.** `0.75 × structure + 0.25 × text model`.
4. **Founder inputs** (team, budget, prototype, validation, timeline) nudge the result by a few points.
5. **Limits.** A pitch under 25 words is held between 25 and 44. The result never exceeds 95.

Advice is produced from whichever checks are weak. The sub-scores and growth timeline are formulas over the same features.

**Say this honestly if asked:**
- The training dataset is **synthetic**: written sentence banks labelled by rules (`build_dataset.py`). It is not real investor data.
- Most of the score comes from the rule-based checks, so it measures how **complete** a pitch is, not whether the business will succeed. Keyword stuffing could raise it.
- The "forecasted" timeline is a projection formula, not a time-series model.
- Future work: collect real pitches rated by mentors and retrain.

## Likely questions

**Why two databases?** PostgreSQL holds related data that needs constraints (users, ventures, votes). MongoDB holds append-only events with varying shapes. If MongoDB stops, the app keeps working without the live feeds.

**How is one vote per user guaranteed?** A `UNIQUE (target_venture_id, voter_identity_id)` constraint. The API turns the database error into 409, so two quick clicks cannot both succeed.

**How are passwords protected?** Only a bcrypt hash (cost 10) is stored.

**What does JWT do?** The server signs the user id at login. Each request sends it as a Bearer token. The user is re-read from the database, so suspension takes effect at once.

**How is SQL injection prevented?** All user values are passed as query parameters (`$1`, `$2`).

**Skill Alignment?** `matched required skills / all required skills × 100`, ignoring case; 0 if none are required.

**What if the AI service is down?** The call has an 8 second timeout; any failure returns 503 with the offline message, and the rest of the app is unaffected.

**Why is the table called `volunteer_shifts`?** It follows the Chapter 4 ERD; each row is one collaboration request and its task.
