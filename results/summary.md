# Results: Swift atomics on ARM (swiftc 6.2.3, -O, Apple Silicon)

Sound means: ARM never allows an outcome the source model forbids.

| Test | Orderings | Source (RC11) | ARM (what Swift emits) | Sound? |
|---|---|---|---|---|
| MP | releasing / acquiring | Never | Never (stlr / ldapr) | yes |
| MP | all relaxed | Sometimes | Sometimes (str / ldr) | yes |
| SB | sequentiallyConsistent | Never | Never (stlr / ldar) | yes |
| SB | SC with ldapr (hypothetical) | Never | Sometimes | no |
| LB | all relaxed | Never | Sometimes (ldr / str) | no vs RC11, yes vs C11 |
| IRIW | releasing / acquiring | Sometimes | Never (stlr / ldapr) | yes, ARM stricter |

## Findings

1. Swift compiles acquiring loads to ldapr, not ldar. MP is still safe with it.
2. Swift compiles SC loads to ldar. SB shows ldapr would break SC, so this choice is required.
3. LB is allowed on ARM but forbidden by RC11's no po+rf cycle rule. The C11 model
   (c11_partialSC) allows it, so the mapping is sound against the standard-style model.
   Every major compiler makes this same tradeoff.
4. IRIW is allowed by RC11 for release/acquire but forbidden on ARM, because ARMv8
   is multi-copy atomic. ARM gives more than Swift promises, which is safe.

## On real hardware (litmus7, Apple Silicon, macOS 15.6)

| Test | herd (ARM model) | Runs | Bad outcome seen |
|---|---|---|---|
| MP plain (str/ldr) | Sometimes | 1M | 19 times |
| MP stlr/ldapr (Swift output) | Never | 10M | never |
| LB plain (Swift output) | Sometimes | 10M | never |

macOS can't pin threads to cores, so the threads overlapped in only a small
share of runs. "Never" here is supporting evidence, not proof.
