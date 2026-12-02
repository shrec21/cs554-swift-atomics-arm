# CS 554 Final Project - Swift Atomics on ARM

Shreyas Chougule

## What I wanted to do

Swift lets you pick an ordering for atomic reads and writes (relaxed, acquiring,
releasing, sequentiallyConsistent). But on my Mac the code actually runs as ARM
instructions, and ARM can reorder things a lot more than x86. I wanted to check
if Swift's orderings still mean the same thing after the compiler turns them into
ARM code. Basically, is Swift's compilation to ARM sound.

For each test I wrote a C11 version and checked it with herd using rc11.cat, then
wrote the same test in Swift, compiled it, and looked at what instructions came
out. Then I wrote an ARM litmus test with those exact instructions and ran it with
herd's ARM model. If ARM allowed something that RC11 didn't, that would mean the
mapping is broken.

## What I got done

I did MP, SB, LB and IRIW, drew the graphs for each one, and wrote up a general
argument in proof/soundness.md. I also ran a few of the tests on my actual chip
with litmus7.

Results:

    Test               Source (RC11)   ARM (Swift's code)     Sound?
    MP  rel/acq        Never           Never  (stlr/ldapr)    yes
    MP  relaxed        Sometimes       Sometimes (str/ldr)    yes
    SB  seq_cst        Never           Never  (stlr/ldar)     yes
    LB  relaxed        Never           Sometimes (ldr/str)    no for RC11, yes for C11
    IRIW rel/acq       Sometimes       Never  (stlr/ldapr)    yes

So RA and SC are fine. Relaxed is fine for normal C11 but not for
RC11. I didn't look at compare-and-swap, fences, or other compiler versions.

## Problems and interesting things

I assumed in my proposal that acquire loads would compile to ldar, but Swift
actually uses ldapr, which is a bit weaker. So I had to add a new MP test with
ldapr. It still works for MP.

For SC loads Swift does use ldar. I tried SB with ldapr instead and herd said
the bad outcome becomes possible, so ldar is actually needed there. That was
probably the most interesting part, since it shows why the compiler picks
different instructions for acquire and SC.

LB was confusing at first. ARM allows it but RC11 doesn't, which looked like a
bug. It turns out RC11 has an extra rule against po/rf cycles that normal C11
doesn't have. When I ran it with c11_partialSC instead, it was allowed there too.
Other compilers like Clang do the same thing, so it's not really a Swift problem.

IRIW was the opposite. RC11 allows it but ARM doesn't, since ARMv8 is multi-copy
atomic. That's still fine because ARM is being stricter, not looser.

On the real chip, plain MP showed the reordering 19 times out of a million runs.
The stlr/ldapr version and LB never showed up. But macOS can't pin threads to
cores, so the threads didn't overlap much, and I wouldn't read too much into the
"never" results.


## Files

swift/ - the Swift version of each test
asm/ - the ARM assembly swiftc gave for each one
litmus/ - herd tests, .c ones for the C11 side and .arm ones for the ARM side
results/ - herd and litmus7 outputs, mapping.md (Swift ordering to ARM
instruction) and summary.md (all results together)
graphs/ - execution graphs for MP, SB, SB with ldapr, LB and IRIW
proof/soundness.md - the soundness argument

To rerun something, for example MP:

    swiftc -O -S -parse-as-library -module-name MP swift/MP.swift -o asm/MP.s
    herd7 litmus/MP+rel+acqpc.arm.litmus
    herd7 -model rc11.cat litmus/MP+rel+acq.c.litmus

I used swiftc 6.2.3 and herdtools7 7.58 on macOS 15.6.1 (Apple Silicon).

## LLM Usage

I used Claude to help me plan the steps, understand some of the ARM instructions and herd output, and clean up my writing. I ran all the tests myself.
