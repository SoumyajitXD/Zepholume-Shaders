# Distribution verification

The installable archive is **Zepholume-Shaders-1.1.1-dev.4.zip**, 75,151 bytes, 141 entries, SHA-256 `2df1c14e4ae7687439793517acaec069b786d11c813d498ecf9f939e4f44a144`. It was built twice from clean source commit `ce463dd130ed617708ef8902fc29e23b234d42c7`; both ZIPs and entry manifests are byte-identical. Both outputs passed source-bound ZIP checks, independent extraction and structural validation, Java ZipFS root discovery, Java ZipFile reading and CRC, and independent Python per-entry SHA-256 checks against the manifest and both extracted trees.

The shader tree starts at the ZIP root. LICENSE, NOTICE and third-party notices are included. The pack includes no development docs, test fixtures, telemetry or local configuration. The historical 1.0.9, 1.1.0, Dev.1, Dev.2 and Dev.3 ZIP hashes and the clean Dev.3 checkout were verified after building Dev.4. [Packaging record](evidence/packaging.json) · [Historical recheck](evidence/historical-after.txt)
