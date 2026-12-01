# Week 3 : Backend core, safe courier claims and volunteer fixes

**Period:** 31 August – 6 September 2026

This was the project's busiest week (46 commits), recorded as three entries.

## Entry 1 — 31 August to 1 September 2026

### Objective
To build the core of the backend: the data model, the donation lifecycle,
authentication and the first access rules, together with integration
tests.

### Work Done
- Built the FastAPI backend in `code/foodlink/` with SQLAlchemy 2.0 and
  Pydantic 2. The database has six tables: users, recipients, volunteers,
  donations, status_events and requirements.
- Turned the lifecycle from Week 2 into data. `ALLOWED_TRANSITIONS` lists
  which status may follow which (anything else gets a 409), and
  `TRANSITION_ROLES` says which role may cause each status (otherwise a
  403). The full lifecycle has nine states: AVAILABLE, MATCHED, ACCEPTED,
  VOLUNTEER_ASSIGNED, PICKED_UP, DELIVERED and COMPLETED, plus CANCELLED
  and EXPIRED.
- Every status change adds a row to `status_events` with the old and new
  status, who made the change and a server timestamp. The platform metrics
  are calculated from this history.
- Authentication: passwords are hashed with bcrypt and users get a 12-hour
  JWT token. On every request the server reads the account again and
  ignores the role written in the token, so a suspended account stops
  working immediately. Donors, NGOs and volunteers can sign up themselves;
  administrators cannot.
- Donation read access (1 September): each role sees only the donations it
  should, for example a donor sees only their own. A donation outside a
  user's scope returns the same 404 as one that does not exist.
- 37 integration tests in `test_api.py` and `test_auth_admin.py`, which run
  the full API against an in-memory SQLite database without mocks.

### Ideation
In Week 2 we had planned a multi-factor volunteer assignment. For the
prototype we followed the proposal's simpler workflow instead: once a
recipient accepts a donation, a volunteer claims the pickup. The
map/route idea was also not built; the backend works with straight-line
distances only.

### Problems Faced
SQLite does not keep time zones. It stored deadlines without an offset,
and the browser then read them as local time, which would show the wrong
pickup deadlines.

### Solution
We added a custom column type (`UtcDateTime`) that stores every time in
UTC and attaches UTC again when the value is read back.

### Outcome
The backend supported the whole lifecycle from posting to completion,
with role checks, a status history and integration tests.

### Learning
Keeping the lifecycle rules as data (tables of allowed moves) instead of
scattered `if` statements made them easy to read, easy to test and, later,
easy to draw in the UML activity diagram.

### Next Steps
Make sure that two volunteers cannot claim the same pickup at the same
moment.

## Entry 2 — 2 to 4 September 2026

### Objective
To make the volunteer claim safe when two requests arrive together, and to
correct how lifecycle status, deadlines and verification appear on the
screens, following the QA review of 2 September.

### Work Done
- QA review (2 September): the team went through the screens looking for
  claims the system could not honour. It led to a rule we followed for the
  rest of the project: interface text must be true of the running system,
  and anything planned must be labelled as planned.
- Courier claim (2 September): the claim is now a single conditional
  database update that assigns the volunteer only if the donation is still
  in the expected status and has no other courier. If no row was updated,
  the volunteer lost the race and gets a 409.
- NGO accepted-donations screen (4 September): the courier status shown
  is now based on the donation's status, not on whether a volunteer's name
  happens to be filled in.
- Status timeline (4 September): when the pickup deadline has passed and
  the food has not been collected, the current step is marked "Overdue".
  This is only a label; it does not change the status.
- Removed claims about certification, compliance and hygiene checks that
  the platform does not perform. "Verified" is now used only for recipient
  organisations, and only when an admin has actually verified them.

### Ideation
For overdue donations, the screen only adds a label instead of expiring
the donation itself. Expiring a donation is the server's decision, and the
client should never invent a status the server did not report.

### Problems Faced
The claim had a race condition: two volunteers could both read
"unclaimed" and both assign themselves. Our usual tests could not show
this, because they share one in-memory database connection.

### Solution
Moving the check into the database update itself removed the race. To
test it, we used a temporary file-backed SQLite database, so that two real
connections and two real transactions could compete.

### Outcome
A pickup can only ever have one courier, and the screens show status and
deadlines the way the server reports them.

### Learning
"Check, then write" is not safe when two users act at the same time; the
check has to happen inside the write.

### Next Steps
Fix the volunteer-related problems found by the next health audit.

## Entry 3 — 5 September 2026

### Objective
To fix the volunteer-side problems found by the health audit of
5 September: the courier list (HA-1), releasing a pickup (HA-2) and
unlimited image size (HA-7).

### Work Done
- Courier list (`GET /volunteers`): before, any NGO could read the whole
  list of couriers with their phone numbers. Now an admin sees all
  couriers, an NGO sees only the couriers on its own donations, and donors
  and volunteers get a 403.
- Releasing a pickup: when a pickup was released from VOLUNTEER_ASSIGNED
  back to ACCEPTED, the courier stayed attached to it. Now the courier is
  cleared, and the release is not counted as a new acceptance for the
  kitchen.
- Image size: `imageUrl` is now limited to 256 KiB on the server.
- Tests: `test_volunteer_reads.py` and `test_pickup_release.py`, plus new
  cases in `test_courier_claim.py` and `test_api.py`.

### Ideation
These fixes share one idea: the relationship stored on the donation
decides who can see what, not just the caller's role or whichever field
happens to be filled in.

### Problems Faced
The image limit stopped huge uploads, but it also meant a normal phone
photo could be rejected, because nothing made the photo smaller before it
was uploaded.

### Solution
We kept the limit and noted the side effect instead of ignoring it. It was
confirmed as P1-5 in the 10 September audit and fixed in Week 4 by
resizing photos in the browser.

### Outcome
Courier details are visible only to the parties of a donation, and a
release now really releases the pickup.

### Learning
A fix can create a new problem somewhere else. Writing down the side
effect meant the photo problem was tracked and fixed later instead of
being forgotten.

### Next Steps
Write the use case scenarios for the UML package, and make availability
depend on the pickup deadline.
