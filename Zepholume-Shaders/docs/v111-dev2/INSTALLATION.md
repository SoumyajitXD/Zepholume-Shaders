# Installing a qualified developer candidate

Use the installation ZIP only if the qualification report explicitly records an offline pass and supplies the archive SHA-256. Keep preserved baselines available as separate ZIPs. Run `Get-FileHash -Algorithm SHA256 -LiteralPath <zip>` and compare all 64 hex digits. Confirm that the ZIP contains `shaders/shaders.properties` at its root, along with license, notice and attribution files.

Place the intact ZIP in the intended Minecraft instance's `shaderpacks` folder. Select the candidate in the shaderpack menu, load the initial Ultra profile, and use the manual checklist. Repeat the selected profile cases in each applicable loader, using the matching world and test state.
