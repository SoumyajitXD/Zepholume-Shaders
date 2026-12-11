"""Native source-derived fog and dimension sky regression tests; no Minecraft installation involved."""
import ctypes as C
import importlib.util
import json
import math
from pathlib import Path
import sys

sys.dont_write_bytecode = True
root = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('fixture', Path(__file__).with_name('v107-water-specular.py'))
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
common = (root / 'shaders/lib/common.glsl').read_text(encoding='utf-8-sig')
atmosphere = (root / 'shaders/lib/atmosphere.glsl').read_text(encoding='utf-8-sig')
dimension_atmosphere = (root / 'shaders/lib/dimension_atmosphere.glsl').read_text(encoding='utf-8-sig')
fog = ((root / 'shaders/lib/fog.glsl').read_text(encoding='utf-8-sig')
       .replace('#include "/lib/atmosphere.glsl"', atmosphere)
       .replace('#include "/lib/dimension_atmosphere.glsl"', dimension_atmosphere))


class Fixture(mod.NativeFixture):
    def program(self, tier, dimension):
        key = tier, dimension
        if key in self.programs:
            return self.programs[key]
        defines = f'#define ZEPH_EFFECTIVE_PROFILE_TIER {tier}\n#define ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY {int(tier > 0)}\n'
        defines += f'#define ZEPH_EFFECTIVE_FOG_QUALITY {int(tier > 0)}\n'
        if dimension == 'End':
            defines += '#define ZEPH_SKY_TEXTURED\n'
        if dimension != 'Overworld':
            defines += f'#define ZEPH_DIM_{dimension.upper()}\n'
        uniforms = '''uniform vec3 fixtureNormal; uniform vec3 fixtureView;
uniform vec3 sunPosition; uniform float rainStrength;
uniform vec3 fixtureColour; uniform vec3 skyColor; uniform float fixtureExposure;
#define fogStart fixtureNormal.y
#define fogEnd fixtureNormal.z
#define fogColor fixtureColour
#define nightVision fixtureView.y
#define isEyeInWater int(fixtureView.z)
'''
        source = '#version 330 compatibility\n' + defines + common + uniforms + self.water + '''
void main() {
    vec3 colour = zephFogColour(vec3(0.0, fixtureView.x, 1.0));
    float factor = zephFogFactor(fixtureNormal.x, fixtureView.x);
#ifdef ZEPH_DIM_END
    if (fixtureExposure == 2.0) {
        gl_FragData[0] = vec4(zephEndSkyColour(skyColor, fogColor, fixtureView.x, normalize(vec3(0.0, fixtureView.x, 1.0))), 0.75);
        return;
    }
#endif
    gl_FragData[0] = vec4(fixtureExposure == 1.0 ? colour : vec3(factor, colour.rg), 0.75);
}
'''
        stages = []
        for code, stage in ((source, 'fsh'), ('#version 330 compatibility\nvoid main(){gl_Position=gl_Vertex;}', 'vsh')):
            shader, ok, log = self.gl.compile(code.encode(), stage)
            self.shaders.append(shader)
            assert ok, log
            stages.append(shader)
        program = self.gl.create_program()
        self.programs[key] = program
        for shader in stages:
            self.gl.attach_shader(program, shader)
        self.gl.link_program(program)
        ok = C.c_int()
        self.gl.get_program_iv(program, 0x8B82, C.byref(ok))
        assert ok.value, self.gl.log(program, False)
        return program


def exercise(source, mutation=False):
    fixture = Fixture(common, source)
    count = errors = 0
    try:
        for tier in range(5):
            for dim in ('Overworld', 'Nether', 'End'):
                for medium in range(4):
                    for start, end in ((0., 10.), (1., 1.0001), (1., 1.), (2., 1.)):
                        for distance in (start - 0.25, start, end, end + 0.25):
                            for elevation, rain in ((-1., 0.), (0., 0.5), (1., 1.)):
                                case = dict(tier=tier, dimension=dim, normal=(distance, start, end),
                                            view=(elevation, 0., medium), sun=(0., 1., 0.),
                                            moon=(0., -1., 0.), rain=rain,
                                            colour=(0.25, 0.5, 0.75), exposure=0.)
                                factor, red, green = fixture.draw(case)
                                count += 1
                                assert all(math.isfinite(v) and 0. <= v <= 1. for v in (factor, red, green))
                                if end > start:
                                    expected = 0. if distance <= start else 1. if distance >= end else None
                                else:
                                    expected = float(distance >= start)
                                if expected is not None and abs(factor - expected) > 2e-5:
                                    errors += 1
                                if medium >= 2 or (medium == 1 and tier == 0):
                                    assert abs(red - 0.25) < 1e-6 and abs(green - 0.5) < 1e-6
        assert errors > 0 if mutation else errors == 0, f'endpoint failures: {errors}'
        dimension_draws = exercise_dimension_air(fixture) if not mutation else 0
        return count, errors, dimension_draws, fixture.driver
    finally:
        fixture.close()



def exercise_dimension_air(fixture):
    count = 0

    def draw(tier, dimension, *, distance=5., elevation=0., colour=(0.25, 0.5, 0.75), output=0., rain=0.):
        nonlocal count
        count += 1
        return fixture.draw(dict(tier=tier, dimension=dimension, normal=(distance, 0., 10.),
                                 view=(elevation, 0., 0.), sun=(0., 1., 0.),
                                 moon=(0., -1., 0.), colour=colour, exposure=output,
                                 sky=(0.12, 0.10, 0.12), rain=rain))

    for tier in range(5):
        for dim in ('Nether', 'End'):
            assert draw(tier, dim, colour=(0., 0., 0.), output=1.) == (0., 0., 0.)
            factors = [draw(tier, dim, distance=d)[0] for d in range(11)]
            assert factors == sorted(factors)
            assert factors[0] == 0. and factors[-1] == 1.
            assert draw(tier, dim, rain=1.) == draw(tier, dim, rain=0.)
            if tier == 0:
                assert factors[5] == 0.5
            elif dim == 'Nether':
                assert 0.5 < factors[5] < 0.7
            else:
                assert 0.35 < factors[5] < 0.5

        warped = draw(tier, 'Nether', elevation=-0.8, colour=(0.04, 0.28, 0.36), output=1.)
        crimson = draw(tier, 'Nether', elevation=-0.8, colour=(0.31, 0.08, 0.055), output=1.)
        assert warped[2] > warped[1] > warped[0]
        assert crimson[0] > crimson[1] > crimson[2]

        horizon = draw(tier, 'End', output=2.)
        upper = draw(tier, 'End', elevation=0.9, output=2.)
        lower = draw(tier, 'End', elevation=-0.9, output=2.)
        assert all(max(c) < 0.16 for c in (horizon, upper, lower))
        if tier < 2:
            assert horizon == upper == lower
        else:
            assert horizon != upper
            assert max(abs(a - b) for a, b in zip(horizon, draw(tier, 'End', elevation=0.0001, output=2.))) < 0.0001
        if tier == 4:
            assert sum(lower) < sum(upper)
    return count


draws, failures, dimension_draws, driver = exercise(fog)
marker = 'return zephSaturate((distance - fogStart) / range);'
assert fog.count(marker) == 1
control_draws, control_failures, _, _ = exercise(fog.replace(marker, marker.replace('return ', 'return 0.8 * ')), True)
print(json.dumps(dict(native_draws=draws, dimension_draws=dimension_draws, failures=failures, programs=15,
                      mutation_draws=control_draws, mutation_endpoint_failures=control_failures,
                      driver=driver, minecraft='NOT TESTED')))
