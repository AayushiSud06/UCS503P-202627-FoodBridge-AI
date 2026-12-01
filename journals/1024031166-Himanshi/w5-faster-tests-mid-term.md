# Week 5 : Faster tests and the mid-term report

**Period:** 14 – 20 September 2026

## Objective
To speed up the backend test suite.

## Work Done
- Faster tests (16 September): almost every test registers or logs in, and
  bcrypt hashing at the default cost took over 90% of the suite's run
  time. The tests now hash at bcrypt cost 4 instead of 12, while the
  production code keeps the default.
- The team's mid-term report was completed on 15 September and shortened
  on 16 September.

## Problems Faced
At the mid-term the backend suite of 495 tests took 337 seconds, which made
running it after every change slow.

## Solution
Lower the hashing cost only inside the test suite. The hashes are still
real bcrypt, and `checkpw` reads the cost from each stored hash.

## Outcome
The suite now runs in about 40 seconds (measured on 1 December).

## Learning
Measure where the time goes before optimising; here one library call
accounted for nearly all of it.
