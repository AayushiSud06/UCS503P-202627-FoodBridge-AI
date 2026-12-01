# Week 1

**Period:** Week of 17 August 2026 (entry recorded on 19 August 2026)

## Objective

Set up the UCS503P project repository and establish the initial
documentation and deployment workflow for the FoodLink project.

## Work Completed

- Finalized the FoodLink project idea.
- Forked the UCS503P master repository.
- Configured GitHub Pages.
- Verified the documentation CI/CD workflow.
- Started planning the project architecture and feature scope.

## Technical Decisions

The project will initially focus on a college/community-level food
redistribution workflow involving donors, recipient organizations,
volunteers, and administrators.

## Issues Encountered

Initially, the GitHub Pages deployment branch was not visible.
The documentation workflow was triggered through a repository commit,
after which the GitHub Pages deployment was successfully configured.

## Next Steps

- Finalize project requirements.
- Define system architecture.
- Prepare the project proposal.
- Establish team development workflow.

# Week 2

**Period:** Week of 24 August 2026 (entry recorded on 24 August 2026)

## Objective
To design the logistics and administration side of FoodLink.

## Work Done
- Designed the Volunteer dashboard and pickup-task interface.
- Defined the delivery workflow:
  Accept → Pick Up → Deliver → Complete.
- Designed the Admin dashboard with platform statistics.
- Defined the donation status lifecycle:
  ACCEPTED → VOLUNTEER_ASSIGNED → PICKED_UP → DELIVERED → COMPLETED.

## Ideation
We discussed assigning volunteers only based on distance. We identified
that availability, workload, pickup deadline, and capacity may also need to
be considered.

## Problems Faced
Volunteer assignment could become complex if multiple donations and
volunteers are active simultaneously.

## Solution
We planned a multi-factor assignment mechanism that can later be optimized
using algorithms/ML.

## Outcome
The Volunteer and Admin workflows were finalized.

## Learning
Writing the lifecycle down as a fixed sequence of states made each role's
responsibility clear. It also showed where problems could appear when
several people act on the same donation at the same time.

## Next Steps
Implement pickup status changes, map/route representation, and the Admin
dashboard.

# Week 3

**Period:** 31 August – 1 September 2026

## Objective
To build the core of the backend: the data model, the donation lifecycle,
authentication and the first access rules, together with integration
tests.

## Work Done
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

## Ideation
In Week 2 we had planned a multi-factor volunteer assignment. For the
prototype we followed the proposal's simpler workflow instead: once a
recipient accepts a donation, a volunteer claims the pickup. The
map/route idea was also not built; the backend works with straight-line
distances only.

## Problems Faced
SQLite does not keep time zones. It stored deadlines without an offset,
and the browser then read them as local time, which would show the wrong
pickup deadlines.

## Solution
We added a custom column type (`UtcDateTime`) that stores every time in
UTC and attaches UTC again when the value is read back.

## Outcome
The backend supported the whole lifecycle from posting to completion,
with role checks, a status history and integration tests.

## Learning
Keeping the lifecycle rules as data (tables of allowed moves) instead of
scattered `if` statements made them easy to read, easy to test and, later,
easy to draw in the UML activity diagram.

## Next Steps
Make sure that two volunteers cannot claim the same pickup at the same
moment.

# Week 4

**Period:** 2 – 4 September 2026

## Objective
To make the volunteer claim safe when two requests arrive together, and to
correct how lifecycle status, deadlines and verification appear on the
screens, following the QA review of 2 September.

## Work Done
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

## Ideation
For overdue donations, the screen only adds a label instead of expiring
the donation itself. Expiring a donation is the server's decision, and the
client should never invent a status the server did not report.

## Problems Faced
The claim had a race condition: two volunteers could both read
"unclaimed" and both assign themselves. Our usual tests could not show
this, because they share one in-memory database connection.

## Solution
Moving the check into the database update itself removed the race. To
test it, we used a temporary file-backed SQLite database, so that two real
connections and two real transactions could compete.

## Outcome
A pickup can only ever have one courier, and the screens show status and
deadlines the way the server reports them.

## Learning
"Check, then write" is not safe when two users act at the same time; the
check has to happen inside the write.

## Next Steps
Fix the volunteer-related problems found by the next health audit.

# Week 5

**Period:** 5 – 8 September 2026

## Objective
To fix the volunteer-side problems found by the health audit of
5 September: the courier list (HA-1), releasing a pickup (HA-2) and
unlimited image size (HA-7).

## Work Done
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

## Ideation
These fixes share one idea: the relationship stored on the donation
decides who can see what, not just the caller's role or whichever field
happens to be filled in.

## Problems Faced
The image limit stopped huge uploads, but it also meant a normal phone
photo could be rejected, because nothing made the photo smaller before it
was uploaded.

## Solution
We kept the limit and noted the side effect instead of ignoring it. It was
confirmed as P1-5 in the 10 September audit and fixed in Week 7 by
resizing photos in the browser.

## Outcome
Courier details are visible only to the parties of a donation, and a
release now really releases the pickup.

## Learning
A fix can create a new problem somewhere else. Writing down the side
effect meant the photo problem was tracked and fixed later instead of
being forgotten.

## Next Steps
Write the use case scenarios for the UML package, and make availability
depend on the pickup deadline.

# Week 6

**Period:** 9 – 10 September 2026

## Objective
To write detailed use case scenarios, and to make availability and the
courier history reflect deadlines and the real delivery state.

## Work Done
- Use case scenarios (9 September): `docs/uml/FoodLink-Use-Case-Scenarios.md`
  and a 19-page PDF with all 24 actor-driven use cases in full template
  form: goal, preconditions, postconditions, main success scenario and
  alternative or exception flows. Each one describes behaviour that the
  implemented routes actually support.
- The scenarios are grouped into account and access, the donation
  lifecycle, matching, standing demand, profiles and monitoring, and
  administration. Each carries a status label, either "Implemented — API
  and portal" or "Implemented — API only" for features that have no screen
  yet, and each exception flow gives the HTTP status the server really
  returns.
- Overdue donations (10 September): the pool offered to recipient
  organisations now contains only AVAILABLE or MATCHED donations whose
  pickup deadline has not passed. Trying to accept an overdue donation from
  the pool returns a 409.
- Courier history (10 September): a volunteer's history now shows runs that
  are DELIVERED as well as COMPLETED, so a finished delivery no longer
  disappears while it waits for the NGO to confirm receipt. The impact
  count still uses COMPLETED only.
- Tests: `test_available_donations_deadline.py` and
  `test_volunteer_delivery_history.py`, plus frontend tests for the
  available-donations and history screens.

## Ideation
For the courier history we had to decide when a courier's job is "done".
From the courier's side it ends at delivery, while the donation as a whole
ends when the recipient confirms receipt. So the history list and the
impact count use different sets of statuses on purpose.

## Problems Faced
Overdue donations were still offered to recipients, who could accept food
whose safe pickup time had already passed.

## Solution
Availability now depends on the deadline as well as the status, and the
server refuses a late acceptance from the pool.

## Outcome
Recipients only see food that can still be collected in time, and couriers
see their delivered runs straight away.

## Learning
A status on its own does not say whether something is still available;
time matters too. Writing the scenarios from the code also showed us a
pattern we had used across the backend: when someone has the right role
but the record is not theirs, the server answers 404, not 403.

## Next Steps
Fix the race conditions in the other lifecycle transitions, and protect
donors' exact pickup locations from volunteers who have not claimed the
pickup.

# Week 7

**Period:** 12 – 16 September 2026

## Objective
To make every lifecycle transition safe when requests arrive together, to
protect donors' pickup details until a courier claims the pickup, and to
speed up the backend test suite.

## Work Done
- Atomic transitions (12 September): every status change now uses a
  conditional update (`... WHERE id = :id AND status = :from`). If the
  status has already changed, the request gets a 409 and none of its side
  effects are kept. Before this, two kitchens accepting the same donation
  at the same time could both get a 200, even on SQLite. This is tested in
  `test_lifecycle_concurrency.py`.
- Pickup privacy (13 September): a volunteer can still browse every
  unclaimed pickup, but sees only a coarse pickup area (about 1 km) instead
  of the donor's exact pin, address and name until they claim it. The
  courier screens use shared helper functions to show the right version.
- Faster tests (16 September): almost every test registers or logs in, and
  bcrypt hashing at the default cost took over 90% of the suite's run
  time. The tests now hash at bcrypt cost 4 instead of 12, while the
  production code keeps the default.

## Ideation
For pickup privacy we compared hiding unclaimed pickups from volunteers
with showing a coarse area. Showing the area keeps the pool useful for
choosing a run, while the exact address is only needed by the courier who
is actually going.

## Problems Faced
Changing every transition had to keep all of its side effects (counters
and the event history) correct, so a request that loses the race must not
leave half of its changes behind.

## Solution
Each transition's changes happen in one database transaction. If the
conditional update finds that the status has already changed, the request
is refused and none of its changes are saved.

## Outcome
The lifecycle is now safe against concurrent requests, and a donor's exact
address is shared only with the courier who takes the run. The backend
suite had 495 passing tests at the time of the mid-term report.

## Learning
Concurrency bugs do not show up in normal testing; they have to be
reproduced on purpose with real parallel connections.

## Next Steps
The expiry sweep still writes EXPIRED without the same condition and has
to be run manually; both are recorded as P3 work.
