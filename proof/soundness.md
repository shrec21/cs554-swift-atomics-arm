# Is Swift's mapping to ARM sound?

## What I'm proving

Sound means: if the source model forbids an outcome, ARM forbids it too.
ARM is allowed to forbid more. It is never allowed to forbid less.

Both models forbid an outcome the same way: the outcome needs a cycle,
and the model says that cycle can't exist. So it's enough to show that
every edge the source uses to build a forbidden cycle also exists on ARM.
Then the same cycle shows up on ARM, and ARM forbids it too.

## The mapping (from results/mapping.md)

| Swift | ARM |
|---|---|
| store, relaxed | str |
| store, releasing | stlr |
| store, sequentiallyConsistent | stlr |
| load, relaxed | ldr |
| load, acquiring | ldapr |
| load, sequentiallyConsistent | ldar |

## The ARM rules I rely on

1. stlr: every read and write before it in the same thread is ordered before it (ob).
2. ldapr and ldar: every read and write after it in the same thread is ordered after it (ob).
3. ldar only: it is also ordered after any earlier stlr in the same thread. ldapr is not.
4. A read from another thread's write (rfe) and a read of an older value (rb) are part of ob too.

## Case 1: release / acquire

**What the source forbids.** In RC11, a read can't see a write that is older
than one it already knows about. As a graph: no cycle made of hb edges plus
one rb (or co) edge on the same location. hb is built from po and sw.

**Claim.** Every hb path in a forbidden cycle also exists as ob on ARM.

**Case A: the hb path stays inside one thread.** Then it's just po between two
accesses to the same location. ARM never reorders two accesses to the same
location in one thread (its per-location coherence rule), so the cycle is
forbidden on ARM too.

**Case B: the hb path goes between threads.** The only way to cross threads in
hb is sw: a releasing write, then an acquiring read that reads from it. So the
path looks like:

    (anything) --po--> releasing write --rf--> acquiring read --po--> (anything)

On ARM that is:

    (anything) --po--> stlr --rfe--> ldapr --po--> (anything)

- po into stlr becomes ob by rule 1.
- rfe is in ob by rule 4.
- po out of ldapr becomes ob by rule 2.

So the whole path is ob. The rb edge that closes the cycle is in ob by rule 4.
The source cycle becomes an ob cycle on ARM, which ARM forbids.

**Example.** MP: Wrlx x -> Wra y -> Rra y -> Rrlx x, closed by rb back to
Wrlx x. On ARM: str -> stlr -> ldapr -> ldr, closed by rb. Same cycle,
forbidden on both sides (graphs/MP.png, results/MP+rel+acqpc.arm.txt).

**Note.** ldapr is enough here. It only drops rule 3, and this case never
needs an stlr followed by a load in the same thread.

## Case 2: sequentiallyConsistent

**What the source forbids.** All SC accesses must fit into one total order
that every thread agrees on. As a graph: no cycle made only of SC accesses,
linked by po, rf, co or rb. (RC11's real rule, psc, is more detailed. This is
the simple version, and it's the part SB uses.)

**Claim.** Every po edge between two SC accesses becomes ob on ARM.

There are only four kinds of pairs, so I check each one:

| First (SC) | Then (SC) | On ARM | Why it's ob |
|---|---|---|---|
| store | store | stlr -> stlr | rule 1 |
| load | load | ldar -> ldar | rule 2 |
| load | store | ldar -> stlr | rule 1 or 2 |
| store | load | stlr -> ldar | rule 3, only because it's ldar |

The rf, co and rb edges between threads are in ob by rule 4. So the source
cycle becomes an ob cycle on ARM, which ARM forbids.

**Example.** SB: Wsc x -> Rsc y, rb to Wsc y -> Rsc x, rb back to Wsc x.
On ARM: stlr -> ldar, rb, stlr -> ldar, rb. Same cycle, forbidden on both
sides (graphs/SB.png, results/SB+sc.arm.txt).

**Why ldar and not ldapr.** The last row is the only one that needs rule 3.
With ldapr it breaks: stlr -> ldapr is not ob, so the SB cycle never forms
and ARM allows the bad outcome (graphs/SB-ldapr.png,
results/SB+sc-ldapr.arm.txt). That's why Swift uses ldar for SC loads even
though it uses the cheaper ldapr for acquiring loads.

## Case 3: relaxed, and where it breaks

**What standard C11 forbids for relaxed.** Only coherence: accesses to the
same location must agree on one order. ARM keeps that too (same-location
accesses in one thread stay in order), so relaxed is sound for standard C11.

**What RC11 adds.** RC11 also forbids any cycle of po and rf, to rule out
thin-air values. Here the mapping fails. Relaxed becomes plain ldr and str,
and ldr -> str to a different location is not ob on ARM. None of rules 1 to 4
apply, so the po edge is lost and the cycle can't form.

**Example.** LB: RC11 says Never, ARM says Sometimes (graphs/LB.png).
herd's c11_partialSC model, which doesn't have RC11's extra rule, says
Sometimes, which matches ARM (results/LB+rlx.c.c11.txt).

To be sound for RC11, every relaxed load would need a fake dependency or
fence after it, which costs speed. Swift doesn't do that, and neither do
Clang or GCC.

## IRIW: ARM gives more than Swift promises

RC11 allows IRIW for release/acquire, because the cycle uses rb edges on two
different locations, and RA only checks one location at a time. ARM forbids
it, because ARMv8 is multi-copy atomic and puts everything in one global ob
(graphs/IRIW.png). That's still sound, since soundness only needs ARM to
forbid at least as much as the source.

## Conclusion

Swift 6.2's mapping to ARM is sound for release/acquire and for SC. Relaxed
accesses are sound for standard C11 but not for RC11, the same tradeoff every
major compiler makes. The most interesting detail is that Swift uses ldapr
for acquiring loads but ldar for SC loads, and SB shows ldar is required there.

**Limits.** The cases above are argued by hand and checked with four litmus
tests in herd. I didn't cover read-modify-writes (like compare-and-swap),
fences, or other compiler versions.
