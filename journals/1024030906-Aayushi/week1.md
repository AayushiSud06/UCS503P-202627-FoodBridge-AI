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
To design the donor and recipient workflows for FoodLink.

## Work Done
- Designed the Donor dashboard and Create Donation interface.
- Defined the information required for a food donation:
  food type, quantity, location, pickup deadline, and storage details.
- Designed the Recipient dashboard for viewing available donations.
- Planned the donation flow:
  Create → Match → Accept.

## Ideation
We discussed displaying all donations to recipients versus intelligently
ranking suitable donations. We decided to introduce multi-factor matching
based on distance, quantity, capacity, and availability.

## Problems Faced
A major challenge was deciding how much information to collect from donors
without making the donation process complicated.

## Solution
We selected only the attributes required for the basic workflow and future
matching system.

## Outcome
The initial Donor and Recipient workflow and UI structure were finalized.

## Learning
Every field we ask a donor for costs time in a busy kitchen, so each field
should be justified by something the workflow or the matching actually
uses. The form design and the matching design are therefore linked: the
ranking can only be as good as the information the donor provides.

## Next Steps
Implement the interactive donation creation and acceptance workflow.

# Week 3

**Period:** 31 August – 1 September 2026

## Objective
To finalise the project proposal and to build the donation creation and
acceptance flow, including the first version of the recipient ranking.

## Work Done
- The final proposal text and its PDF were committed to the repository on
  31 August, replacing the course template's sample proposal. Its title is
  "FoodLink: A Coordination Platform for Surplus Food Redistribution" and
  it lists all four team members.
- The proposal describes the problem (cooked food is safe for only a few
  hours, donors only contact organisations they already know, nobody can
  see what happened to the food, volunteers are untracked, and food details
  get lost), the four roles, the core workflow and measurable targets:
  median time-to-claim of 45 minutes or less in a pilot, a rescue rate of
  at least 80%, the expiry-loss rate and the handover time.
- Donation creation (`POST /donations`, 1 September): the backend stores
  the food details with an absolute pickup deadline and immediately ranks
  nearby recipient organisations.
- Ranking (`matching.py`): a weighted sum of five criteria, each scored
  0–100: distance 25%, quantity fit 25%, capacity headroom 20%, time left
  before the deadline 15% and reliability 15%. Each score comes with
  reasons that explain it.
- Acceptance: a recipient organisation has to accept a donation
  explicitly; the system never assigns food to anyone on its own.

## Ideation
In Week 2 we chose multi-factor matching. Instead of a learned model, the
proposal commits to a transparent weighted sum with published weights,
which a recipient can read and anyone can recompute by hand. The proposal
also keeps the scoring behind a stable interface, so it could be replaced
later without changing the rest of the workflow.

## Problems Faced
Organisations that should never receive a donation (unverified, with no
location, or more than 8 km away) would still appear at the bottom of the
list if they were only given a low score, and that looks like a
suggestion.

## Solution
These cases became "gates": the matcher returns no score at all for them,
so they are left out of the ranking completely.

## Outcome
The proposal was final, and a donor could post food, have it ranked
against nearby organisations and have a recipient accept it, through the
API and the portals.

## Learning
Writing measurable targets early changed the design. To measure
time-to-claim and rescue rate honestly, every status change has to be
timestamped by the server, not typed in by users.

## Next Steps
Let recipient organisations post standing needs, and make sure the match
score shown on different screens means the same thing.

# Week 4

**Period:** 2 – 4 September 2026

## Objective
To add standing needs ("requirements") for recipient organisations and to
make the match score consistent and honestly described on every screen.

## Work Done
- Requirement lifecycle (2 September): an organisation can post a
  standing need (`POST /requirements`) and then edit, retire or reopen it,
  all through one `PATCH /requirements/{id}`. The `isActive` flag is the
  whole lifecycle: there is no separate "fulfilled" state and no delete.
  Only the organisation that owns a need can change it, because ownership
  is part of the database query.
- Match score (2 September): two different numbers were both being shown
  as "match score". We separated them. `matchScore` is the frozen score of
  a decision (the top-ranked organisation when the food was posted,
  replaced by the accepting organisation's score at acceptance) and is the
  same for every viewer. `viewerMatch` is the live score for the viewing
  organisation and is shown only while the donation is still open.
- Corrected the requirement screens, which suggested that standing needs
  already influenced matching when they did not yet.
- Updated the description of the match criteria so it lists the five
  criteria the matcher actually scores.

## Ideation
We kept the requirement lifecycle to a single active/inactive flag. A
"fulfilled" state would have needed a database migration and a second
state machine next to the donation one, while both "fulfilled" and
"withdrawn" mean the same thing on the board: the need is no longer shown.
Retiring instead of deleting also keeps the row, so it can be reopened.

## Problems Faced
The QA review of 2 September found that the same donation could show
different "match scores" on different screens, because two different
calculations shared one name.

## Solution
We gave the two numbers separate names and showed each one only where it
answers the right question, with tests checking that the scores stay
consistent.

## Outcome
Organisations could manage their standing needs, and the match scores
shown across screens were consistent.

## Learning
One idea should have one name. When two different numbers share a label,
users stop trusting both of them.

## Next Steps
Let donors see the needs of verified organisations, and check the
matcher's capacity arithmetic.

# Week 5

**Period:** 5 – 8 September 2026

## Objective
To fix the size criteria in the matcher, which the health audit of
5 September flagged, and to give donors a view of organisations' standing
needs.

## Work Done
- Capacity is counted in meals, so only donations measured in "Meals" are
  now compared with an organisation's capacity. For any other unit (for
  example kilograms or boxes) both size criteria give a neutral 50, and the
  reasons say that the size was not assessed. Nothing is converted.
- The capacity criterion now measures the absolute number of spare meals
  after the donation (full marks at 100 spare meals) instead of a ratio.
  Before, it moved together with the quantity-fit ratio, so size was
  effectively counted twice. No weights or database fields changed.
- Donor needs board: donors can now see the active needs of verified
  organisations. `GET /requirements` is scoped by role: an admin sees all
  active needs, a donor sees verified organisations' active needs, an NGO
  sees only its own and a volunteer sees none.
- Retired needs (6 September): with `includeInactive=true`, an NGO (or an
  admin) can see retired needs and reopen them. Donors only ever see
  active needs.
- Tests: `test_matching_scores.py` for the matcher arithmetic and
  `test_requirement_reads.py` for who can read which needs.

## Ideation
We considered converting units, for example "one box equals n meals".
There is no reliable conversion: a box of bread rolls and a box of rice are
not the same number of meals. A made-up constant inside a score that users
are invited to check by hand would be worse than saying that the size was
not assessed.

## Problems Faced
Before the fix, "100 Kg" scored exactly like "100 Meals", and the reasons
text could say that a donation "exceeds stated capacity by 150 kg" against
a capacity that is counted in meals.

## Solution
Compare only like with like, and say clearly when something is not
assessed. Every organisation gets the same neutral value for the same
donation, so it cannot reorder the ranking; distance, deadline and
reliability decide instead.

## Outcome
The size part of the score now means something, and donors can see what
verified organisations need before they post.

## Learning
A score is only explainable if each of its parts measures something
different and in the right unit.

## Next Steps
Use standing needs in the ranking without making the score harder to
explain.

# Week 6

**Period:** 9 – 10 September 2026

## Objective
To make standing needs part of the ranking without changing the published
score, and to go through the health audit of 10 September.

## Work Done
- Requirement-aware ranking (10 September): the matcher now reads each
  organisation's active needs and picks the best-fitting one using a fixed
  order (whether it can be assessed, how well it fits, urgency, age, then
  id). Quantities are compared only when the units are identical. The need
  only breaks ties between organisations with equal overall scores and adds
  one line to the reasons. The overall score and the frozen match score do
  not change.
- Who sees these reasons: a donor's ranking shows the requirement lines of
  verified organisations, while a volunteer or a rival organisation sees
  none.
- Health audit (10 September): no P0 problem, but five P1 problems.
  Unverified accounts could read donors' exact pickup locations,
  verification stayed after an organisation changed its name or location,
  most lifecycle transitions could race, a donor's cancellation lowered the
  kitchen's reliability score, and a normal phone photo broke donation
  creation. The backend suite had 331 tests at that point.
- The task list in `ai/TASKS.md` was reorganised into P0–P3 priorities, so
  that the P1 fixes would come before any new feature work.

## Ideation
We considered adding requirements as a sixth weighted criterion. That
would have changed every score and the published weights, which users are
told they can check by hand. Using needs only as a tie-breaker with a
written reason kept the score explainable.

## Problems Faced
An organisation can have several active needs at once, so we needed a
rule for deciding which one counts.

## Solution
A fixed order over all of an organisation's needs, so the same inputs
always lead to the same choice.

## Outcome
Rankings now reflect standing needs where scores are tied, and the team
had a clear, prioritised list of the five P1 problems to fix next.

## Learning
The order of a ranking and the score shown to users are two separate
things. Keeping them separate let us add a feature without breaking the
explanation.

## Next Steps
Fix the five P1 problems first, then the P2 problems with validating
submitted data.

# Week 7

**Period:** 12 – 16 September 2026

## Objective
To validate submitted data properly and to put together the mid-term
(prototype-stage) report.

## Work Done
- Input limits (13 September): every text field submitted for a donation,
  a status note or a requirement now has a maximum length on the request
  schema. A field stored in a fixed-length column uses that column's
  length, and longer free text is limited to 2,000 characters.
  `beneficiaryCount` cannot be negative. Rows that were already stored
  still display correctly.
- PATCH handling (13 September): sending `null` for a required field used
  to cause a server error (500). Now `null` clears a field that is allowed
  to be empty and is ignored for a required one. All five PATCH routes use
  one shared helper, `patch_changes`.
- Mid-term report (15 September, shortened on 16 September): a LaTeX
  report in `report/` with chapters on the introduction, methodology and
  design, results and evaluation, feasibility, conclusion and UML design.
  Its technical statements were checked against commit `e588b35`. It
  records 495 backend tests passing (337 s), 156 frontend tests passing in
  18 files, and all five P1 findings fixed with regression tests.
- The report also states what is not done yet: no deployment, no pilot
  with real users and no performance testing.

## Ideation
We wanted the report to separate clearly what is built from what is
planned, and to give exact figures that a reader can check in the
repository.

## Problems Faced
The first version of the report was too long.

## Solution
The next day we shortened every chapter while keeping the figures and the
list of limitations.

## Outcome
The mid-term report was completed, and submitted donation and requirement
data is now checked before it reaches the database.

## Learning
Being open about limitations makes a report more believable. Validating
data at the edge of the system (the request schema) is simpler than
checking values in many places later.

## Next Steps
- Add the same length limits to account and organisation profile text,
  which is still unbounded.
- Follow the report's priority list: the remaining P2 fixes, portal
  controls for actions that exist only in the API, a deployment with a
  scheduled expiry sweep, and a short pilot.
