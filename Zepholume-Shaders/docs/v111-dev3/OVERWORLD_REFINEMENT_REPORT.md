# Weather, sky and cloud response

The dedicated weather path still samples albedo and lightmap, discards alpha ≤0.001, grades and applies fog. Vertex alpha now multiplies the original ramp by a smooth depth and storm weight. At full storm near the camera the multiplier is 0.54 at night and 0.76 by day. At six blocks or farther it is 0.8528 and 0.9232. Vertex blue falls by at most 11%. Off bypasses this response. Texture and vertex alpha remain multiplicative. Rain and snow share a pass without a portable type bit. No blend or depth property changed.

The night synthetic 0.75 sheet at depth 0.5 yields alpha 0.409 versus 0.749. Tests cover source-over blending, discarded padding and occlusion with a read-only depth attachment. Loader alpha thresholds, overlapping particles, translucent water and snow still require visual review.

Cloud normals and sun direction were already evaluated at vertices. Retain affine view position and per-fragment nonlinear relief. Lift underside factor from 0.64 to 0.71, reduce maximum face gain, slightly cool dusk warmth, darken night and preserve overcast relief. Reduce solar core and moon wide/core factors without altering star or celestial texture routing. No general exposure, cave, vegetation or torch retune was warranted.
