# Description validation report

Audit date: 2026-12-11. **Verdict: review draft; not yet cleared for publication.** CurseForge did not list final V1.1.0 when checked, and live CurseForge editor sanitization and public image delivery were not verified. Recheck availability and update the status notice before publishing after the final file appears. This report assesses the draft, not Minecraft runtime behavior.

## Quality gates

| Gate | Result | Evidence or remaining limitation |
| --- | --- | --- |
| G1 | PASS | Repository release ZIP inspected; embedded changelog identifies V1.1.0 and promoted Dev.5 payload. SHA-256 `61808b6c9295e3987b0b7540e81f719658a3d224b471073cc55525ec0d55f158`; see claims audit. |
| G2 | PASS | Files page checked: V1.0.9 stable and V1.1.0 Beta4 beta, no final listed. Draft explicitly states final not listed and links the general Files page; status must be rechecked at publication. |
| G3 | PASS | Hero, seven feature cards and profile graphic are integrated across relevant sections. |
| G4 | PASS | Captions identify Dev.5 or Dev.4 capture provenance; profile graphic is explicitly Dev.5. Final archive, historical gameplay and offline validation are not presented as equivalent tests. |
| G5 | PASS | No FPS values or universal speed assertions. Architectural choices are qualified as design rather than measured gameplay performance. |
| G6 | NOT VERIFIED | Nine selected files exist in the public repository and decoded locally, but anonymous HTTPS delivery of each raw GitHub URL could not be tested in this restricted execution environment. |
| G7 | PASS | Static whitelist check against CurseForge's published allowed tags, attributes and CSS properties passed. This is not proof of live editor sanitization or image-host acceptance. |
| G8 | PASS | Standalone preview visually reviewed at 1440 × 1000, full-page capture; nine repository image files rendered and decoded. |
| G9 | PASS | Standalone preview visually reviewed at 390 × 844, full-page capture; no horizontal overflow detected. Captions remain readable, although text baked into graphics is small. |
| G10 | NOT VERIFIED | Text destinations were inspected through public web retrieval, except docs directory could not be independently opened by that route. All image paths matched repository originals and decoded in local preview, but direct public HTTP requests were not independently verified. |
| G11 | PASS | Existing author/copyright/Apache attribution preserved. Existing root description contained no authorized affiliate banner. |
| G12 | PASS | Markdown fallback provided. |
| G13 | NOT VERIFIED | Work is scoped to description and support documentation; confirm the final branch diff when the PR is created. No shader source, archive, original branding or license edits are part of this draft. |
| G14 | NOT VERIFIED | Requested files are prepared locally; verify successful export and any PR/patch after handoff. |

## HTML, links and image checks

The production fragment uses `div`, `p`, `img`, `h1`, `h2`, `h3`, `strong`, `a`, `ul`, `ol`, `li`, and `code`; all appear in the [CurseForge supported list](https://support.curseforge.com/support/solutions/articles/9000284625-supported-html-tags-css-for-project-descriptions). Only documented `href`, `src`, `alt` and `style` attributes are used. CSS properties are `background-color`, `border`, `color`, `font-family`, `line-height`, `font-size`, `text-decoration`, and `width`, which are documented. No script, stylesheet, iframe, animation, hover dependency or fixed-width content is used. Actual editor rewriting and live platform rendering remain untested.

Nine images have descriptive alt text and width 100% with natural proportions. Repository originals total 6,492,281 bytes (approximately 6.49 MB); remote download latency and behavior on mobile are unmeasured. Two daylight cards reuse the same underlying gameplay scene, a conscious trade-off to include all requested feature assets. GitHub's branch-based image URLs may change if assets are moved. Confirm that each image displays in an anonymous browser and in the CurseForge editor before publication.

The profile graphic displays profile, cloud and water tiers `0,1,2,3,4`, weather `0,1,1,2,3`, and material `0,0,1,2,2` from Dev.5. These displayed rows were compared with final archive `shaders/shaders.properties` and match its corresponding preset values. The figure is configuration information, not frame-rate evidence.

## Preview method and limits

Desktop and mobile images are full-page Chromium screenshots of the standalone preview at the viewport sizes above. Since direct GitHub network access from the execution host is restricted, image requests were intercepted and fulfilled using the matching original files obtained from the repository; all nine had nonzero natural dimensions. The screenshots are therefore layout previews, not evidence that remote URLs load in an end user's browser, or that CurseForge preserves the fragment. No Minecraft launch or new in-game test was performed.

## Before publishing

1. Verify the final V1.1.0 file is publicly available on the Files page and revise the current availability notice; do not link a beta as final.
2. Open each image URL anonymously, then paste into the actual CurseForge HTML editor and verify sanitization, images, desktop and mobile behavior.
3. Confirm final branch diff contains only the intended documentation changes. Recheck release status, links and any platform moderation feedback.
