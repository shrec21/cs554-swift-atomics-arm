# CS 554 Project: Swift Atomics on ARM

Shreyas Chougule

## What I set out to do

Check if Swift's atomic orderings still work correctly after the compiler turns them into ARM instructions. I compare what the C11 model (RC11) allows with what the ARM model allows for the same test, using herd, and then argue it in general.

## How much is done

All of it. I ran MP, SB, LB and IRIW on both sides using the instructions Swift actually produces on my Mac, drew the execution graphs for each, and wrote the soundness argument.

Result: the mapping is sound for release/acquire and for SC. Relaxed accesses are sound for standard C11 but not for RC11.

## Interesting challenges and results

1. I assumed Swift would use `ldar` for acquire loads, but it uses `ldapr`. I had to redo the MP test with `ldapr`. It still works.
2. For SC loads Swift does use `ldar`. With `ldapr` instead, SB would break, so that choice is required.
3. LB doesn't match between RC11 and ARM. RC11 has a stricter rule than standard C11, so this is a known gap that every major compiler has, not a Swift bug.
4. IRIW goes the other way: RC11 allows it but ARM forbids it. That's still sound.

## Files

- `swift/` Swift code for each test
- `asm/` ARM assembly the compiler produced
- `litmus/` herd tests (`.c` for C11, `.arm` for ARM)
- `results/` herd output, the Swift to ARM mapping table, and a summary table
- `graphs/` execution graphs for every test
- `proof/soundness.md` the soundness argument

I used Claude to help plan steps, explain ARM instructions, draw the graphs from my results and draft the writeups.
