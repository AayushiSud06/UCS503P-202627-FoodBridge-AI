# Week 3 : Admin backend, infrastructure, access control and location privacy

**Period:** 31 August – 6 September 2026

This was the project's busiest week (46 commits), recorded as three entries.

## Entry 1 — 31 August to 1 September 2026

### Objective
To build the administration side of the backend and the project's
infrastructure: safe configuration, database migrations, continuous
integration and the documentation used to guide development.

### Work Done
- Admin features in the backend: managing user accounts, verifying
  recipient organisations and running the deadline expiry sweep. The first
  administrator can only be created from the command line
  (`python -m foodlink.cli create-admin`); later ones are added by an
  existing admin.
- Platform metrics (`GET /api/metrics`), calculated from the history of
  status changes: median time-to-claim, median handover time, rescue rate
  and expiry-loss rate, which are the measures named in the proposal.
- The CSR funding idea from Week 2 was not included in the final proposal
  or in the code. The admin side concentrated on measuring the food
  workflow itself.
- Signing key (1 September): the server now refuses to start without
  `FOODLINK_SECRET_KEY` (at least 32 characters). For local development
  there is an explicit opt-in, `FOODLINK_DEV_INSECURE_SECRET=1`, which
  prints a warning on every start. The default key that had shipped
  earlier is refused even if someone sets it on purpose.
- Database migrations: replaced `create_all` with Alembic. One initial
  revision describes the schema, and the server brings the database up to
  date automatically at startup.
- Continuous integration: a GitHub Actions workflow with two parallel
  jobs. The backend job runs `pytest` and then `alembic upgrade head` and
  `alembic check`; the frontend job builds the app. It does not deploy and
  uses no secrets.
- Project memory for AI-assisted development: `ai/PROJECT_STATE.md`,
  `ARCHITECTURE.md`, `TASKS.md` and `DECISIONS.md`, a detailed
  `PROJECT_KNOWLEDGE_GUIDE.md`, and `CLAUDE.md` with instructions for an
  AI coding assistant. The documented workflow is that a team member
  reviews the assistant's changes before they are committed.

### Ideation
We compared keeping `create_all` with adding migrations. `create_all` only
creates missing tables and never changes existing ones, so a new column
would silently not appear and the only fix would be deleting the
database. Adding migrations early avoids that before any real data exists.

### Problems Faced
The first CI run failed with TypeScript errors saying that five modules in
`frontend/src/lib` could not be found, even though the app built fine on
our own machines.

### Solution
The Python `.gitignore` template we used had an unanchored `lib/` pattern,
which also matched `frontend/src/lib/`. Those five files (api, adapters,
hooks, time and geo) had never been committed, and git did not even list
them as untracked. We anchored the pattern to the repository root and
committed the files.

### Outcome
The backend had admin and metrics endpoints, the configuration failed
safely, the database schema was under migration control, and CI checked
every push and pull request.

### Learning
CI builds from a clean checkout, so it catches problems that our own
machines hide. A configuration that refuses to start is safer than one
that quietly uses a default secret.

### Next Steps
Limit who can read organisation contact details, add protection against
password guessing, and check who is allowed to change a donation's
status.

## Entry 2 — 2 to 4 September 2026

### Objective
To tighten access control: who can read organisation data, how often
someone can try to log in, and who may change the status of a donation.

### Work Done
- Organisation directory (2 September): `GET /recipients` returns every
  organisation to an admin, only its own row to an NGO, and an empty list
  to donors and volunteers. These rows include a contact person and a
  phone number, so they should not be open to everyone.
- Rate limiting (2 September): at most 30 login attempts per 5 minutes and
  10 registrations per hour from one IP address. We wrote a small
  sliding-window limiter in `ratelimit.py` instead of adding a library. Its
  counters are kept in the server process's memory.
- Status changes (4 September): before this, having the right role was
  enough. Any volunteer could mark another courier's pickup as collected or
  delivered, any NGO could confirm receipt of a donation it never accepted,
  and any donor could cancel another donor's donation. Now these changes
  go through the same read scope as viewing the donation, so an outsider
  gets "404 Donation not found".
- A related hole: a different verified kitchen could "release" a donation
  that another kitchen had accepted and a courier was already carrying, and
  take it over. The release step now requires ownership too.
- Kept the `ai/` documents in line with these changes and recorded the
  findings of the 2 September QA review.

### Ideation
We chose a 404 instead of a 403 for donations someone is not allowed to
see, because a 403 would confirm that the donation exists. For lists, the
answer is simply an empty list.

### Problems Faced
The donor cancel check looked correct when reading the code, but one of
its conditions could never be true, so the ownership comparison never
actually ran.

### Solution
We removed the broken condition and kept ownership in one place, the read
scope. We also checked every edge of the status graph against the role and
ownership rules, which is how the release takeover was found.

### Outcome
Before the fix these requests returned 200; afterwards they return 404.
Tests in `test_lifecycle_authorization.py`, `test_recipient_reads.py` and
`test_rate_limit.py` protect the new rules.

### Learning
A role check answers "what kind of user is this?" but not "is this their
donation?". Both questions are needed.

### Next Steps
Review privacy in the matching results, since distances could reveal where
an organisation is located.

## Entry 3 — 5 September 2026

### Objective
To go through the health audit of 5 September and protect organisations'
locations in the matching results.

### Work Done
- Recorded the audit's findings (HA-1 to HA-8) in the `ai/` documents:
  the courier list was readable by any NGO, a released pickup kept its
  courier, `/matches` leaked coordinates, two size criteria in the matcher
  were faulty, the landing page had invented figures, `image_url` had no
  size limit, and the frontend had no tests.
- Distance privacy in `/matches` (5 September): every viewer still sees
  the ranking of eligible organisations, but only the viewer's own
  organisation is described from its real position. Other organisations
  are scored against coordinates rounded to a 0.01° grid (about 1 km), and
  their exact distance is not returned. Eligibility, such as the 8 km
  limit, is still checked on the real position, so the set of eligible
  organisations does not depend on who is looking.
- Tests: `test_match_distance_privacy.py`.

### Ideation
We could have removed distances for everyone, but then the ranking would
be much less useful. Rounding other organisations' positions keeps the
ranking meaningful without giving away exact locations.

### Problems Faced
By comparing the exact distances returned for several donations, a user
could work out where an organisation is (finding HA-3).

### Solution
The rounding described above. One related gap remains: whether an
organisation appears at all within the 8 km limit still says something
about where it is. This was recorded separately as HA-3a.

### Outcome
Matching results no longer reveal the exact location of other
organisations; donation details followed on 8 September (Week 4).

### Learning
Data can leak through values calculated from it, such as a distance, and
not only through the raw coordinates.

### Next Steps
Prepare UML diagrams of the system for submission, and keep HA-3a on the
list of open issues.
