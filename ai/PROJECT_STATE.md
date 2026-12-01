# PROJECT_STATE — FoodLink / FoodBridge-AI

> Compressed project memory. Companions: `ARCHITECTURE.md` (how it is built), `TASKS.md`
> (what is left, prioritised), `DECISIONS.md` (why it is built that way).
> **Last verified: 2026-09-13, `master` at `c043051` plus the uncommitted Task 46 (P2-4)
> changes.** The full health audit of 2026-09-10 ran against `640af0c`. This file
> describes the present; how the project got here is in git history and `DECISIONS.md`.

## What this project is

A coordination platform for redistributing surplus food. A donor posts surplus with a
pickup pin and an absolute deadline; the server ranks nearby **admin-verified** recipient
organisations with an explainable weighted score; a recipient accepts; a volunteer courier
claims, collects and delivers; the recipient confirms receipt. Every transition is stamped
server-side into an append-only ledger (`status_events`), which is what makes the
platform's metrics evidence rather than self-report.

Course project (UCS503P 2026-27 ODD). Four roles: `donor`, `ngo`, `volunteer`, `admin`.
`donor`, `ngo` and `volunteer` are **self-signup**; `admin` only via CLI or another admin.

⚠️ **The name says "AI" but the matcher is a transparent weighted-sum heuristic, not a
learned model** (D-05). Never describe it as ML. The rename away from "FoodLink AI" is
separate, undecided work.

## Health verdict (audit 2026-09-10)

- **No P0.** No authentication bypass, no role escalation, no data corruption in ordinary
  sequential use; every core lifecycle path works end to end (331 backend tests, and seven
  audit reproductions run against the real app).
- **Five P1s**, all confirmed by reproduction or direct code reading — see `TASKS.md` → P1:
  1. ✅ Self-registered, **unverified** accounts read every open donation's exact donor pin,
     address text and donor name. The `ngo` half is fixed by Task 37 (`c65c65f`, D-53): the
     open pool now requires a verified organisation. The `volunteer` half is fixed by
     Task 41 (`d34190c`, D-57): a courier still browses every unclaimed
     pickup but reads a coarse ~1 km `pickupArea` instead of the pin, address and donor
     until their claim binds the run to them.
  2. ✅ `Recipient.is_verified` used to survive the organisation editing its own name and
     coordinates. Fixed by Task 38 (`be831b8`, D-54): a real change clears it until an
     administrator verifies again.
  3. ✅ Every lifecycle transition except the courier claim used to be read-then-write, and
     raced on SQLite too — two kitchens accepting together both got `200`. Fixed by Task 39
     (`3d6f8f8`, D-55): every status write is now a conditional UPDATE, so the loser gets a
     409 and its side effects roll back.
  4. ✅ A donor's cancellation used to count against the kitchen's reliability. Three
     accept→cancel cycles took a kitchen from the 85 prior to 0, and a donor could cancel
     food already `PICKED_UP`. Fixed by Task 42 (`354874c`, D-58). A cancellation now
     takes the acceptance back out, in the same transaction and after the conditional status
     write, whether a donor cancels before `PICKED_UP` or an admin cancels (from `PICKED_UP`
     too). A donor gets 409 from `PICKED_UP`.
  5. ✅ Phone photos used to break donation creation: the 256 KiB `image_url` cap had no
     client-side resize, so a typical photo was a 422. Fixed by Task 40 (`692266b`,
     D-56): both create screens resize to 1280 px and re-encode as JPEG before the data
     URL is built — measured in a browser, 3.46 M characters down to 220 k.
- **No P1 remains.** None of the five needed a schema change.

## Current status

| Area | State |
|---|---|
| Backend API | ✅ 5 routers, 6 tables, full 9-state lifecycle, role/ownership/lifecycle/trust gates. A donor cancels only before `PICKED_UP`; donor and admin cancellations are neutral to reliability (D-58). Submitted donation, status-note and requirement text bounded at the schema; `beneficiaryCount` ≥ 0 (D-60). An explicit PATCH `null` clears a nullable column and leaves a NOT NULL one alone, never a 500 (D-61). ⚠️ an admin `ACCEPTED → EXPIRED` still leaves the acceptance counted (P3); account/organisation profile text still unbounded (P2-2); no exception handler, so any other unhandled 500 is bodiless and reads as an outage (P2-3) |
| Matching | ✅ 5-criterion weighted sum (D-05, D-42); requirements break ties and add a reason, never move a score (D-52); non-owners get blurred distances (D-45, D-47). ⚠️ `HA-3a` membership oracle is rate-limited, not closed (D-59) |
| Frontend web | ✅ 4 role portals on the live API; interface-honesty pass complete (D-31…D-40, D-48); the audit's residual P2-4 copy removed (Task 46, `e588b35`) |
| Frontend mobile | ✅ `/m/*` screens exist; the header names the signed-in account, not a seeded org (Task 46). The camera create flow submits only donor-entered values, the photo an optional attachment that is not read; the donor profile shows the signed-in account (Task 47, uncommitted). ⚠️ reachable only by typing the URL (`useIsMobile` unused, D-20) |
| Auth | ✅ JWT HS256 (12 h, `localStorage`), user row re-read every request, fail-closed signing key, login/register rate-limited per IP; a donor's donation creation limited to 10/h per account and 30/h per IP, with admins exempt (D-59). All limits are process-local. No revocation, no CSP. An `ngo` reads the open pool only when verified (D-53); a real name/coordinate edit clears verification (D-54) |
| Concurrency | ✅ every lifecycle status write is a conditional UPDATE — the courier claim (D-28) and every other transition (D-55). ⚠️ the expiry sweep writes `EXPIRED` unguarded (P3) |
| Donation photos | ✅ resized to 1280 px and re-encoded as JPEG in the browser before the data URL is built (D-56); the server keeps the 256 KiB cap and now also checks the shape. ⚠️ still stored inline in the row — object storage is unbuilt |
| Donor privacy | ✅ a courier browses every unclaimed pickup but reads a coarse `pickupArea` rather than the pin, address or donor until they claim it (D-57); `matchScore`/`distanceKm` already reader-scoped (D-47). ⚠️ `description`, `imageUrl` and event notes are bounded (D-56, D-60) but not scoped |
| Backend tests | ✅ **495 passed** (~7 min, bcrypt-bound), 27 files |
| Frontend tests | ✅ **164 passed** over 20 files; `tsc --noEmit` and `vite build` clean. ⚠️ `npm run lint` is dead (no eslint installed) |
| CI | ✅ backend `pytest` + `alembic upgrade head && alembic check`; frontend `npm test` + `npm run build` |
| Migrations | ✅ Alembic, one revision `ae4636b1e6d4`; `alembic check` clean; applied in the app lifespan |
| Deployment | ❌ none of any kind |

⚠️ **Local development needs one env var**: `FOODLINK_SECRET_KEY` or
`FOODLINK_DEV_INSECURE_SECRET=1`, for the backend, the CLI **and** `alembic`.
`Start_FoodLink.bat` sets the dev flag. Tests set their own key in `conftest.py`.

## Recently completed (newest first)

| Commit | Work | Decision |
|---|---|---|
| 1 Dec 2026 | Final report `project-report-final/` (35 pp: the mid-term report extended, TIET class with `openany`); sequence, state chart, object and deployment diagrams `docs/uml/diagrams/04…07-*.puml`. Docs only; no code change | — |
| uncommitted | Task 47 — P2-4 mobile residue: phone create flow's scripted photo "read" and fixed submitted values replaced by a donor-entered form; phone donor profile's seeded email and initials replaced by the account's | D-31 |
| `e588b35` | Task 46 — P2-4: mobile header's seeded org names, donor create page's "Future Intelligence" note, "AI matching" subtitle and Thapar demo preset, and "AI-assisted" in `index.html`/README removed | D-31 |
| `c043051` | Task 45 — P2-3 (null half): an explicit PATCH `null` no longer 500s; it clears a nullable column and leaves a NOT NULL one alone | D-61 |
| `7764e06` | Task 44 — P2-2 (donation/requirement half): submitted text bounded at the schema; `beneficiaryCount` ≥ 0 | D-60 |
| `b583213` | Task 43 — P2-1: donation creation rate-limited per donor account and per IP; admins exempt | D-59 |
| `354874c` | Task 42 — P1-4: donor (pre-pickup) and admin cancellations are neutral to reliability; no donor cancel after pickup | D-58 |
| `d34190c` | Task 41 — P1-1b: a courier reads a coarse pickup area until they claim | D-57 |
| `692266b` | Task 40 — P1-5: donation photos resized and re-encoded before upload | D-56 |
| `3d6f8f8` | Task 39 — P1-3: every lifecycle status write is a conditional UPDATE | D-55 |
| `be831b8` | Task 38 — P1-2: a real name/coordinate change voids an organisation's verification | D-54 |
| `c65c65f` | Task 37 — P1-1a: unverified NGOs excluded from the open donation pool | D-53 |
| `640af0c` | Task 36 — requirement-aware ranking: tie-break + reason line, score untouched | D-52 |
| `ca8bef6`, `df74466` | Task 35 — admin Analytics "Future Intelligence" section and component removed | D-48 |
| `cb65f38` | Task 34 — admin dashboard "Intelligence Roadmap" removed | D-48 |
| `db000d9` | Task 33 — "ML Architecture Roadmap" note removed from the recipient match panel | D-48 |
| `a58a914` | Task 32 — courier history shows `DELIVERED` as well as `COMPLETED` | D-51 |
| `2ce3d71` | Task 31 — overdue donations leave the recipient offer pool; overdue accept is 409 | D-50 |
| `f863a94` | Task 30 — login page redesign, no demo credentials | D-49 |
| `6961555` | Task 29 — landing page is a product page (no course IDs, roadmap, dead links) | D-48 |
| `ed5d069`, `d5a6b68` | UML diagrams and use-case scenarios under `docs/uml/` (docs only) | — |
| `d611424` | Task 28 — `DonationOut.matchScore`/`distanceKm` reader-scoped; `npm test` added to CI | D-47 |
| `8cbb736` | Task 27 — retired requirements readable by their owner and reopenable | D-46 |
| `883bcee` | Task 26 — `/matches` distances blurred for non-owners | D-45 |
| `e72d4c2` | Task 25 — donor needs board; `GET /requirements` role-scoped | D-44 |
| `9b11353`, `f33aeae`, `a9f190b`, `e7032ea` | Tasks 24–21 — landing figures removed, frontend test harness, matcher size criteria, courier roster scope + release fix + image cap | D-41…D-43 |

Earlier milestones: the interface-honesty pass I-1…I-9 (`e8a8178` → `c274e99`, D-32…D-40),
lifecycle write authorization (`551c96d`, `efd5fd8`, D-34/D-35), and the hardening sequence
— signing key and Alembic (`3e1e168`), donation read scope (`ea0f499`), CI (`e47bd86`),
recipient read scope (`16497ea`), auth rate limiting (`91544e3`), atomic courier claim
(`e919f7b`), requirement lifecycle (`1181adb`), frozen-vs-live match score (`23c27f4`).

## Audits on record

- QA audit, 2026-09-02, against `23c27f4` — interface claims the system could not honour
  (`QA-n`); all resolved except I-10/I-11 residue.
- Health audit, 2026-09-05, against `c274e99` — `HA-1`…`HA-8`; all fixed except `HA-3a`,
  which is now rate-limited (D-59) but not closed.
- **Health audit, 2026-09-10, against `640af0c`** — this snapshot; findings are the P-ids in
  `TASKS.md`, with a status table for every earlier finding.

## Immediate next step

Every P1 from the 2026-09-10 audit is fixed and committed; the current focus is P2. P2-1,
P2-2's donation half and P2-3's null half are committed (`b583213`, `7764e06`, `c043051`).
Task 46 (P2-4 copy) is committed (`e588b35`). Review Task 47 (P2-4 mobile residue,
uncommitted): frontend only, held by submission and identity tests. After it: P2-2's profile
half (mirrors the columns, no decision needed), P2-3's exception-handler half, P2-5, P2-6.

## Conventions worth preserving

- Wire format is camelCase, Python snake_case (`alias_generator=to_camel`); grepping
  `food_name` misses `foodName`.
- Error `detail` strings are sentences for humans; the frontend shows them verbatim.
- Authorization scopes are WHERE clauses returned by `_readable_by`-shaped helpers, and
  denial on a read is a 404 (donations) or an empty list (directories), never a 403 that
  confirms existence.
- Test names are sentences describing a property. Code comments explain *why*.
- Nothing in the UI may claim a capability the system lacks (D-31); no invented figures.
- **Keep these four files short.** Record the present state, not a diary; put rationale in
  `DECISIONS.md` once.
