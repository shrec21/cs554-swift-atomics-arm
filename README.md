# CS 554 Project: Swift Atomics on ARM

## What I set out to do

Check if Swift's atomic orderings still work correctly after the compiler turns them into ARM instructions. I compare what the C11 model (RC11) allows with what the ARM model allows for the same test, using herd.

## How much is done

I've finished MP, SB, LB and IRIW on both sides, using the instructions Swift actually produces on my Mac. MP, SB and IRIW come out fine. LB is allowed on ARM but not in RC11.

Still left: graphs for SB, LB and IRIW, and the written proof.

## Problems and interesting results

1. I assumed Swift would use `ldar` for acquire loads, but it uses `ldapr`. I had to redo the MP test with `ldapr`. It still works.
2. For SC loads Swift does use `ldar`. With `ldapr` instead, SB would break.
3. LB doesn't match between RC11 and ARM. RC11 has a stricter rule than standard C11, so this is a known gap, not a Swift bug.

## Files

- `swift/` Swift code for each test
- `asm/` ARM assembly the compiler produced
- `litmus/` herd tests (`.c` for C11, `.arm` for ARM)
- `results/` herd output and a summary table
- `graphs/` execution graphs

