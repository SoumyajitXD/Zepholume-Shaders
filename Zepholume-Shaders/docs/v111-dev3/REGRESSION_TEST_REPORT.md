# Regression tests

- validate.ps1 -Mode Source passed. validate-tests.ps1 exited 0 with 44 invalid fixtures rejected and the math suite passed. Optional V1.0.4 fixture was absent. metadata-version-tests.ps1 passed positive version and wrong-version, mismatched README and traversal cases.
- package-tests.ps1 passed 21 checks. distribution-tests.py and archive-path-regression.py passed. Source and both output ZIP/extracted forms passed.
- prism-atmosphere.py passed 234 distinct draws including five profiles, rim/ray stability and absolute clear endpoint, ambient saturation and neutral/zero/extreme local light, transient input interpolation, blended occlusion and read-only depth, zero-normal water/ice across media, cloud interpolation and Nether fog endpoints.
- prism-scenes.py passed 216 cases. Four intentionally retuned controls now check signed RGB bounds plus exact alpha. Other controls retain pixel identity. Portal/gateway stand-ins, sky-alpha/discard and dither controls passed.
- prism-light-fixtures.py passed 27 cases including underwater, local water lighting, sky stages and camera medium.
- Initial Dev.3 validator regression exposed a stale expression check and initial scene replay exposed the Dev.2 era dimension-identity expectation. Both were replaced with behavior-specific checks, then passed. Earlier runs against Dev.2 used the unchanged tests. The authoritative full baseline replay is recorded under verified/runs.txt and the native WSL fallback replay.

Raw evidence contains commands and process exits. The baseline metadata test prints success after intentionally invoking a negative child command. The legacy run collector recorded that child's stale exit. It was replayed under a fresh PowerShell process for an independent top-level status.
