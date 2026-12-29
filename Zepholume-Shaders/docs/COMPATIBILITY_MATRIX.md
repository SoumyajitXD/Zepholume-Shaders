# V1.1.2 compatibility

V1.1.2 (Operation Velocity) retains the GLSL 330-compatible rendering path and the V1.1.1 visual baseline. A compatible OpenGL driver and shader loader are required. OptiFine flash routing and third-party replacement sky meshes remain unverified.

## Manual runtime verification

The code-frozen `1.1.2-dev.2` candidate (promoted without functional shader/rendering changes to V1.1.2) was manually checked on:

- Minecraft 26.1.2
- Fabric Loader 0.20.1
- Java 25
- Iris 1.11.4+mc26.1.2
- Sodium 0.9.2
- Intel UHD Graphics 730, OpenGL 3.3

Balanced loaded cleanly. Ultra passed visual inspection across the Overworld (day, noon, night and midnight; clear and rain), the Nether (crimson forest and lava lake), and the End (pre-/post-dragon, exit portal, outer islands and gateway). The session reported zero shader errors or warnings.

## Offline qualification

Offline checks verified compilation and linking across 112 program files and all five quality profiles on Intel UHD Graphics 730 (OpenGL 3.3 / GLSL 3.30, driver 32.0.101.7085). Synthetic WGL visual fixtures and GPU timer queries cover selected shader paths. These checks do not establish whole-game Minecraft FPS or universal runtime compatibility.

## Not runtime-tested in that session

- Potato, Low and High profiles.
- Minecraft 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6).
- A live in-game V1.1.1 vs V1.1.2 FPS or frametime comparison.

CurseForge game-version tags are distribution metadata, not proof that every listed Minecraft, loader and driver combination has been tested. For detailed release scope, see the [V1.1.2 release notes](RELEASE_NOTES.md) and [known issues](KNOWN_ISSUES.md).
