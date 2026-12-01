# Week 5 : Phone donor screens, tooling and the mid-term report

**Period:** 14 – 20 September 2026

## Objective
To fix the phone donor screens and add development tooling, in the week of
the mid-term report.

## Work Done
- Fixed the phone donor screens (16 September). The camera flow used to
  pretend to "read" the photo and submitted fixed values; it now submits
  only what the donor types, with the photo as an optional attachment. The
  phone donor profile now shows the signed-in account's email and initials
  instead of seeded ones. Tests were added for both screens.
- Added Claude Code project tooling in `.claude/` (16 September): hooks that
  block edits to an already-applied database migration and to
  `package-lock.json`, an automatic migration check after model changes,
  task checklists, and two read-only review agents that check authorization
  changes and the accuracy of the `ai/` documentation.
- The team's mid-term report was completed on 15 September and shortened on
  16 September.

## Ideation
A migration that has already been applied must never be edited, because
databases that ran the old version would silently differ from new ones.
A hook that refuses the edit is more reliable than remembering the rule.

## Problems Faced
The phone create flow showed a scripted photo "analysis" and sent values the
donor never entered, which the interface-honesty rule from Week 3 forbids.

## Solution
The flow now submits only donor-entered values, and tests check the exact
draft it sends.

## Outcome
After the phone screen fix the frontend suite stood at 164 tests in 20
files.

## Learning
Automated guards catch mistakes that a reviewer can easily miss.

## Next Steps
- Switch to the phone layout automatically on small screens, instead of
  only through the `/m/` address.
- Show a proper message when the server hits an unexpected error, since
  at the moment such an error looks like "cannot reach server" in the app.
