# Operation Prism Event Horizon qualification

**OFFLINE QUALIFIED — READY FOR DEVELOPER GAMEPLAY TESTING.**

**Development version** V1.1.1-dev.2. The active checkout began at `66ccba0` with dev.1 release metadata. The earlier Prism ledger and archive inventory identify dev.2 as an unexported checkpoint. The dated “dev-3” evidence directory contained lab reports. The preserved V1.1.0 and dev.1 archives passed their original identity controls. The public GitHub V1.1.0 repository copy matched the preserved SHA-256.

| Offline gate | Result |
|---|---|
| Source, archives and historical identity | The source validator checked 112 program files. The four modes accepted their positive controls. Full legacy regression rejected 44 invalid fixtures, and isolated package tests passed 21 checks. |
| GLSL matrix | Glslang 16.4.0 linked 588 cases covering three dimensions, five official profiles, two feature-override sets and two standalone macro models. All 546 unique pairs passed. |
| Installed loader transformation | Each of Iris 1.11.4, Iris 1.10.8 and Oculus 1.8.0 transformed 315 cases and linked 234 unique pairs. Native 4.6 driver results are recorded separately from glslang. |
| Actual OpenGL 3.3 compatibility | Intel UHD 730 returned 3.3.0 and compatibility profile mask 2 on request. All 930 unique stages compiled and 588 logical program pairs linked in the native context. |
| Synthetic draw and regression coverage | 216 matched draws with three sources and no fixture failures, plus 27 focused ice, lightmap and render-stage controls. The End horizon probe error was at most around 0.00023 normalized RGB. Opaque draw results survived the sky-absent fixture. Modeled dither was stable and alpha was preserved. |
| Performance | The Potato median was 0.9–17.7% faster than dev.1 across the six final runs. Ultra textured sky was 22.7–33.3% faster. Ultra basic sky returned to about 23.7 µs at 512 × 512, and fogged terrain was within the median and P95 tolerance. An isolated high basic-sky P95 and other timing variance are retained in the raw evidence. The Overworld and Nether control medians differed by less than 0.2% across two sessions. |
| Distribution archive | The exact ZIP digest, independently extracted-tree validation and repeated package-build check are recorded in the accompanying packaging evidence. |

The client can suppress sky submission during the boss event. The modern frame graph can omit the pass, while the older pipeline can enter the sky hook and return before its geometry draw. An omitted End sky still displays the loader-cleared background. A late replacement cannot reliably distinguish that background from a valid sky or no-depth blended content with the available attachments. The shaderpack therefore preserves the safe geometry-only behaviour. Potato and basic sky use a flat fog-matched horizon palette, while textured Low through Ultra retain their gradient and stable dither.

The qualification covers authored programs and documented synthetic contracts. Iris and Oculus boot, world-dependent light propagation and ice layer selection, the active fight/death sequence, real translucency and particles, and Minecraft frame pacing need the developer gameplay checklist. The exact OpenGL 3.3 claim covers GLSL 330 authored stages. Installed patched output can require a higher shader language version, including GLSL 410 from Oculus. Three superseded source probes fail the same way in the starting checkpoint and the candidate. Their results are retained beside the newer native and source controls.

Read REPRODUCE.md for the commands and tool pin. Use MANUAL_TEST_CHECKLIST.md for the intended gameplay lanes, and INSTALLATION.md and ROLLBACK.md for development installation and baseline recovery.
