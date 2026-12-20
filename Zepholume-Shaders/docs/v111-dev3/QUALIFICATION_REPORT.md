# Dev.3 offline qualification

**DEV.3 OFFLINE QUALIFIED — READY FOR DEVELOPER GAMEPLAY TESTING**

| Gate | Evidence |
|---|---|
| Baseline identity | 6346e6bbdd6314abaf3adcd2867e089d679e45ba, matching Dev.2 SHA-256 and archive/source equivalence |
| Evidence | 18 images measured and all 669 log lines reviewed. One extra Nether save has no matched input. |
| End | Synthetic rim/clear and sky/terrain comparisons passed, with material-specific bounded incident-light correction. |
| Other visual packages | Weather, cloud, water, ice and Nether code deployed in the candidate and exercised by the regression suite. |
| GPU cost | Target medians pass. End fan and stone together add 22.00 µs in the two 512² tests, within the 25 µs synthetic engineering budget. See performance report for tail risks. |
| Structural, reference and native checks | 112 programs structurally checked, 546 unique reference links, 966 native stages and 588 native pairs. |
| Installed loader patchers | 315 logical transformations per lane across two Iris versions and Oculus. Each lane's 234 unique pairs pass native OpenGL 3.3 linking. |
| Profiles | Five shipped profiles and two override cases compiled. No setting identifiers removed or renamed. |
| Regression and distribution | 234 targeted draws, 216 comparative scenes, 27 lighting/stage controls, 44 validator negatives and 21 package checks. Historical hashes preserved. |
| Reproducibility | Independent byte-identical builds and extracted content verification. See manifest and packaging verification. |
| Developer handoff | Manual checklist covers matched world state, visual comparisons, reloads and frame timing. |

Qualification covers offline evidence. Gameplay still needs developer verification, with priority on the actual Iris boss-fog frame graph, End light transitions, weather/water ordering, ice frame-time tails and Oculus runtime. Runtime or release approval has not been granted. Neither gameplay nor publication was performed.
