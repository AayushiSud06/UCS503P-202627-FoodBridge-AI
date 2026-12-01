# Week 3 : Proposal, donation flow, standing needs and matcher fixes

**Period:** 31 August – 6 September 2026

This was the project's busiest week (46 commits), recorded as three entries.

## Entry 1 — 31 August to 1 September 2026

### Objective
To finalise the project proposal and to build the donation creation and
acceptance flow, including the first version of the recipient ranking.

### Work Done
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

### Ideation
In Week 2 we chose multi-factor matching. Instead of a learned model, the
proposal commits to a transparent weighted sum with published weights,
which a recipient can read and anyone can recompute by hand. The proposal
also keeps the scoring behind a stable interface, so it could be replaced
later without changing the rest of the workflow.

### Problems Faced
Organisations that should never receive a donation (unverified, with no
location, or more than 8 km away) would still appear at the bottom of the
list if they were only given a low score, and that looks like a
suggestion.

### Solution
These cases became "gates": the matcher returns no score at all for them,
so they are left out of the ranking completely.

### Outcome
The proposal was final, and a donor could post food, have it ranked
against nearby organisations and have a recipient accept it, through the
API and the portals.

### Learning
Writing measurable targets early changed the design. To measure
time-to-claim and rescue rate honestly, every status change has to be
timestamped by the server, not typed in by users.

### Next Steps
Let recipient organisations post standing needs, and make sure the match
score shown on different screens means the same thing.

## Entry 2 — 2 to 4 September 2026

### Objective
To add standing needs ("requirements") for recipient organisations and to
make the match score consistent and honestly described on every screen.

### Work Done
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

### Ideation
We kept the requirement lifecycle to a single active/inactive flag. A
"fulfilled" state would have needed a database migration and a second
state machine next to the donation one, while both "fulfilled" and
"withdrawn" mean the same thing on the board: the need is no longer shown.
Retiring instead of deleting also keeps the row, so it can be reopened.

### Problems Faced
The QA review of 2 September found that the same donation could show
different "match scores" on different screens, because two different
calculations shared one name.

### Solution
We gave the two numbers separate names and showed each one only where it
answers the right question, with tests checking that the scores stay
consistent.

### Outcome
Organisations could manage their standing needs, and the match scores
shown across screens were consistent.

### Learning
One idea should have one name. When two different numbers share a label,
users stop trusting both of them.

### Next Steps
Let donors see the needs of verified organisations, and check the
matcher's capacity arithmetic.

## Entry 3 — 5 to 6 September 2026

### Objective
To fix the size criteria in the matcher, which the health audit of
5 September flagged, and to give donors a view of organisations' standing
needs.

### Work Done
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

### Ideation
We considered converting units, for example "one box equals n meals".
There is no reliable conversion: a box of bread rolls and a box of rice are
not the same number of meals. A made-up constant inside a score that users
are invited to check by hand would be worse than saying that the size was
not assessed.

### Problems Faced
Before the fix, "100 Kg" scored exactly like "100 Meals", and the reasons
text could say that a donation "exceeds stated capacity by 150 kg" against
a capacity that is counted in meals.

### Solution
Compare only like with like, and say clearly when something is not
assessed. Every organisation gets the same neutral value for the same
donation, so it cannot reorder the ranking; distance, deadline and
reliability decide instead.

### Outcome
The size part of the score now means something, and donors can see what
verified organisations need before they post.

### Learning
A score is only explainable if each of its parts measures something
different and in the right unit.

### Next Steps
Use standing needs in the ranking without making the score harder to
explain.
