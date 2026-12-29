# Finalized V1.1.1 baseline (Operation Velocity)

| Item | Verified value |
|---|---|
| Stable source revision and tag | c1c6ba4bce33bae49de03a253379aaadc2858c80 / v1.1.1 |
| Original finalized checkout | C:\Users\acebi\.codex\worktrees\operation-eclipse\Zepholume-Shaders |
| Archived source | C:\MinecraftJavaMods\Zepholume Shaders\Releases\V1.1.1\Zepholume-V1.1.1-source.zip |
| Source archive SHA-256 | ab03ac169c5922a740ee7dde415d1d687ddd06ceac2acc60b66cf0f49463f7f4 |
| Distribution | C:\MinecraftJavaMods\Zepholume Shaders\Releases\V1.1.1\Zepholume-Shaders-1.1.1.zip |
| Distribution size | 77,265 bytes; 141 entries |
| Distribution SHA-256 | 07813e98d1d40861ee973656cabbc418ad3d01efde2a25407c5b8786c4c4c4f8 |
| Development checkout | C:\MinecraftJavaMods\Zepholume Shaders\_v112-development |
| Original Git state | Stable tagged checkout clean; isolated local clone branch velocity-dev1 starts at same commit, no uncommitted changes |

Sentinel independently compared the archived source with Git archive of the stable commit: 403 file payloads and inventory matched byte-for-byte. The independently extracted ZIP distribution matches the corresponding 141 archived source payloads exactly. Both archive CRC checks passed, along with the case-fold uniqueness check. The prior release manifest and SHA256SUMS independently confirm both digests. The project organizational root is an unborn master with untracked directories, and the unrelated nested historical checkout at V1.0.6 was already dirty. Its existing changes concerned CI, tooling/output safety and documentation. Both remain outside the development clone. The earlier _v111-development checkout is clean at 6dfcf0f35902f8f9dddab40392f12fb0727d192c, the Dev.3 history, and remains outside this operation.

Primary baseline is always the stable V1.1.1. Historical 1.0.9 and 1.1.0 reports are context for changes in architecture and cost. Their visuals cannot serve as acceptance references. Prior Dev.4 and Zenith qualification recovered the modern End flash geometry route, retained native additive flashes, and demonstrated the importance of exact frame/camera/alpha conditions. Earlier weather sampling-order, nonlinear water-distance and camera-space regressions motivate the restrictions on stage hoisting and sampler scheduling. The baseline's documented native lightmap, late fog gates, dimension-specialized routes, and five profile defaults are retained.

Installed primary instance metadata confirms Minecraft 1.20.1, Forge 47.4.32, Oculus 1.8.0 and Compilium 1.1.0-dev.1. The secondary installed loader lanes are Iris 1.10.8 (1.21.11) and 1.11.4 (26.1.2). Intel UHD Graphics 730 driver 32.0.101.7085 is present. Installed metadata and offline transform results do not establish live gameplay compatibility.
