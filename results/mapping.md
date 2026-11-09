# Swift ordering to arm64 instruction (swiftc 6.2.3, -O)

| Swift operation | arm64 instruction | Seen in |
|---|---|---|
| store, relaxed | str | MP |
| store, releasing | stlr | MP |
| load, relaxed | ldr | MP |
| load, acquiring | ldapr (not ldar) | MP |
