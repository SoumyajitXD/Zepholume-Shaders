"""Native Intel OpenGL and block-mapping contracts for vegetation wind."""
import ctypes as C
import importlib.util
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[2]


def _load_wgl():
    spec = importlib.util.spec_from_file_location('zeph_native_compile', Path(__file__).with_name('native-gl-compile.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.WGL()


def _eval_foliage(gl, common, vertex_src, *, tier=4, cam=(0.0, 0.0), time=0.0, ent_id=10101.0, uv_t=0.0, mid_t=0.5, pos=(0.0, 0.0, -4.0)):
    fn_start = vertex_src.index('vec4 zephMoveFoliage(vec4 p)')
    fn_end = vertex_src.index('#endif\n#ifdef ZEPH_WATER_PROGRAM', fn_start)
    move_fn = vertex_src[fn_start:fn_end]
    vert = f"""#version 330 compatibility
#define ZEPH_EFFECTIVE_PROFILE_TIER {tier}
#define ZEPH_WIND_STRENGTH 1
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;
uniform vec4 uEntity;
uniform vec2 uMidTex;
uniform vec2 uTexT;
uniform vec4 uPos;
{common}
#define mc_Entity uEntity
#define mc_midTexCoord uMidTex
#define gl_MultiTexCoord0 vec4(0.0, uTexT.x, 0.0, 1.0)
{move_fn}
varying vec3 vDelta;
void main() {{
    vec2 q = vec2((gl_VertexID & 1) * 2.0 - 1.0, (gl_VertexID >> 1) * 2.0 - 1.0);
    gl_Position = vec4(q, 0.0, 1.0);
    vDelta = zephMoveFoliage(uPos).xyz - uPos.xyz;
}}
"""
    frag = "#version 330 compatibility\nvarying vec3 vDelta;\nvoid main(){ gl_FragData[0] = vec4(vDelta, 1.0); }\n"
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
    ident = (f * 16)(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1)
    bind('glUniformMatrix4fv', None, i, i, C.c_ubyte, C.POINTER(f))(uloc(prog, b'gbufferModelViewInverse'), 1, 0, ident)
    bind('glUniformMatrix4fv', None, i, i, C.c_ubyte, C.POINTER(f))(uloc(prog, b'gbufferModelView'), 1, 0, ident)
    bind('glUniform3f', None, i, f, f, f)(uloc(prog, b'cameraPosition'), cam[0], 64.0, cam[1])
    bind('glUniform1f', None, i, f)(uloc(prog, b'frameTimeCounter'), time)
    bind('glUniform1f', None, i, f)(uloc(prog, b'rainStrength'), 0.0)
    bind('glUniform4f', None, i, f, f, f, f)(uloc(prog, b'uEntity'), ent_id, 0.0, 0.0, 0.0)
    bind('glUniform2f', None, i, f, f)(uloc(prog, b'uMidTex'), 0.5, mid_t)
    bind('glUniform2f', None, i, f, f)(uloc(prog, b'uTexT'), uv_t, 0.0)
    bind('glUniform4f', None, i, f, f, f, f)(uloc(prog, b'uPos'), pos[0], pos[1], pos[2], 1.0)
    bind('glDrawArrays', None, u, i, i)(5, 0, 4)
    buf = (f * 4)()
    bind('glReadPixels', None, i, i, i, i, u, u, p)(0, 0, 1, 1, 0x1908, 0x1406, buf)
    bind('glDeleteProgram', None, u)(prog)
    bind('glDeleteVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glDeleteFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glDeleteTextures', None, i, C.POINTER(u))(1, C.byref(tex))
    return tuple(buf[:3])


class FoliageTests(unittest.TestCase):
    def test_explicit_nonoverlapping_classification(self):
        entries = {}
        for line in (ROOT / 'shaders/block.properties').read_text().splitlines():
            if line.startswith('block.'):
                key, values = line.split('=', 1)
                for value in values.split():
                    self.assertNotIn(value, entries)
                    entries[value] = key
        self.assertEqual(entries['minecraft:water'], 'block.10001')
        self.assertEqual(entries['minecraft:glass'], 'block.10002')
        self.assertEqual(entries['minecraft:ice'], 'block.10003')
        self.assertEqual(entries['minecraft:tall_grass:half=lower'], 'block.10101')
        self.assertEqual(entries['minecraft:tall_grass:half=upper'], 'block.10102')
        self.assertEqual(entries['minecraft:oak_leaves'], 'block.10103')
        self.assertEqual(entries['minecraft:stone'], 'block.10106')
        for name, key in entries.items():
            if key in ('block.10100', 'block.10101', 'block.10102', 'block.10103'):
                self.assertNotIn('stone', name)

    def test_native_motion_continuity_and_negative_controls(self):
        common = (ROOT / 'shaders/lib/common.glsl').read_text(encoding='utf-8')
        vsrc = (ROOT / 'shaders/lib/vertex.glsl').read_text(encoding='utf-8')
        gl = _load_wgl()
        try:
            for tier in (1, 2, 3, 4):
                base = _eval_foliage(gl, common, vsrc, tier=tier, uv_t=0.8, mid_t=0.5)
                self.assertEqual(base, (0.0, 0.0, 0.0))
                a = _eval_foliage(gl, common, vsrc, tier=tier, cam=(12.3, -45.6), time=42.0)
                self.assertGreater(max(abs(x) for x in a), 1e-4)
                for b in (
                    _eval_foliage(gl, common, vsrc, tier=tier, cam=(12.3 + 240.0, -45.6), time=42.0),
                    _eval_foliage(gl, common, vsrc, tier=tier, cam=(12.3 + 30000.0, -45.6), time=42.0),
                    _eval_foliage(gl, common, vsrc, tier=tier, cam=(12.3, -45.6), time=42.0 + 3600.0),
                ):
                    for x, y in zip(a, b):
                        self.assertAlmostEqual(x, y, delta=2e-4)
            far = _eval_foliage(gl, common, vsrc, tier=4, pos=(0.0, 0.0, -100.0))
            self.assertEqual(far, (0.0, 0.0, 0.0))
            mut = vsrc.replace('6.28318530718 / 240.0', '6.28318530718 / 256.0').replace('mod(cameraPosition.xz, 240.0)', 'cameraPosition.xz')
            ma = _eval_foliage(gl, common, mut, tier=3, cam=(12.3, -45.6), time=42.0)
            mb = _eval_foliage(gl, common, mut, tier=3, cam=(12.3 + 30000.0, -45.6), time=42.0)
            self.assertGreater(max(abs(x - y) for x, y in zip(ma, mb)), 1e-3)
        finally:
            gl.close()

    def test_compile_time_and_program_isolation(self):
        source = (ROOT / 'shaders/lib/vertex.glsl').read_text()
        self.assertIn('defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_PROFILE_TIER > 0', source)
        self.assertIn('mc_midTexCoord', source)
        self.assertIn('viewPosition = zephMoveFoliage(viewPosition);', source)
        self.assertIn('(gbufferModelViewInverse * p).xz', source)
        self.assertIn('gbufferModelView[0].xyz * movement.x + gbufferModelView[2].xyz * movement.y', source)
        for f in (ROOT / 'shaders').rglob('gbuffers_terrain.vsh'):
            self.assertIn('#define ZEPH_TERRAIN_PROGRAM', f.read_text())
            self.assertIn('#define ZEPH_TERRAIN_PROGRAM', f.with_suffix('.fsh').read_text())
        self.assertNotIn('ZEPH_TERRAIN_PROGRAM', (ROOT / 'shaders/gbuffers_water.vsh').read_text())


if __name__ == '__main__':
    unittest.main()
