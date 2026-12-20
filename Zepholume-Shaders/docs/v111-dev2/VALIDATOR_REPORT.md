# Validator and distribution contracts

| Mode | Invocation inputs | Contract |
|---|---|---|
| Source | `-Mode Source -Root <source>` | Docs and scripts, shaders, wrappers, includes, pairs, colour targets, metadata and profile matrix |
| Extracted | `-Mode Extracted -Root <pack>` | Allowlisted install tree, including license and attribution, and its own shader/metadata checks |
| Zip | `-Mode Zip -Package <zip>` | Safe paths and root, case/component uniqueness, extraction bounds and the full extracted contract. Supply `-ReferenceSource <source>` for independent byte comparison |
| Historical | `-Mode Historical -Package <zip> -ExpectedVersion <baseline>` | Identity against the SHA-256 pins of the preserved V1.1.0 and V1.1.1-dev.1, using each baseline's original bytes and layout |

Legacy `-Package` keeps source-equivalence checking by default. There is no need for an intervening extraction when invoking ZIP mode. ZIP checks include implicit directory casing, file/directory conflicts, duplicate entries, symlinks, unsafe separators and traversal including drive paths. Content checks are run on a private temporary extraction after the layout checks. The packager validates staged bytes against source before any promotion. The existing digest pins accept preserved bytes across machines without requiring historical packs to match current metadata.

Run `scripts/tests/distribution-tests.py <Releases>` for positive checks of all four modes and fault-injection cases. The independent historical hashes are listed in ROLLBACK.md. Validation ZIPs are throwaway fixtures.

The latest full validator suite rejected 44 invalid fixtures. The packaging regression suite passed 21 checks. The focused distribution suite accepted source, extracted, archive, source-equivalent and pinned historical inputs and rejected the independently altered controls.
