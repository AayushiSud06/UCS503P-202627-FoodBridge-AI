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
To develop the initial frontend structure for the Donor and Recipient
modules.

## Work Done
- Designed role-specific dashboards.
- Created donation cards and statistics sections.
- Designed the Create Donation form.
- Designed the Recipient's available-donation interface.
- Added the concept of an AI Match Score and Match Analysis.

## Ideation
We wanted the platform to be more than a simple food-listing system.
Therefore, we planned to show why a particular donation is suitable for a
recipient.

## Problems Faced
The initial interface risked becoming a generic CRUD dashboard.

## Solution
We introduced match scores, status indicators, donation timelines, and
recipient-specific information.

## Outcome
A basic interactive UI structure was established using mock data.

## Learning
A dashboard becomes useful when it explains a decision, not only when it
lists records. Mock data let us try out layouts quickly before any backend
existed, but a screen built on mock data only shows what the system might
do, not what it actually does.

## Next Steps
Connect the donor and recipient interfaces through shared application
state and implement donation status changes.

# Week 3

**Period:** 31 August – 1 September 2026

## Objective
To bring the frontend prototype into the team repository and connect it to
the new backend, so that the portals run on real data instead of mock data
on both desktop and phone screens.

## Work Done
- Merged the separately built frontend project into the course template
  repository while keeping the template's history (31 August).
- The prototype uses React 18, TypeScript, Vite and Tailwind CSS. It has a
  landing page, a login page and four role portals: donor, recipient
  organisation (NGO), volunteer and admin.
- Added phone layouts for the four roles with bottom navigation, and
  mounted the mobile app in the main router under the `/m/` address.
- Revamped the visual design: Tailwind's default colours were replaced
  with warm stone neutrals, a moss-green brand colour and a terracotta
  accent, with Inter and Fraunces as the fonts.
- Connected the interface to the FastAPI backend (1 September).
  `AuthContext` keeps the login token, `AppContext` loads the signed-in
  user's data, `lib/api.ts` became the only file that talks to the server,
  and `ProtectedRoute` sends each role to its own portal. The mock data
  file was removed.

## Ideation
We had to choose whether a button press should update the screen at once
(an "optimistic" update) or wait for the server. We chose to send the
change and then reload the data from the server. It is slower, but the
server holds the lifecycle rules and the timestamps, so the screen can
never show a state the server has rejected. We also agreed that hiding a
page in the frontend is only for user experience; the real permission
checks have to happen on the server.

## Problems Faced
The screens had been designed around the fields in our mock data, and
these did not always match what the backend returned. For example, the
server sends camelCase field names and some values the mock data did not
have. The phone screens were also a separate set of components, so a
change often had to be made in two places.

## Solution
We added an adapter layer (`lib/adapters.ts`) that converts server
responses into the types the components already used, so the components
did not all have to be rewritten at once. For the prototype we accepted
the separate phone screens and kept them in their own folder
(`frontend/src/mobile/`).

## Outcome
By 1 September the four portals and the phone layouts were running
against the live API, and the mock data was gone from the frontend.

## Learning
Keeping every network call in one file made it much easier to handle login
tokens and error messages the same way everywhere. We also noticed that
the phone layouts are only reached by typing the `/m/` address, because
the app does not yet switch layouts automatically by screen size.

## Next Steps
Check every screen against what the backend actually supports, since some
text and figures from the mock-data stage might no longer be true.

# Week 4

**Period:** 2 – 4 September 2026

## Objective
To correct screens that claimed things the system could not do. This
followed the team's QA review of 2 September, which listed interface
claims the running system could not honour.

## Work Done
- Impact pages: the donor, NGO and volunteer impact pages showed large
  totals that were not based on any real data. We replaced them with
  figures calculated only from the account's own donations and the
  counters on its own profile (`lib/impact.ts`). The desktop and phone
  pages now call the same function.
- Distance: some screens suggested road routing, GPS tracking and travel
  times. The backend only calculates straight-line (great-circle) distance
  in kilometres, so the screens now show exactly that, say so, and show no
  travel time. When a distance is unknown, the screen says so instead of
  printing a number.
- Notifications: the system does not send notifications, so we removed
  the ten notification preference toggles from the four profile screens
  and reworded text that promised alerts.
- Phone number: users could set a phone number but could not read it back.
  We added `phone` to the account details returned by `/auth/me`, so the
  profile screen can show it.

## Ideation
For the notification toggles we considered greying them out with a "coming
soon" label. We removed them instead, because a disabled toggle still
suggests that the feature exists. The team agreed on a general rule:
anything the interface states as true must be true of the running system,
and anything planned must be clearly labelled as planned.

## Problems Faced
The invented figures looked convincing, so they were easy to overlook. The
server also sends two distances (one inside the viewing organisation's own
match result and one on the donation itself), and different screens chose
between them in different ways.

## Solution
The choice of distance now happens in one helper,
`lib/geo.displayDistanceKm`, and nothing calculates a distance in the
browser any more. Impact figures use only data the API has already
returned for that account.

## Outcome
After this pass the impact, distance and profile screens on desktop and
phone showed only information the system could actually back up.

## Learning
Removing a misleading claim can matter as much as adding a feature. Donors
and NGOs would make real decisions based on these screens, so a number
with no source is worse than no number at all.

## Next Steps
Set up automated frontend tests so that these corrections cannot quietly
come back in later changes.

# Week 5

**Period:** 5 – 8 September 2026

## Objective
To set up automated testing for the frontend and to fix the landing page
problem raised in the health audit of 5 September.

## Work Done
- Set up Vitest 3.2 with Testing Library. The test settings live inside
  the existing `vite.config.ts`, so tests load modules the same way the
  build does. `npm test` runs the suite once and `npm run test:watch`
  keeps it running.
- Wrote the first tests for the helper modules in `lib/` (adapters, api,
  geo, impact and time) and for `ProtectedRoute`, with typed test data in
  `src/test/fixtures.ts`.
- Removed invented statistics from the landing page and added
  `Landing.test.tsx` to check that they stay removed.
- On 8 September the frontend tests were added to the CI workflow, so
  they now run with the build on every push and pull request.

## Ideation
We compared Jest and Vitest. The project already uses Vite, so Vitest
could reuse the same configuration instead of a second way of resolving
modules. We chose Vitest and pinned versions that work with Vite 5.

## Problems Faced
The audit pointed out that the frontend had no tests at all, so the
corrections from Week 4 were protected only by people remembering them.
Many of those corrections were about text that must *not* appear, which is
not what tests usually check.

## Solution
We wrote "absence" tests as well as normal ones: a test renders a screen
and checks both what it shows and what it must no longer show.

## Outcome
The frontend now has an automated test suite that runs in CI. By the
re-check on 10 September it had grown to 121 tests.

## Learning
Tests are most valuable for mistakes we have already made once. Writing a
test for missing text felt unusual at first, but it is the simplest way to
stop a removed claim from coming back.

## Next Steps
Clean up the public landing and login pages and remove the roadmap
sections that still describe unbuilt features inside the portals.

# Week 6

**Period:** 9 – 10 September 2026

## Objective
To make the public pages and the portals describe the product as it is:
clean up the landing page, redesign the login page and remove sections
that described machine-learning features that do not exist.

## Work Done
- Landing page: removed course identifiers, a roadmap of unbuilt phases
  and links that led nowhere. The page now describes only what a visitor
  can actually do.
- Redesigned the login page and removed the demo credentials. Before, a
  footnote printed the seeded demo password, and clicking a role tile
  filled in a demo account automatically. The demo accounts still exist in
  the seed data and are documented in `docs/authentication.md`.
- Removed the "ML Architecture Roadmap" note from the recipient match
  panel, the "Intelligence Roadmap" from the admin dashboard and the
  "Future Intelligence" section from admin analytics.
- Added or updated tests for each of these screens.

## Ideation
We considered keeping the roadmap sections with a "future" label. We
removed them because our matcher is a transparent weighted score, not a
machine-learning model, and an ML roadmap inside the product described
features that were not built. Looking back at Week 2, the "AI Match Score"
idea became an explainable score made of five published criteria, and the
interface now describes it that way.

## Problems Faced
The demo credentials were convenient during testing and demonstrations,
and removing them makes a demo slightly slower to start.

## Solution
The demo accounts stay in the seed script and the documentation, where
whoever runs a demonstration can find them, instead of on the sign-in
screen that every visitor sees.

## Outcome
The landing page, login page, recipient match panel, admin dashboard and
admin analytics no longer show unbuilt features or credentials, and tests
check that the removed text stays absent.

## Learning
Naming matters. The word "AI" in our original project title created
expectations the code does not meet, so the product text has to be precise
about what the matcher really does.

## Next Steps
Fix the photo upload problem found in the 10 September audit, where a
normal phone photo made donation creation fail, and remove the remaining
misleading text on the phone screens.

# Week 7

**Period:** 12 – 16 September 2026

## Objective
To fix donation photos taken on phones, remove the last misleading text in
the app and add development tooling, in the same week as the mid-term
report.

## Work Done
- Built a photo pipeline (`lib/image.ts`) used by both create-donation
  screens. It decodes the chosen file (which also checks that it is a real
  image), shrinks the long edge to 1280 px without ever enlarging it, and
  saves it as JPEG, lowering quality and size step by step until it fits
  the server's 256 KiB limit. If it still cannot fit, the donor sees a clear
  message. Measured in a browser, one photo went from about 3.46 million
  characters to about 220 thousand.
- Removed the remaining misleading copy (13 September): seeded organisation
  names in the mobile header, a "Future Intelligence" note and an "AI
  matching" subtitle on the donor create page, a Thapar demo preset, and
  "AI-assisted" in `index.html` and the README.
- Fixed the phone donor screens (16 September). The camera flow used to
  pretend to "read" the photo and submitted fixed values; it now submits
  only what the donor types, with the photo as an optional attachment. The
  phone donor profile now shows the signed-in account's email and initials
  instead of seeded ones. Tests were added for both screens.
- Added Claude Code project tooling in `.claude/`: hooks that block edits
  to an already-applied database migration and to `package-lock.json`, an
  automatic migration check after model changes, task checklists, and two
  read-only review agents that check authorization changes and the
  accuracy of the `ai/` documentation.

## Ideation
We could have resized photos on the server instead. We chose the browser,
because it is the only place that has the original file before upload,
and resizing there also avoids sending several megabytes over a phone
connection.

## Problems Faced
The frontend test environment (jsdom) has no canvas, so the image code
could not be tested directly.

## Solution
We made the decode and encode steps replaceable, so the tests pass in
simple stand-ins and still check the resizing and quality steps.

## Outcome
A normal phone photo no longer makes donation creation fail. After the
phone screen fix the frontend suite stood at 164 tests in 20 files. The
week ended with the team's mid-term (prototype-stage) report.

## Learning
Measuring before and after (the character counts) showed clearly that the
fix worked. Designing code so that its hardest dependency can be swapped
out also makes it much easier to test.

## Next Steps
- Switch to the phone layout automatically on small screens, instead of
  only through the `/m/` address.
- Show a proper message when the server hits an unexpected error, since
  at the moment such an error looks like "cannot reach server" in the app.
