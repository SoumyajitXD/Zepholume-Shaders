# V1.1.2 known issues

- Remaining 3 of 5 profiles (`Potato`, `Low`, `High`) were not runtime-tested in the `1.1.2-dev.2` verification session.
- MC 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6) was not runtime-tested in the `1.1.2-dev.2` verification session.
- No live in-game V1.1.1 vs V1.1.2 FPS/frametime delta was measured in that session; synthetic/WGL timings cannot establish game-wide FPS.
- New game/loader revisions may change the native sky mesh or draw route; OptiFine flash routing and third-party replacement meshes are unverified.
- Ice tint uses camera-water state and cannot identify every submerged block viewed from above water.
- Historical Dev.2 archive discovery failure was unreproduced with the preserved ZIP; rejected installed bytes were unavailable.
- One historical Dev.3 screenshot showed a faint living dragon; entity exposure was retained.
