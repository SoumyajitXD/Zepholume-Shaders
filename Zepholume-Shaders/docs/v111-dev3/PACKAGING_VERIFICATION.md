# Packaging verification

The pack uses the established Operation Prism local output convention. Two clean invocations of scripts/package.ps1 -RequireCleanSource produce distinct staging directories for a single source revision. Compare raw bytes, ZIP inventory and per-entry SHA-256, generated manifests, hash sidecars and hashes of independent extractions. Validate each ZIP against source and each extracted folder separately. Verification also maps archive entries to Git blobs and checks license and notice line normalization.

The initial Dev.3 production build at 15a5275 was 74,741 bytes with 141 entries and SHA-256 A831183DADA91AB65182624B28571943E98C2B8C09D7A9DF7E8115A8033CC4DE. The final build is checked again after the reporting and benchmark-tool commits. The adjacent distribution manifest records its precise source revision and entries.

Preserved archive hashes were verified before engineering and again after packaging.

| Version | SHA-256 |
|---|---|
| 1.0.9 | 581835EFF195703E61293047AE05A0035A601CF356360365B89CADEF7D272613 |
| 1.1.0 | 61808B6C9295E3987B0B7540E81F719658A3D224B471073CC55525EC0D55F158 |
| 1.1.1-dev.1 | 9E31FD4BE9D13C7A2EB9152AF09E72FF87D0E6FEC9656D731B0E5388C8E50510 |
| 1.1.1-dev.2 | EC2F566A82100080471B3BE8EF97F0391FF662E142969A0BDFB2124AEBBF3ADA |
