# Swift ordering to arm64 instruction (swiftc 6.2.3, -O)

| Swift operation | arm64 instruction | Seen in |
|---|---|---|
| store, relaxed | str | MP |
| store, releasing | stlr | MP |
| load, relaxed | ldr | MP |
| load, acquiring | ldapr (not ldar) | MP |
| store, sequentiallyConsistent | stlr | SB |
| load, sequentiallyConsistent | ldar (not ldapr) | SB |

Note: acquiring loads use ldapr, but SC loads use ldar. SB+sc-ldapr shows
ldapr would let SB's bad outcome happen, so ldar is required for SC.
