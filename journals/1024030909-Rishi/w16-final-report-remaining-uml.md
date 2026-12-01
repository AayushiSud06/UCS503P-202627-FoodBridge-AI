# Week 16 : Final report and remaining UML diagrams

**Period:** 30 November – 6 December 2026

## Objective
To complete the final submission: the remaining UML diagrams, test cases
with screenshots, analysis and the final report, within the 18-page limit.

## Work Done
- Prepared the final report (`project-report-final/`, 17 pages) on
  1 December with an AI coding assistant (Claude Code), extending the
  mid-term report on the TIET template. It is submitted to Ms. Reaya Grewal
  and carries the GitHub link.
- Added the sequence, state chart, object and deployment diagrams in
  PlantUML (`docs/uml/diagrams/04…07-*.puml`), drawn from `models.py` and
  `routers/donations.py`.
- Ran both test suites (495 backend and 164 frontend tests, all passing),
  captured screenshots of the runs and of the portals on the seed data, and
  mapped 18 representative test cases to the automated tests.
- Measured API latency on a seeded local server: 6–11 ms median for the
  main requests, and 280 ms for login because bcrypt is deliberately slow.
- Built analysis charts from the git history, the test collection and the
  seeded matching API.
- Restructured the four journals into weekly files covering all 16 weeks.

## Problems Faced
The mid-term report alone was 38 pages, against an 18-page limit for the
final report. Pushing to GitHub was also refused at first, because the
Claude GitHub App did not yet have access to the repository.

## Solution
The final report condenses the mid-term material, places UML inside the
design chapter and lets chapters start on any page, with layout otherwise
unchanged. The repository access was granted, and the work was pushed to
the branch `claude/foodlink-project-journals-xvljra`.

## Outcome
The final report is 17 pages, every test passes, and the documentation is in
the repository.

## Learning
Measuring the real system (test runs, latency, the matching scores) gave the
report figures that a reader can check, instead of estimates.
