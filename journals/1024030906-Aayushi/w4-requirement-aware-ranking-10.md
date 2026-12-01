# Week 4 : Requirement-aware ranking, the 10 September audit and input validation

**Period:** 7 – 13 September 2026

## Entry 1 — 9 to 10 September 2026

### Objective
To make standing needs part of the ranking without changing the published
score, and to go through the health audit of 10 September.

### Work Done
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

### Ideation
We considered adding requirements as a sixth weighted criterion. That
would have changed every score and the published weights, which users are
told they can check by hand. Using needs only as a tie-breaker with a
written reason kept the score explainable.

### Problems Faced
An organisation can have several active needs at once, so we needed a
rule for deciding which one counts.

### Solution
A fixed order over all of an organisation's needs, so the same inputs
always lead to the same choice.

### Outcome
Rankings now reflect standing needs where scores are tied, and the team
had a clear, prioritised list of the five P1 problems to fix next.

### Learning
The order of a ranking and the score shown to users are two separate
things. Keeping them separate let us add a feature without breaking the
explanation.

### Next Steps
Fix the five P1 problems first, then the P2 problems with validating
submitted data.

## Entry 2 — 13 September 2026

### Objective
To validate submitted donation and requirement data properly.

### Work Done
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

### Ideation
The limits apply to what is submitted, not to what is served back: the
response schemas stay unbounded, so rows stored before the change still
display.

### Problems Faced
An explicit `null` in a PATCH reached a column that cannot hold null, and
the database error surfaced as a 500.

### Solution
One helper reads every PATCH body and decides, per column, whether `null`
means "clear" or "leave alone".

### Outcome
Submitted donation and requirement data is checked before it reaches the
database, and no PATCH can cause a 500 through `null`.

### Learning
Validating data at the edge of the system (the request schema) is simpler
than checking values in many places later.

### Next Steps
Put the mid-term report together.
