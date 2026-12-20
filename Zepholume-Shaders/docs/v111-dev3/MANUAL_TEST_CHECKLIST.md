# Developer gameplay verification

Compare V1.1.0, Dev.2 and Dev.3 on world copies with the same seed, coordinates, yaw/pitch, resolution, resource packs, loader and mods. Set Ultra with zero overrides and 8 chunks for view and simulation. Keep identical FOV, graphics settings, FPS cap and VSync settings across variants. Record action, timestamp, pack, profile and dimension with each capture.

## End first

- Central island live fight. Capture the dragon against the sky, obsidian, Endermen and crystals. Rotate through the old sky boundary, including both camera pitch directions and low and elevated positions.
- Record the complete death animation and capture immediately, then at +30 and +60 seconds. Capture the same End stone patch and a light source at each timestamp. Check portal, gateway, crystals and eye emissives.
- Outer islands. Compare upper indigo gradient, distant silhouette, chorus textures and fog at matched locations.

## Overworld

- Village, river and rain at day, noon, night and midnight. Capture clear/rain transitions with ticks running. Check rain through transparent water and particles.
- Snow and thunder. Check rain versus snow legibility, foreground opacity, lightning and depth overlap.
- Sunrise, sunset, cloud horizon and sun/moon. Compare face shading and halo rolloff. Check stars.
- Underwater, ice in day and night, torch-lit ice and water, caves and enclosed rooms. Compare surface detail, overlapping transparent faces and lava-camera fog where practical.

## Nether

- Lava lake, fortress, bastion, Basalt Deltas, Soul Sand Valley, Crimson Forest and Warped Forest.
- Compare near and distant lava, magma and fire. Check ash and dense particle effects, brick, blackstone, basalt and netherrack readability.

## Stability and frame times

- Cycle every profile, reload shaders, switch dimensions and load/unload the world. Save the complete log and annotate frame markers.
- Pre-generate chunks for steady-state passes. Allow 30–60 seconds after reload or chunk load. Run at least three 60-second steady-state captures per version and scene, alternating version order. Use a fixed camera and a separate repeatable moving-camera route. Capture chunk generation in its own run.
- Record average FPS, 1% lows and frame-time P95/P99. Use ≥180-second repeat runs if reporting 0.1% lows and retain raw frame times. Keep frame-time capture settings fixed and record GPU/CPU utilization and whether the scene is GPU limited.
