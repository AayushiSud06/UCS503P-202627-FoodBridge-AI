# Week 3 : Frontend on the live API, interface honesty and frontend tests

**Period:** 31 August – 6 September 2026

This was the project's busiest week (46 commits), recorded as three entries.

## Entry 1 — 31 August to 1 September 2026

### Objective
To bring the frontend prototype into the team repository and connect it to
the new backend, so that the portals run on real data instead of mock data
on both desktop and phone screens.

### Work Done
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

### Ideation
We had to choose whether a button press should update the screen at once
(an "optimistic" update) or wait for the server. We chose to send the
change and then reload the data from the server. It is slower, but the
server holds the lifecycle rules and the timestamps, so the screen can
never show a state the server has rejected. We also agreed that hiding a
page in the frontend is only for user experience; the real permission
checks have to happen on the server.

### Problems Faced
The screens had been designed around the fields in our mock data, and
these did not always match what the backend returned. For example, the
server sends camelCase field names and some values the mock data did not
have. The phone screens were also a separate set of components, so a
change often had to be made in two places.

### Solution
We added an adapter layer (`lib/adapters.ts`) that converts server
responses into the types the components already used, so the components
did not all have to be rewritten at once. For the prototype we accepted
the separate phone screens and kept them in their own folder
(`frontend/src/mobile/`).

### Outcome
By 1 September the four portals and the phone layouts were running
against the live API, and the mock data was gone from the frontend.

### Learning
Keeping every network call in one file made it much easier to handle login
tokens and error messages the same way everywhere. We also noticed that
the phone layouts are only reached by typing the `/m/` address, because
the app does not yet switch layouts automatically by screen size.

### Next Steps
Check every screen against what the backend actually supports, since some
text and figures from the mock-data stage might no longer be true.

## Entry 2 — 2 to 4 September 2026

### Objective
To correct screens that claimed things the system could not do. This
followed the team's QA review of 2 September, which listed interface
claims the running system could not honour.

### Work Done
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

### Ideation
For the notification toggles we considered greying them out with a "coming
soon" label. We removed them instead, because a disabled toggle still
suggests that the feature exists. The team agreed on a general rule:
anything the interface states as true must be true of the running system,
and anything planned must be clearly labelled as planned.

### Problems Faced
The invented figures looked convincing, so they were easy to overlook. The
server also sends two distances (one inside the viewing organisation's own
match result and one on the donation itself), and different screens chose
between them in different ways.

### Solution
The choice of distance now happens in one helper,
`lib/geo.displayDistanceKm`, and nothing calculates a distance in the
browser any more. Impact figures use only data the API has already
returned for that account.

### Outcome
After this pass the impact, distance and profile screens on desktop and
phone showed only information the system could actually back up.

### Learning
Removing a misleading claim can matter as much as adding a feature. Donors
and NGOs would make real decisions based on these screens, so a number
with no source is worse than no number at all.

### Next Steps
Set up automated frontend tests so that these corrections cannot quietly
come back in later changes.

## Entry 3 — 5 to 6 September 2026

### Objective
To set up automated testing for the frontend and to fix the landing page
problem raised in the health audit of 5 September.

### Work Done
- Set up Vitest 3.2 with Testing Library. The test settings live inside
  the existing `vite.config.ts`, so tests load modules the same way the
  build does. `npm test` runs the suite once and `npm run test:watch`
  keeps it running.
- Wrote the first tests for the helper modules in `lib/` (adapters, api,
  geo, impact and time) and for `ProtectedRoute`, with typed test data in
  `src/test/fixtures.ts`.
- Removed invented statistics from the landing page and added
  `Landing.test.tsx` to check that they stay removed.

### Ideation
We compared Jest and Vitest. The project already uses Vite, so Vitest
could reuse the same configuration instead of a second way of resolving
modules. We chose Vitest and pinned versions that work with Vite 5.

### Problems Faced
The audit pointed out that the frontend had no tests at all, so the
corrections made earlier this week were protected only by people remembering them.
Many of those corrections were about text that must *not* appear, which is
not what tests usually check.

### Solution
We wrote "absence" tests as well as normal ones: a test renders a screen
and checks both what it shows and what it must no longer show.

### Outcome
The frontend now has an automated test suite; it was added to CI on
8 September (Week 4). By the re-check on 10 September it had 121 tests.

### Learning
Tests are most valuable for mistakes we have already made once. Writing a
test for missing text felt unusual at first, but it is the simplest way to
stop a removed claim from coming back.

### Next Steps
Clean up the public landing and login pages and remove the roadmap
sections that still describe unbuilt features inside the portals.
