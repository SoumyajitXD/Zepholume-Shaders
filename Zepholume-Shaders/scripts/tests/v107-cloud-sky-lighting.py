"""Native Intel OpenGL contracts for cloud facet lighting and weather suppression."""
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


def _eval_cloud_lighting(gl, common, cloud_frag, *, tier=4, sun=(0.0, 1.0, 0.0), rain=0.0, sun_facing=1.0, dim='Overworld'):
    dim_def = {'Overworld': '', 'Nether': '#define ZEPH_DIM_NETHER\n', 'End': '#define ZEPH_DIM_END\n'}[dim]
    body = cloud_frag.replace('#include "/lib/profile.glsl"', '').replace('#include "/lib/common.glsl"', common)
    body = body.replace('#include "/lib/fog.glsl"', 'vec3 zephFogColour(vec3 v) { return vec3(0.2, 0.3, 0.4); }\nfloat zephFogProgress(float d) { return 0.0; }\nfloat zephAirExtinction(float p, float e, float r) { return p; }\nvec3 zephOpenAirHaze(vec3 b, float d, float s, float t, float e, float sd) { return b; }')
    header = f"""#version 330 compatibility
#define ZEPH_EFFECTIVE_PROFILE_TIER {tier}
#define ZEPH_EFFECTIVE_CLOUD_TIER {tier}
#define ZEPH_EFFECTIVE_CLOUD_QUALITY {1 if tier > 0 else 0}
#define ZEPH_EFFECTIVE_FOG_QUALITY 1
#define ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY 1
#define ZEPH_CLOUD_COVERAGE 1
{dim_def}
"""
    full_frag = header + body.replace('#version 330 compatibility', '')
    full_vert = f"""#version 330 compatibility
#define ZEPH_EFFECTIVE_PROFILE_TIER {tier}
#define ZEPH_EFFECTIVE_CLOUD_TIER {tier}
#define ZEPH_EFFECTIVE_CLOUD_QUALITY {1 if tier > 0 else 0}
{dim_def}
uniform vec3 uSunDir;
uniform float uSunFacing;
varying vec2 zephCloudTexCoord;
varying vec4 zephCloudVertexColour;
varying vec3 zephCloudViewPosition;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
varying float zephCloudNormalUp;
flat varying vec4 zephCloudSun;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
varying float zephCloudSunFacing;
flat varying vec2 zephCloudPlanarSun;
#endif
#endif
void main() {{
    vec2 p = vec2((gl_VertexID & 1) * 2.0 - 1.0, (gl_VertexID >> 1) * 2.0 - 1.0);
    gl_Position = vec4(p, 0.0, 1.0);
    zephCloudTexCoord = vec2(0.15, 0.15);
    zephCloudVertexColour = vec4(1.0);
    zephCloudViewPosition = vec3(0.0, 20.0, -40.0);
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
    zephCloudNormalUp = 0.75;
    vec3 s = normalize(uSunDir);
    zephCloudSun = vec4(s, s.y);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    zephCloudSunFacing = uSunFacing;
    zephCloudPlanarSun = vec2(s.x, s.z);
#endif
#endif
}}
"""
    u, i, f, p = C.c_uint, C.c_int, C.c_float, C.c_void_p
    def bind(name, res, *args):
        if hasattr(gl.gl, name):
            fn = getattr(gl.gl, name); fn.restype = res; fn.argtypes = args; return fn
        return gl.bind(name, res, *args)
    vsh, ok_v, lv = gl.compile(full_vert.encode('utf-8'), 'vsh'); assert ok_v, lv
    fsh, ok_f, lf = gl.compile(full_frag.encode('utf-8'), 'fsh'); assert ok_f, lf
    prog = gl.create_program()
    gl.attach_shader(prog, vsh); gl.attach_shader(prog, fsh); gl.link_program(prog)
    st = i(); gl.get_program_iv(prog, 0x8B82, C.byref(st)); assert st.value, gl.log(prog, False)
    gl.delete_shader(vsh); gl.delete_shader(fsh)

    tex = (u * 2)(); fb = u(); vao = u()
    bind('glGenTextures', None, i, C.POINTER(u))(2, tex)
    for tid, fmt, data in [(tex[0], 0x8814, None), (tex[1], 0x8058, (C.c_ubyte * 4)(200, 200, 200, 255))]:
        bind('glBindTexture', None, u, u)(0x0DE1, tid)
        bind('glTexParameteri', None, u, u, i)(0x0DE1, 0x2801, 0x2600)
        bind('glTexParameteri', None, u, u, i)(0x0DE1, 0x2800, 0x2600)
        bind('glTexImage2D', None, u, i, i, i, i, i, u, u, p)(0x0DE1, 0, fmt, 1, 1, 0, 0x1908, 0x1406 if tid == tex[0] else 0x1401, data)
    bind('glGenFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glBindFramebuffer', None, u, u)(0x8D40, fb)
    bind('glFramebufferTexture2D', None, u, u, u, u, i)(0x8D40, 0x8CE0, 0x0DE1, tex[0], 0)
    bind('glGenVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glBindVertexArray', None, u)(vao)
    bind('glViewport', None, i, i, i, i)(0, 0, 1, 1)
    bind('glUseProgram', None, u)(prog)
    uloc = bind('glGetUniformLocation', i, u, C.c_char_p)
    u1i = bind('glUniform1i', None, i, i); u1f = bind('glUniform1f', None, i, f); u3f = bind('glUniform3f', None, i, f, f, f)
    bind('glBindTexture', None, u, u)(0x0DE1, tex[1])
    u1i(uloc(prog, b'texture'), 0)
    u3f(uloc(prog, b'uSunDir'), *sun)
    u1f(uloc(prog, b'uSunFacing'), sun_facing)
    u1f(uloc(prog, b'rainStrength'), rain)
    u1i(uloc(prog, b'isEyeInWater'), 0)
    u3f(uloc(prog, b'sunPosition'), *sun)
    u3f(uloc(prog, b'moonPosition'), -sun[0], -sun[1], -sun[2])
    u3f(uloc(prog, b'fogColor'), 0.2, 0.3, 0.4)
    u1f(uloc(prog, b'fogStart'), 100.0); u1f(uloc(prog, b'fogEnd'), 200.0)
    bind('glDrawArrays', None, u, i, i)(5, 0, 4)
    buf = (f * 4)()
    bind('glReadPixels', None, i, i, i, i, u, u, p)(0, 0, 1, 1, 0x1908, 0x1406, buf)
    bind('glDeleteProgram', None, u)(prog)
    bind('glDeleteVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glDeleteFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glDeleteTextures', None, i, C.POINTER(u))(2, tex)
    return tuple(buf)


def main():
    common = (LIB / 'common.glsl').read_text(encoding='utf-8')
    cloud_frag = (LIB / 'cloud_fragment.glsl').read_text(encoding='utf-8')
    gl = _load_wgl()
    try:
        for tier in (0, 1, 2, 3, 4):
            for sun in ((0.0, 1.0, 0.0), (0.98, 0.05, 0.0), (0.0, -1.0, 0.0)):
                for rain in (0.0, 1.0):
                    px = _eval_cloud_lighting(gl, common, cloud_frag, tier=tier, sun=sun, rain=rain)
                    assert all(0.0 <= c <= 1.0 for c in px), (tier, sun, rain, px)
        sunward = _eval_cloud_lighting(gl, common, cloud_frag, tier=3, sun=(0.0, 1.0, 0.0), rain=0.0, sun_facing=1.0)
        anti = _eval_cloud_lighting(gl, common, cloud_frag, tier=3, sun=(0.0, 1.0, 0.0), rain=0.0, sun_facing=0.0)
        assert sum(sunward[:3]) > sum(anti[:3]), (sunward, anti)
        s1 = _eval_cloud_lighting(gl, common, cloud_frag, tier=3, sun=(0.0, 1.0, 0.0), rain=1.0, sun_facing=1.0)
        s0 = _eval_cloud_lighting(gl, common, cloud_frag, tier=3, sun=(0.0, 1.0, 0.0), rain=1.0, sun_facing=0.0)
        assert max(abs(a - b) for a, b in zip(s1[:3], s0[:3])) < 1e-5, (s1, s0)
        base = (200.0 / 255.0,) * 3
        for dim in ('Nether', 'End'):
            px = _eval_cloud_lighting(gl, common, cloud_frag, tier=4, dim=dim)
            assert max(abs(a - b) for a, b in zip(px[:3], base)) < 1e-5, dim
        mut = cloud_frag.replace('float clear = 1.0 - weather;', 'float clear = 1.0;')
        assert mut != cloud_frag
        ms1 = _eval_cloud_lighting(gl, common, mut, tier=3, sun=(0.0, 1.0, 0.0), rain=1.0, sun_facing=1.0)
        ms0 = _eval_cloud_lighting(gl, common, mut, tier=3, sun=(0.0, 1.0, 0.0), rain=1.0, sun_facing=0.0)
        assert max(abs(a - b) for a, b in zip(ms1[:3], ms0[:3])) > 1e-3
    finally:
        gl.close()
    print('PASS: native GLSL cloud sky lighting, storm suppression, dimension pass-through, negative control')


if __name__ == '__main__':
    main()
