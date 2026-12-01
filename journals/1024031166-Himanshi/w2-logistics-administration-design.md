# Week 2 : Logistics and administration design

**Period:** Week of 24 August 2026 (entry recorded on 24 August 2026)

## Objective
To design the logistics and administration side of FoodLink.

## Work Done
- Designed the Volunteer dashboard and pickup-task interface.
- Defined the delivery workflow:
  Accept → Pick Up → Deliver → Complete.
- Designed the Admin dashboard with platform statistics.
- Defined the donation status lifecycle:
  ACCEPTED → VOLUNTEER_ASSIGNED → PICKED_UP → DELIVERED → COMPLETED.

## Ideation
We discussed assigning volunteers only based on distance. We identified
that availability, workload, pickup deadline, and capacity may also need to
be considered.

## Problems Faced
Volunteer assignment could become complex if multiple donations and
volunteers are active simultaneously.

## Solution
We planned a multi-factor assignment mechanism that can later be optimized
using algorithms/ML.

## Outcome
The Volunteer and Admin workflows were finalized.

## Learning
Writing the lifecycle down as a fixed sequence of states made each role's
responsibility clear. It also showed where problems could appear when
several people act on the same donation at the same time.

## Next Steps
Implement pickup status changes, map/route representation, and the Admin
dashboard.
