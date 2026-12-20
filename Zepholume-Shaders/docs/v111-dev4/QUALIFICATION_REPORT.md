# Operation Eclipse qualification

**DEV.4 OFFLINE QUALIFIED — READY FOR DEVELOPER GAMEPLAY TESTING**

| Gate | Evidence |
| --- | --- |
| Baseline recovery and preservation | Clean Dev.3 Git baseline, exact distribution hash and 136 line-normalized matched shader entries; historical ZIPs verified after build |
| Manual evidence and diagnosis | 18 screenshots and 645 log lines reviewed; exact Minecraft/Iris route traced and the artifact reproduced with unmodified Dev.3 on Intel WGL |
| Remediation and native behavior | Five profiles recover neutral black edges and retain the visible flash; 24 synthetic flash cases cover alpha, intensity, filtering and camera rotation |
| Regression and stability | 72 comparable scenes match Dev.3 bit for bit; 784 evaluated Overworld and Nether stages match; all tested numerical output is finite |
| Compatibility | Source, conservative legacy and modern variants; 588 links on both WSL glslang and Intel WGL plus 315 transformed links per installed loader |
| GPU performance | Three repeated synthetic runs per workload; flash median 67.730 to 17.985 μs; no repeatable material regression |
| Dev.2 rejection and validator | Original intact in Java ZipFS, rejected installed copy unavailable; CRC-only archive mutation now fails |
| Version and two-build verification | 1.1.1-dev.4, 141 verified entries, 75,151 bytes, independently reproduced and SHA-256 checked |
| Execution boundary | No Minecraft client or server launched; no remote push or publication |

The evidence supports offline qualification. The developer still needs to verify live flash cycles, fight and post-fight transitions, accessibility, reloading and performance in Minecraft. Use the [manual checklist](MANUAL_TEST_CHECKLIST.md). See [root cause](END_RENDERING_ROOT_CAUSE.md), [compatibility](COMPATIBILITY_REPORT.md), [performance](PERFORMANCE_REPORT.md) and [packaging](PACKAGING_REPORT.md).
