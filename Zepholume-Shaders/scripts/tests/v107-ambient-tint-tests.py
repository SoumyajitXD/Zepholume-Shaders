"""Native Intel OpenGL contracts for scene ambient tint, dark neutrality, and storm gating."""
import ctypes as C
import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LIB = ROOT / 'shaders' / 'lib'


def _load_wgl():
    spec = importlib.util.spec_from_file_location('zeph_native_compile', Path(__file__).with_name('native-gl-compile.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.WGL()


def _eval_lighting(gl, common, materials, lighting, *, tier=2, colour=(0.5, 0.5, 0.5), normal=(1.0, 0.0, 0.0),
                   sky=1.0, sun=(1.0, 0.0, 0.0), rain=0.0):
    vert = "#version 330 compatibility\nvoid main(){ gl_Position = vec4((gl_VertexID&1)*2-1, (gl_VertexID>>1)*2-1, 0, 1); }\n"
    frag = f"""#version 330 compatibility
#define ZEPH_TERRAIN_PROGRAM
#define ZEPH_EFFECTIVE_PROFILE_TIER {tier}
#define ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY {min(tier, 3)}
#define ZEPH_EFFECTIVE_MATERIAL_QUALITY {1 if tier >= 2 else 0}
#define ZEPH_BLOCK_LIGHT_WARMTH 1
#define ZEPH_NIGHT_BRIGHTNESS 1
{common}
{materials}
{lighting}
uniform vec3 uColour;
uniform vec3 uNormal;
uniform vec2 uLight;
uniform float uRain;
void main() {{
    vec3 a = zephApplySceneLighting(uColour, normalize(uNormal), uLight, uRain);
#ifdef ZEPH_TERRAIN_SOLAR_LIGHTING
    vec3 b = zephTerrainSolarLighting(uColour, normalize(uNormal), uLight, uRain, 0.0, vec3(0.0, 0.0, -1.0));
#else
    vec3 b = a;
#endif
    gl_FragData[0] = vec4(a, b.r);
}}
"""
    u, i, f, p = C.c_uint, C.c_int, C.c_float, C.c_void_p
    def bind(name, res, *args):
        if hasattr(gl.gl, name):
            fn = getattr(gl.gl, name); fn.restype = res; fn.argtypes = args; return fn
        return gl.bind(name, res, *args)
    vsh, ok_v, lv = gl.compile(vert.encode('utf-8'), 'vsh'); assert ok_v, lv
    fsh, ok_f, lf = gl.compile(frag.encode('utf-8'), 'fsh'); assert ok_f, lf
    prog = gl.create_program()
    gl.attach_shader(prog, vsh); gl.attach_shader(prog, fsh); gl.link_program(prog)
    st = i(); gl.get_program_iv(prog, 0x8B82, C.byref(st)); assert st.value, gl.log(prog, False)
    gl.delete_shader(vsh); gl.delete_shader(fsh)

    tex = u(); fb = u(); vao = u()
    bind('glGenTextures', None, i, C.POINTER(u))(1, C.byref(tex))
    bind('glBindTexture', None, u, u)(0x0DE1, tex)
    bind('glTexImage2D', None, u, i, i, i, i, i, u, u, p)(0x0DE1, 0, 0x8814, 1, 1, 0, 0x1908, 0x1406, None)
    bind('glGenFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glBindFramebuffer', None, u, u)(0x8D40, fb)
    bind('glFramebufferTexture2D', None, u, u, u, u, i)(0x8D40, 0x8CE0, 0x0DE1, tex, 0)
    bind('glGenVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glBindVertexArray', None, u)(vao)
    bind('glViewport', None, i, i, i, i)(0, 0, 1, 1)
    bind('glUseProgram', None, u)(prog)
    uloc = bind('glGetUniformLocation', i, u, C.c_char_p)
    u3f = bind('glUniform3f', None, i, f, f, f)
    u2f = bind('glUniform2f', None, i, f, f)
    u1f = bind('glUniform1f', None, i, f)
    u3f(uloc(prog, b'sunPosition'), *sun)
    u3f(uloc(prog, b'moonPosition'), -sun[0], -sun[1], -sun[2])
    u3f(uloc(prog, b'uColour'), *colour)
    u3f(uloc(prog, b'uNormal'), *normal)
    u2f(uloc(prog, b'uLight'), 0.0, sky)
    u1f(uloc(prog, b'uRain'), rain)
    bind('glDrawArrays', None, u, i, i)(5, 0, 4)
    buf = (f * 4)()
    bind('glReadPixels', None, i, i, i, i, u, u, p)(0, 0, 1, 1, 0x1908, 0x1406, buf)
    bind('glDeleteProgram', None, u)(prog)
    bind('glDeleteVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glDeleteFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glDeleteTextures', None, i, C.POINTER(u))(1, C.byref(tex))
    return tuple(buf[:3]), buf[3]


def main():
    common = (LIB / 'common.glsl').read_text(encoding='utf-8')
    materials = (LIB / 'materials.glsl').read_text(encoding='utf-8')
    lighting = (LIB / 'lighting.glsl').read_text(encoding='utf-8')
    gl = _load_wgl()
    try:
        for tier in (0, 1, 2, 3):
            a, b = _eval_lighting(gl, common, materials, lighting, tier=tier, colour=(0.0, 0.0, 0.0), sky=1.0)
            assert a == (0.0, 0.0, 0.0) and b == 0.0, (tier, a, b)
        for sun in ((1.0, 0.0, 0.0), (-1.0, 0.0, 0.0), (0.0, 1.0, 0.0)):
            a, b = _eval_lighting(gl, common, materials, lighting, tier=3, colour=(0.5, 0.5, 0.5), sky=0.04, sun=sun)
            assert max(abs(x - 0.5) for x in a) < 1e-6 and abs(b - 0.5) < 1e-6, (sun, a, b)
        # Clear twilight has strong sunward vs anti-solar hue difference; full storm removes twilight tint chroma
        c1, _ = _eval_lighting(gl, common, materials, lighting, tier=2, sky=1.0, sun=(1.0, 0.02, 0.0), normal=(1.0, 0.0, 0.0), rain=0.0)
        c2, _ = _eval_lighting(gl, common, materials, lighting, tier=2, sky=1.0, sun=(1.0, 0.02, 0.0), normal=(-1.0, 0.0, 0.0), rain=0.0)
        assert abs((c1[2] / c1[0]) - (c2[2] / c2[0])) > 0.1
        s1, _ = _eval_lighting(gl, common, materials, lighting, tier=2, sky=1.0, sun=(1.0, 0.02, 0.0), normal=(1.0, 0.0, 0.0), rain=1.0)
        s2, _ = _eval_lighting(gl, common, materials, lighting, tier=2, sky=1.0, sun=(1.0, 0.02, 0.0), normal=(-1.0, 0.0, 0.0), rain=1.0)
        assert abs((s1[2] / s1[0]) - (s2[2] / s2[0])) < 1e-5, (s1, s2)

        mut = lighting.replace('float skyWeight = zephSceneSkyWeightFromLevels(levels);', 'float skyWeight = 1.0;')
        assert mut != lighting
        _, mb = _eval_lighting(gl, common, materials, mut, tier=3, colour=(0.5, 0.5, 0.5), sky=0.04, sun=(0.0, 1.0, 0.0))
        assert abs(mb - 0.5) > 0.01
    finally:
        gl.close()
    print('PASS: native GLSL ambient tint, dark neutrality, storm gating, and negative control')


if __name__ == '__main__':
    main()
