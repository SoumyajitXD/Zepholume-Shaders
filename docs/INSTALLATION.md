# Installing Zepholume Shaders

> **Current release guidance (V1.1.1, December 2026):** Download a V1.1.1 file from [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all) when available for your Minecraft version. Put the intact ZIP in your instance's `shaderpacks` folder, select it using Iris or a compatible Oculus setup, and start with Balanced. Keep V1.1.0 for rollback. The [V1.1.1 GitHub archive](../Releases/Zepholume-Shaders-1.1.1.zip) is now present. The V1.0.9 steps below are preserved as an **historical build and integrity reference**, not current installation advice. For release-specific compatibility, see [V1.1.1 compatibility](../Zepholume-Shaders/docs/COMPATIBILITY_MATRIX.md).


Zepholume is a **Minecraft Java Edition** shader pack. It does not include Minecraft, Iris, Oculus, a mod loader or Java.

## Download or build the archive

- [Download V1.0.9 ZIP](../Releases/Zepholume-Shaders-1.0.9.zip) — the original selected release archive.
- [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files) — choose a published file for your setup.
- [Older GitHub ZIP archives](../Releases/).

The archived V1.0.9 ZIP SHA-256 is `581835eff195703e61293047ae05a0035a601cf356360365b89cadef7d272613`.

To build from a clean V1.0.9 source checkout, run PowerShell 7 from the nested `Zepholume-Shaders/` directory:

```powershell
pwsh -NoLogo -NoProfile -File ./scripts/validate.ps1
pwsh -NoLogo -NoProfile -File ./scripts/package.ps1 -RequireCleanSource
```

The packager writes `dist/Zepholume-Shaders-1.0.9.zip` and refuses to overwrite existing output. Rebuilt archives can differ from the published ZIP because of updated README/changelog content or compression metadata. See [build instructions](../Zepholume-Shaders/README.md#build-and-validate).

For a downloaded ZIP, use `Get-FileHash -Algorithm SHA256 -LiteralPath ./Zepholume-Shaders-1.0.9.zip` (Windows), `sha256sum` (Linux) or `shasum -a 256` (macOS). Compare the digest against the exact distributed archive, not a development build. See [Compatibility](COMPATIBILITY.md) before choosing a version.

## Install with Iris

1. Create a suitable Minecraft Java instance with **Iris** and the dependencies required by the chosen version (generally Sodium).
2. Launch the instance once to establish its game directory.
3. Obtain the desired shaderpack ZIP using one of the options above.
4. Copy the **intact ZIP** into the instance's `shaderpacks` directory. **Do not extract it.**
5. Launch Minecraft, open the shader-pack menu, and select Zepholume.
6. Start with **Balanced**. Move to Low/Potato if needed for performance.
7. If anything looks wrong, preserve `latest.log` and retest in a minimal instance.

V1.0.9 has standalone GLSL and mock-loader evidence, but no recorded exact-ZIP gameplay qualification. Historical Iris patcher and Minecraft candidate tests do not qualify this release.

## Install with Oculus (unqualified compatibility path)

Create a Forge instance with compatible **Oculus**, **Embeddium** and dependencies, then copy the ZIP into its `shaderpacks` directory and select Zepholume. A staged 1.20.1 stack used Forge 47.4.22, Oculus 1.8.0, Embeddium 0.3.31 and Java 17. V1.0.8 was checked with the Oculus 1.8.0 standalone patcher; V1.0.9 **has not completed Oculus gameplay qualification**.

Experimental modern Oculus ports have additional limitations. OptiFine is not supported or tested.

## Find the shaderpacks directory

The default Minecraft game directory varies by OS. On Windows, use:

```text
%APPDATA%\.minecraft\shaderpacks
```

On Linux, the default is `~/.minecraft/shaderpacks`; on macOS, it is `~/Library/Application Support/minecraft/shaderpacks`.

Third-party launchers and per-instance profiles can use a different game folder. Use the one belonging to **the actual instance you launch**. Create its `shaderpacks` directory if needed. The ZIP must have `shaders/` directly at its root; do not nest an extracted folder inside another folder.

## Profiles and updating

Balanced is recommended. Potato, Low, High and Ultra scale optional work. No controlled V1.0.9 gameplay FPS improvement is established.

When updating, quit Minecraft, keep the previous ZIP as a rollback option, place the new archive in the correct instance, select it, and re-check the chosen shader profile. Existing option values can persist across updates. If your loader stores a sidecar such as `Zepholume-Shaders-1.0.9.zip.txt`, back it up before resetting shader options. To roll back, disable the new pack and select the previous ZIP; keep its corresponding settings file if you have one.

## Diagnosing a failure

Test in an isolated instance; record the Minecraft version, shader loader, profile, GPU/driver, full `latest.log` and screenshot. V1.0.9 retains prior waterfall and hand-lightmap fixes and revises directional lighting, cloud and water response. Test the exact problem scene and archive before treating any source fix as a confirmed in-game fix.

See [Troubleshooting](TROUBLESHOOTING.md), [Compatibility](COMPATIBILITY.md) and [Changelog](../Zepholume-Shaders/CHANGELOG.md).
