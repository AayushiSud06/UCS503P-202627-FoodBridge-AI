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
To contribute to the Volunteer/Admin modules and explore the CSR aspect
of FoodLink.

## Work Done
- Designed the Volunteer pickup and delivery workflow.
- Planned the Admin impact dashboard.
- Identified metrics such as meals redistributed, successful pickups,
  volunteers, and recipient organizations.
- Explored how CSR funding could support food transportation and logistics.

## Ideation
We proposed a model where corporate CSR partners support the logistics
required for food redistribution, while FoodLink acts as the technology and
coordination layer.

## Problems Faced
Implementing payments and financial management would significantly increase
the project scope.

## Solution
For the initial prototype, CSR will be represented through impact
monitoring and mock logistics funding rather than actual transactions.

## Outcome
The CSR concept was integrated with the logistics and impact-monitoring
features.

## Learning
Keeping the prototype's scope realistic matters. Payments and fund
management would add a lot of work that is not part of the core food
workflow, while measuring impact is useful to every partner, including a
possible CSR partner.

## Next Steps
Implement the Admin dashboard, CSR impact statistics, and connect volunteer
delivery data with overall impact.

# Week 3

**Period:** 31 August – 1 September 2026

## Objective
To build the administration side of the backend and the project's
infrastructure: safe configuration, database migrations, continuous
integration and the documentation used to guide development.

## Work Done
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

## Ideation
We compared keeping `create_all` with adding migrations. `create_all` only
creates missing tables and never changes existing ones, so a new column
would silently not appear and the only fix would be deleting the
database. Adding migrations early avoids that before any real data exists.

## Problems Faced
The first CI run failed with TypeScript errors saying that five modules in
`frontend/src/lib` could not be found, even though the app built fine on
our own machines.

## Solution
The Python `.gitignore` template we used had an unanchored `lib/` pattern,
which also matched `frontend/src/lib/`. Those five files (api, adapters,
hooks, time and geo) had never been committed, and git did not even list
them as untracked. We anchored the pattern to the repository root and
committed the files.

## Outcome
The backend had admin and metrics endpoints, the configuration failed
safely, the database schema was under migration control, and CI checked
every push and pull request.

## Learning
CI builds from a clean checkout, so it catches problems that our own
machines hide. A configuration that refuses to start is safer than one
that quietly uses a default secret.

## Next Steps
Limit who can read organisation contact details, add protection against
password guessing, and check who is allowed to change a donation's
status.

# Week 4

**Period:** 2 – 4 September 2026

## Objective
To tighten access control: who can read organisation data, how often
someone can try to log in, and who may change the status of a donation.

## Work Done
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

## Ideation
We chose a 404 instead of a 403 for donations someone is not allowed to
see, because a 403 would confirm that the donation exists. For lists, the
answer is simply an empty list.

## Problems Faced
The donor cancel check looked correct when reading the code, but one of
its conditions could never be true, so the ownership comparison never
actually ran.

## Solution
We removed the broken condition and kept ownership in one place, the read
scope. We also checked every edge of the status graph against the role and
ownership rules, which is how the release takeover was found.

## Outcome
Before the fix these requests returned 200; afterwards they return 404.
Tests in `test_lifecycle_authorization.py`, `test_recipient_reads.py` and
`test_rate_limit.py` protect the new rules.

## Learning
A role check answers "what kind of user is this?" but not "is this their
donation?". Both questions are needed.

## Next Steps
Review privacy in the matching results, since distances could reveal where
an organisation is located.

# Week 5

**Period:** 5 – 8 September 2026

## Objective
To go through the health audit of 5 September and protect organisations'
locations in the matching results.

## Work Done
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
- Distance privacy on donations (8 September): the same rule now also
  applies to `matchScore` and `distanceKm` on the donation itself.
- Tests: `test_match_distance_privacy.py` and
  `test_donation_privacy_scope.py`.

## Ideation
We could have removed distances for everyone, but then the ranking would
be much less useful. Rounding other organisations' positions keeps the
ranking meaningful without giving away exact locations.

## Problems Faced
By comparing the exact distances returned for several donations, a user
could work out where an organisation is (finding HA-3).

## Solution
The rounding described above. One related gap remains: whether an
organisation appears at all within the 8 km limit still says something
about where it is. This was recorded separately as HA-3a.

## Outcome
Matching results and donation details no longer reveal the exact
location of other organisations.

## Learning
Data can leak through values calculated from it, such as a distance, and
not only through the raw coordinates.

## Next Steps
Prepare UML diagrams of the system for submission, and keep HA-3a on the
list of open issues.

# Week 6

**Period:** 9 – 10 September 2026

## Objective
To produce the UML diagrams for the project and to restrict the open
donation pool to verified organisations.

## Work Done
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

## Ideation
We had to decide whether to draw the system as we would like it to be or
as it is. We drew only what is implemented, because the diagrams are meant
to document the real system.

## Problems Faced
PlantUML draws labelled decisions as hexagons, while standard UML uses
diamonds, and the draw.io copies had to match the rendered diagrams.

## Solution
We kept the hexagons in the draw.io files so they match the PlantUML
render, and noted in `docs/uml/README.md` how to change them to diamonds
if strict notation is wanted.

## Outcome
The project has three UML diagrams checked against the code and available
in several formats, and only verified organisations can browse open
donations.

## Learning
Building diagrams from the code's own definitions keeps them accurate. A
diagram drawn from memory quickly drifts away from the code.

## Next Steps
Fix the remaining audit problems on our list: verification surviving
profile edits, and cancellations lowering a kitchen's reliability.

# Week 7

**Period:** 12 – 16 September 2026

## Objective
To fix the audit problems around organisation verification and
reliability, and to limit how fast donations can be created.

## Work Done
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
  HA-3a probing from Week 5, although it does not fully close it.
- Tests: `test_recipient_reverification.py`,
  `test_cancellation_reliability.py` and `test_donation_rate_limit.py`.

## Ideation
The reliability rule depends on what the score is meant to measure. The
decision recorded in `ai/DECISIONS.md` is that it measures only what the
recipient organisation controls, so outcomes caused by a donor or by an
admin should not affect it.

## Problems Faced
Each of these fixes needed a policy decision, not just code: which edits
should clear verification, which cancellations count, and what limits are
fair to donors.

## Solution
The decisions were written down in `ai/DECISIONS.md` (D-54, D-58 and
D-59) before the code was changed, and each rule got its own tests.

## Outcome
Together with the other fixes committed that week, none of the five P1
problems from the 10 September audit remained, and the team's mid-term
report, written the same week, lists all five as fixed.

## Learning
Security and fairness problems are often policy questions first. Once the
decision was written down, the code and the tests were straightforward.

## Next Steps
- When an admin moves an accepted donation to EXPIRED, the acceptance is
  still counted; this is recorded as P3 work.
- The expiry sweep has to be run manually and should be scheduled once the
  app is deployed.
