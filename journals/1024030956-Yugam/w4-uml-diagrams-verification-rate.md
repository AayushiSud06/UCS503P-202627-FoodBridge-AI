# Week 4 : UML diagrams, verification and rate limits

**Period:** 7 – 13 September 2026

## Entry 1 — 8 to 10 September 2026

### Objective
To produce the UML diagrams for the project and to restrict the open
donation pool to verified organisations.

### Work Done
- Distance privacy on donations (8 September): the same rule now also
  applies to `matchScore` and `distanceKm` on the donation itself. Tested in
  `test_donation_privacy_scope.py`.
- UML diagrams (9 September) in `docs/uml/`: a use case diagram (6 actors
  and 27 use cases inside the "FoodLink AI" system boundary), an activity
  diagram of the donation lifecycle across four swimlanes, and a class
  diagram (6 entities, 2 enumerations and the matching service).
- Each diagram has a PlantUML source, which is the source of truth, plus
  rendered SVG and PNG files and an editable draw.io file.
- Ground rules: every actor maps to a role in the code or to an
  unauthenticated visitor, every use case maps to an implemented route, the
  activity flow follows the allowed status transitions, and class
  attributes come from `models.py`. Features that exist only in the API are
  labelled as such, and nothing planned is drawn.
- Verified-only pool (10 September, P1-1a from that day's audit): an
  unverified NGO now sees only its own donations, while a verified one
  also sees the open pool.

### Ideation
We had to decide whether to draw the system as we would like it to be or
as it is. We drew only what is implemented, because the diagrams are meant
to document the real system.

### Problems Faced
PlantUML draws labelled decisions as hexagons, while standard UML uses
diamonds, and the draw.io copies had to match the rendered diagrams.

### Solution
We kept the hexagons in the draw.io files so they match the PlantUML
render, and noted in `docs/uml/README.md` how to change them to diamonds
if strict notation is wanted.

### Outcome
The project has three UML diagrams checked against the code and available
in several formats, and only verified organisations can browse open
donations.

### Learning
Building diagrams from the code's own definitions keeps them accurate. A
diagram drawn from memory quickly drifts away from the code.

### Next Steps
Fix the remaining audit problems on our list: verification surviving
profile edits, and cancellations lowering a kitchen's reliability.

## Entry 2 — 12 to 13 September 2026

### Objective
To fix the audit problems around organisation verification and
reliability, and to limit how fast donations can be created.

### Work Done
- Verification (12 September): when an organisation changes its name,
  latitude or longitude, its verified status is cleared until an
  administrator verifies it again. Saving the same value does not clear
  it.
- Reliability (13 September): a cancellation no longer counts against the
  kitchen's reliability. Before, three accept-then-cancel cycles could take
  a kitchen from the starting score of 85 down to 0. A donor can now cancel
  only before pickup (afterwards the server answers 409), and an admin's
  cancellation is also neutral.
- Donation rate limit (13 September): a donor account can create at most
  10 donations per hour, and one IP address at most 30 per hour. Admins
  are exempt, and each limit has its own message. This also slows down the
  HA-3a probing from Week 3, although it does not fully close it.
- Tests: `test_recipient_reverification.py`,
  `test_cancellation_reliability.py` and `test_donation_rate_limit.py`.

### Ideation
The reliability rule depends on what the score is meant to measure. The
decision recorded in `ai/DECISIONS.md` is that it measures only what the
recipient organisation controls, so outcomes caused by a donor or by an
admin should not affect it.

### Problems Faced
Each of these fixes needed a policy decision, not just code: which edits
should clear verification, which cancellations count, and what limits are
fair to donors.

### Solution
The decisions were written down in `ai/DECISIONS.md` (D-54, D-58 and
D-59) before the code was changed, and each rule got its own tests.

### Outcome
Together with the other fixes committed that week, none of the five P1
problems from the 10 September audit remained, and the team's mid-term
report (15 September) lists all five as fixed.

### Learning
Security and fairness problems are often policy questions first. Once the
decision was written down, the code and the tests were straightforward.

### Next Steps
- When an admin moves an accepted donation to EXPIRED, the acceptance is
  still counted; this is recorded as P3 work.
- The expiry sweep has to be run manually and should be scheduled once the
  app is deployed.
