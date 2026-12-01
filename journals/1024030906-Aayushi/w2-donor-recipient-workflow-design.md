# Week 2 : Donor and recipient workflow design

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
