# Week 4 : Use case scenarios, deadlines and atomic transitions

**Period:** 7 – 13 September 2026

## Entry 1 — 9 to 10 September 2026

### Objective
To write detailed use case scenarios, and to make availability and the
courier history reflect deadlines and the real delivery state.

### Work Done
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

### Ideation
For the courier history we had to decide when a courier's job is "done".
From the courier's side it ends at delivery, while the donation as a whole
ends when the recipient confirms receipt. So the history list and the
impact count use different sets of statuses on purpose.

### Problems Faced
Overdue donations were still offered to recipients, who could accept food
whose safe pickup time had already passed.

### Solution
Availability now depends on the deadline as well as the status, and the
server refuses a late acceptance from the pool.

### Outcome
Recipients only see food that can still be collected in time, and couriers
see their delivered runs straight away.

### Learning
A status on its own does not say whether something is still available;
time matters too. Writing the scenarios from the code also showed us a
pattern we had used across the backend: when someone has the right role
but the record is not theirs, the server answers 404, not 403.

### Next Steps
Fix the race conditions in the other lifecycle transitions, and protect
donors' exact pickup locations from volunteers who have not claimed the
pickup.

## Entry 2 — 12 to 13 September 2026

### Objective
To make every lifecycle transition safe when requests arrive together, and
to protect donors' pickup details until a courier claims the pickup.

### Work Done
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

### Ideation
For pickup privacy we compared hiding unclaimed pickups from volunteers
with showing a coarse area. Showing the area keeps the pool useful for
choosing a run, while the exact address is only needed by the courier who
is actually going.

### Problems Faced
Changing every transition had to keep all of its side effects (counters
and the event history) correct, so a request that loses the race must not
leave half of its changes behind.

### Solution
Each transition's changes happen in one database transaction. If the
conditional update finds that the status has already changed, the request
is refused and none of its changes are saved.

### Outcome
The lifecycle is now safe against concurrent requests, and a donor's exact
address is shared only with the courier who takes the run.

### Learning
Concurrency bugs do not show up in normal testing; they have to be
reproduced on purpose with real parallel connections.

### Next Steps
The expiry sweep still writes EXPIRED without the same condition and has
to be run manually; both are recorded as P3 work.
