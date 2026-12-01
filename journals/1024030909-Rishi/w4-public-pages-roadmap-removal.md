# Week 4 : Public pages, roadmap removal and photo resizing

**Period:** 7 – 13 September 2026

## Entry 1 — 8 to 10 September 2026

### Objective
To make the public pages and the portals describe the product as it is:
clean up the landing page, redesign the login page and remove sections
that described machine-learning features that do not exist.

### Work Done
- On 8 September the frontend tests were added to the CI workflow, so
  they now run with the build on every push and pull request.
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

### Ideation
We considered keeping the roadmap sections with a "future" label. We
removed them because our matcher is a transparent weighted score, not a
machine-learning model, and an ML roadmap inside the product described
features that were not built. Looking back at Week 2, the "AI Match Score"
idea became an explainable score made of five published criteria, and the
interface now describes it that way.

### Problems Faced
The demo credentials were convenient during testing and demonstrations,
and removing them makes a demo slightly slower to start.

### Solution
The demo accounts stay in the seed script and the documentation, where
whoever runs a demonstration can find them, instead of on the sign-in
screen that every visitor sees.

### Outcome
The landing page, login page, recipient match panel, admin dashboard and
admin analytics no longer show unbuilt features or credentials, and tests
check that the removed text stays absent.

### Learning
Naming matters. The word "AI" in our original project title created
expectations the code does not meet, so the product text has to be precise
about what the matcher really does.

### Next Steps
Fix the photo upload problem found in the 10 September audit, where a
normal phone photo made donation creation fail, and remove the remaining
misleading text on the phone screens.

## Entry 2 — 12 to 13 September 2026

### Objective
To fix donation photos taken on phones and remove the last misleading text
in the app.

### Work Done
- Built a photo pipeline (`lib/image.ts`) used by both create-donation
  screens (12 September). It decodes the chosen file (which also checks that
  it is a real image), shrinks the long edge to 1280 px without ever
  enlarging it, and saves it as JPEG, lowering quality and size step by step
  until it fits the server's 256 KiB limit. If it still cannot fit, the donor
  sees a clear message. Measured in a browser, one photo went from about
  3.46 million characters to about 220 thousand.
- Removed the remaining misleading copy (13 September): seeded organisation
  names in the mobile header, a "Future Intelligence" note and an "AI
  matching" subtitle on the donor create page, a Thapar demo preset, and
  "AI-assisted" in `index.html` and the README.

### Ideation
We could have resized photos on the server instead. We chose the browser,
because it is the only place that has the original file before upload,
and resizing there also avoids sending several megabytes over a phone
connection.

### Problems Faced
The frontend test environment (jsdom) has no canvas, so the image code
could not be tested directly.

### Solution
We made the decode and encode steps replaceable, so the tests pass in
simple stand-ins and still check the resizing and quality steps.

### Outcome
A normal phone photo no longer makes donation creation fail.

### Learning
Measuring before and after (the character counts) showed clearly that the
fix worked. Designing code so that its hardest dependency can be swapped
out also makes it much easier to test.

### Next Steps
Remove the scripted data that was still left on the phone donor screens.
