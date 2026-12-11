"""Native Intel OpenGL contracts for translucent materials and Low water tier-1 gating."""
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


def _eval_translucent(gl, common, mat_src, *, colour, normal, view, material):
    vert = "#version 330 compatibility\nvoid main(){ gl_Position = vec4((gl_VertexID&1)*2-1, (gl_VertexID>>1)*2-1, 0, 1); }\n"
    frag = f"""#version 330 compatibility
#define ZEPH_EFFECTIVE_PROFILE_TIER 2
#define ZEPH_EFFECTIVE_MATERIAL_QUALITY 1
{common}
{mat_src}
uniform vec3 uColour;
uniform vec3 uNormal;
uniform vec3 uView;
uniform float uMat;
void main() {{
    gl_FragData[0] = vec4(zephTranslucentResponse(uColour, uNormal, uView, uMat), 1.0);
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
    u3f(uloc(prog, b'uColour'), *colour)
    u3f(uloc(prog, b'uNormal'), *normal)
    u3f(uloc(prog, b'uView'), *view)
    bind('glUniform1f', None, i, f)(uloc(prog, b'uMat'), material)
    bind('glDrawArrays', None, u, i, i)(5, 0, 4)
    buf = (f * 4)()
    bind('glReadPixels', None, i, i, i, i, u, u, p)(0, 0, 1, 1, 0x1908, 0x1406, buf)
    bind('glDeleteProgram', None, u)(prog)
    bind('glDeleteVertexArrays', None, i, C.POINTER(u))(1, C.byref(vao))
    bind('glDeleteFramebuffers', None, i, C.POINTER(u))(1, C.byref(fb))
    bind('glDeleteTextures', None, i, C.POINTER(u))(1, C.byref(tex))
    return tuple(buf[:3])


def main():
    common = (LIB / 'common.glsl').read_text(encoding='utf-8')
    mat = (LIB / 'translucent_material.glsl').read_text(encoding='utf-8')
    water = (LIB / 'water.glsl').read_text(encoding='utf-8')
    assert '#if ZEPH_EFFECTIVE_WATER_TIER == 1' in water
    low = water.split('#if ZEPH_EFFECTIVE_WATER_TIER == 1', 1)[1].split('#else', 1)[0]
    assert 'moonPosition' not in low and 'sunHalf' not in low and 'moonHalf' not in low

    gl = _load_wgl()
    try:
        for m in (0.0, 1.0, 2.0):
            out = _eval_translucent(gl, common, mat, colour=(0.0, 0.0, 0.0), normal=(0.0, 1.0, 0.0), view=(0.0, 0.1, 1.0), material=m)
            assert out == (0.0, 0.0, 0.0), (m, out)
        ident = _eval_translucent(gl, common, mat, colour=(0.4, 0.5, 0.6), normal=(0.0, 1.0, 0.0), view=(0.0, 0.1, 1.0), material=0.0)
        assert max(abs(a - b) for a, b in zip(ident, (0.4, 0.5, 0.6))) < 1e-6
        for m in (1.0, 2.0):
            face = _eval_translucent(gl, common, mat, colour=(0.4, 0.5, 0.6), normal=(0.0, 1.0, 0.0), view=(0.0, 1.0, 0.0), material=m)
            graz = _eval_translucent(gl, common, mat, colour=(0.4, 0.5, 0.6), normal=(0.0, 1.0, 0.0), view=(0.0, 0.1, 1.0), material=m)
            assert sum(graz) > sum(face), (m, face, graz)

        mut = mat.replace('if (material < 0.5) return colour;', '')
        assert mut != mat
        mut_ident = _eval_translucent(gl, common, mut, colour=(0.4, 0.5, 0.6), normal=(0.0, 1.0, 0.0), view=(0.0, 0.1, 1.0), material=0.0)
        assert max(abs(a - b) for a, b in zip(mut_ident, (0.4, 0.5, 0.6))) > 1e-3
    finally:
        gl.close()

    spec = importlib.util.spec_from_file_location('water_fixture', Path(__file__).with_name('v107-water-specular.py'))
    wf = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(wf)
    fix = wf.NativeFixture(common, water)
    try:
        night_moon = fix.draw(dict(tier=1, dimension='Overworld', normal=(0.0, 1.0, 0.0),
                                   view=(0.0, 1.0, 0.0), sun=(0.0, -1.0, 0.0), moon=(0.0, 1.0, 0.0),
                                   rain=0.0, colour=(0.0, 0.0, 0.0), sky=(0.0, 0.0, 0.0), exposure=1.0))
        assert max(night_moon) < 1e-6, night_moon
    finally:
        fix.close()
    print('PASS: native GLSL translucent material, zero-preservation, and Low water tier-1 moon gating')


if __name__ == '__main__':
    main()
