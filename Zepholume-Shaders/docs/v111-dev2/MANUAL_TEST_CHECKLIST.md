# Developer gameplay test checklist

Use this checklist once an offline-qualified ZIP is available. Start with separate copies or snapshots of the same End test world from before the dragon fight and after the first defeat. Note exact Minecraft, Iris/Oculus, Sodium/Embeddium, GPU driver, render distance, resolution, shader profile and all overrides. Keep resource packs, advancement/world state, camera position, and video options comparable. Use the same settings for V1.1.0, dev.1 and the candidate.

## End render states

- [ ] Enter the End before defeat. Pan from horizon to zenith and from void to mainland. Record sky colour, gradients, horizon seams and texture/grain behavior. Capture a view before and after the boss bar appears where reproducible.
- [ ] During active combat, repeat the view with the boss event in range. Note sky changes independently from terrain lighting. Inspect End crystals, Endermen, the dragon model, breath, particles, and nearby transparent geometry.
- [ ] Record the entire death animation. Mark the first rays, boss-bar removal, exit portal opening and when any sky change occurs. Check rays for visible colour, opacity, occlusion and absence of abrupt disappearance.
- [ ] Immediately after defeat, revisit the same viewpoint. Observe portal tiles and terrain separately. Inspect at different camera elevations and orientations under the same settings.
- [ ] Leave and re-enter the End twice post-defeat. Save and reload while looking at the same view. Reload the shaderpack and switch profiles in place. Check for stale sky or wrong-dimension fog after each action.
- [ ] Travel through the exit portal and an End gateway. Inspect nearby particles and the gateway beam, then view the void and terrain horizon from the outer islands.
- [ ] Move between Overworld, Nether and End in both directions with Potato, Low, Balanced, High and Ultra. Verify that each dimension uses the expected program and that the End transition has no colour spill into other dimensions.

## Regression checks

- [ ] Overworld at dawn, noon, dusk and night. Inspect sun, moon, clouds, rain/snow, weather particles, emissives and fog at the render-distance boundary.
- [ ] Nether fog in multiple biomes, including boundaries. Check lava and status/medium fog independent of open-air tint.
- [ ] Test clear water from above and below, underwater fog and a dark cave transitioning past a torch or sea lantern. Compare local-light response and transparency at matched camera positions.
- [ ] Compare surface ice in daylight, unlit exposed nighttime, torchlit darkness, and submerged ice seen both from above water and below it. Test transparent and opaque ice paths at oblique angles.
- [ ] Inspect opaque and blended terrain, hand/held item, entities, particles, local lighting and emissive blocks after pack and dimension transitions.

## FPS and frame time

- [ ] At fixed resolution and distance, disable VSync and FPS cap or record their unchanged settings. Allow the same warm-up after world entry and shader reload. Capture at least three runs per variant at the same camera route. Use preserved copies of the same boss state to compare variants.
- [ ] Include End sky-only, horizon, high-opacity terrain, active combat/death rays and at least one Overworld and Nether control. Alternate run order. Record median frame time, P95/P99, duration, sample count, and any visible stutter. Record FPS as a secondary measure.
- [ ] Record screenshots/video and issue location with stage, coordinates, loader and profile, and compare at least Potato and Ultra across all three versions. Close the game only from your manual session.
