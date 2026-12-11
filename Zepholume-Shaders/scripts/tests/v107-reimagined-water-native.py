"""Native production water invariants; standalone synthetic draws, not Minecraft."""
import importlib.util
from pathlib import Path

here = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('water_fixture', here / 'v107-water-specular.py')
fixture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fixture)
root = here.parents[1] / 'shaders' / 'lib'
native = fixture.NativeFixture((root / 'common.glsl').read_text(), (root / 'water.glsl').read_text())
try:
    for tier in (1, 2, 3, 4):
        case = dict(tier=tier, dimension='Overworld', normal=(0., 1., 0.),
                    view=(0., 1., 0.), sun=(0., -1., 0.), moon=(0., -1., 0.),
                    rain=0., colour=(0.35, 0.5, 0.5), sky=(0.8, 0.9, 1.0), exposure=0.)
        dark_sky = native.draw({**case, 'sky': (0., 0., 0.)})
        bright_sky = native.draw(case)
        assert max(abs(a-b) for a,b in zip(dark_sky, bright_sky)) < 1e-6, 'enclosed sky leaked'
        # Nighttime with realistic dark night water: no sun specular, open reflection increases brightness
        # at both face-on and grazing angles with grazing > face.
        night_dark = {**case, 'colour': (0.05, 0.08, 0.10)}
        night_closed = native.draw(night_dark)
        night_face = native.draw({**night_dark, 'exposure': 1.})
        night_grazing_off = native.draw({**night_dark, 'view': (0.995, 0.09987, 0.)})
        night_grazing_on = native.draw({**night_dark, 'view': (0.995, 0.09987, 0.), 'exposure': 1.})
        night_face_delta = sum(a-b for a,b in zip(night_face, night_closed))
        night_grazing_delta = sum(a-b for a,b in zip(night_grazing_on, night_grazing_off))
        assert night_grazing_delta > night_face_delta > 0., (tier, night_face_delta, night_grazing_delta)
        # Nighttime with bright cyan biome wash: since V1.0.8/V1.0.9, tiers >= 2 tame bright biome-blue
        # transmission on exposed night water (openNight), so face_delta on bright cyan can be negative
        # while grazing reflection still dominates face-on response.
        face = native.draw({**case, 'exposure': 1.})
        grazing_case = {**case, 'view': (0.995, 0.09987, 0.)}
        grazing_off = native.draw(grazing_case)
        grazing_on = native.draw({**grazing_case, 'exposure': 1.})
        face_delta = sum(a-b for a,b in zip(face, bright_sky))
        grazing_delta = sum(a-b for a,b in zip(grazing_on, grazing_off))
        assert grazing_delta > face_delta and grazing_delta > 0., (tier, face_delta, grazing_delta)
        if tier == 1:
            assert face_delta > 0., (tier, face_delta)
    print('PASS: 36 native water draws; tiers 1-4; exposure isolation, day/night grazing reflection; Minecraft NOT TESTED')
finally:
    native.close()
