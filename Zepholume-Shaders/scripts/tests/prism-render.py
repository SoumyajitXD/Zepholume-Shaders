"""Render source-checked standalone Zepholume variants on the active WGL GPU.

Fixtures are synthetic loader inputs, not Minecraft or Iris/Oculus output.
"""

import argparse
import ctypes as C
import importlib.util
from itertools import permutations
import json
import math
import struct
import sys
import statistics
import zlib
import time
from pathlib import Path


def png(path, width, height, rgba):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    scan = b"".join(b"\0" + rgba[y * width * 4:(y + 1) * width * 4] for y in range(height - 1, -1, -1))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">2I5B", width, height, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(scan)) + chunk(b"IEND", b""))


class RenderSession:
    def __init__(self, request_33):
        self.native = load_native_module()
        self.gl = self.native.WGL((3, 3) if request_33 else None)
        self.variants = {}
        self.programs = {}

    def close(self):
        for program in self.programs.values():
            self.gl.delete_program(program)
        self.gl.close()


def load_native_module():
    module_path = Path(__file__).resolve().parent / "native-gl-compile.py"
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location("zeph_native_compile", module_path)
    native = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(native)
    return native


def main(arguments=None, session=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--variant-root", type=Path, required=True)
    parser.add_argument("--source-root", type=Path, required=True)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--profile", default="Balanced")
    parser.add_argument("--dimension", default="Overworld")
    parser.add_argument("--program", default="gbuffers_terrain")
    parser.add_argument("--albedo", type=float, default=0.65)
    parser.add_argument("--light", type=float, default=1.0)
    parser.add_argument("--light-high", type=float, help="Upper block-light cell of a two-cell lightmap fixture")
    parser.add_argument("--alpha", type=float, default=0.75)
    parser.add_argument("--entity-color", type=float, nargs=4, metavar=("R", "G", "B", "WEIGHT"),
                        help="Synthetic loader entityColor overlay")
    parser.add_argument("--fog-start", type=float, default=100.0)
    parser.add_argument("--fog-end", type=float, default=200.0)
    parser.add_argument("--fog-color", type=float, nargs=3, default=(0.2, 0.3, 0.4))
    parser.add_argument("--underwater", action="store_true")
    parser.add_argument("--eye-medium", type=int, choices=(0, 1, 2, 3), help="Synthetic isEyeInWater value")
    parser.add_argument("--rain", type=float, default=0.0)
    parser.add_argument("--night-vision", type=float, default=0.0)
    parser.add_argument("--water", action="store_true")
    parser.add_argument("--material-id", type=float, help="Synthetic mc_Entity ID (overrides --water)")
    parser.add_argument("--block-coord", type=float, default=0.5, help="Synthetic transformed block lightmap coordinate")
    parser.add_argument("--sky-coord", type=float, default=0.5, help="Synthetic transformed sky lightmap coordinate")
    parser.add_argument("--light-gradient", action="store_true", help="Vary block and sky coordinates over the quad")
    parser.add_argument("--sun-y", type=float, default=1.0)
    parser.add_argument("--sun-x", type=float, default=0.0, help="Horizontal sun component for twilight fixtures")
    parser.add_argument("--sun-z", type=float, default=0.0, help="View-space depth component for synthetic highlight alignment")
    parser.add_argument("--camera-pitch", type=float, default=0.0, help="Synthetic camera basis rotation, degrees")
    parser.add_argument("--camera-yaw", type=float, default=0.0, help="Synthetic camera basis rotation, degrees")
    parser.add_argument("--quad-extent", type=float, default=1.0, help="View-space X/Y half-extent")
    parser.add_argument("--quad-offset-x", type=float, default=0.0, help="View-space fixture center X")
    parser.add_argument("--quad-offset-y", type=float, default=0.0, help="View-space fixture center Y")
    parser.add_argument("--triangulation", choices=("quads", "forward", "reverse"), default="quads")
    parser.add_argument("--perspective", action="store_true", help="Perspective projection at fixture depth")
    parser.add_argument("--depth", type=float, default=0.5, help="Positive view-space depth")
    parser.add_argument("--skip-draw", action="store_true", help="Negative self-test: require clear-color detection")
    parser.add_argument("--expect-discard", action="store_true", help="Require fragment discard (clear color unchanged)")
    parser.add_argument("--blend", action="store_true", help="Enable standard SRC_ALPHA/ONE_MINUS_SRC_ALPHA blending")
    parser.add_argument("--alpha-pattern", choices=("solid", "sparse"), default="solid",
                        help="Texture alpha distribution (solid 1x1 or sparse 64x64 25%% coverage)")
    parser.add_argument("--skip-png", action="store_true", help="Keep float pixels and JSON without a normalized preview")
    parser.add_argument("--height", type=int, help="Fixture height (32–1080); defaults to the width")
    parser.add_argument("--size", type=int, default=32, help="Square fixture size, 32ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“1024 pixels")
    parser.add_argument("--timing-draws", type=int, default=0, help="GPU timer-query workload per repetition")
    parser.add_argument("--format", choices=("float", "unorm8"), default="float")
    parser.add_argument("--pattern", choices=("flat", "fine", "broad"), default="flat")
    parser.add_argument("--no-pack-dither", action="store_true")
    parser.add_argument("--stage", type=int, default=0)
    parser.add_argument("--vertex-rgb", type=float, default=1.0)
    parser.add_argument("--normal", type=float, nargs=3, default=(0,0,1))
    parser.add_argument("--benchmark", type=Path)
    parser.add_argument("--benchmark-version", action="append", help="Override historical benchmark reference versions; repeat for multiple references")
    parser.add_argument("--benchmark-warmup-rounds", type=int, default=1, help="Repeat the balanced warmup sequence before timer queries")
    parser.add_argument("--prism-matrix", action="store_true")
    parser.add_argument("--all-orders", action="store_true", help="Measure all version permutations")
    parser.add_argument("--light-rgb", type=float, nargs=3)
    parser.add_argument("--request-33", action="store_true")
    parser.add_argument("--weather-depth", action="store_true")
    parser.add_argument("--scene", action="store_true", help="Add depth-tested foreground stand-ins over the End sky")
    parser.add_argument("--end-flash", type=float, metavar="INTENSITY",
                        help="Native End flash geometry, vertex modulation and additive RGB blend")
    parser.add_argument("--flash-client-jar", type=Path, help="Read the original flash sprite from this client JAR")
    parser.add_argument("--flash-linear", action="store_true", help="Test linear filtering of flash texture edges")
    parser.add_argument("--eclipse-matrix", action="store_true", help="Compare 1.1.0, Dev.2 and Dev.3 archives")
    args = parser.parse_args(arguments)
    if args.benchmark_warmup_rounds < 1:
        parser.error("benchmark warmup rounds must be positive")
    flash = args.end_flash is not None
    if flash and not (0 <= args.end_flash <= 1 and args.dimension == "End"
                      and args.program == "gbuffers_skytextured" and not args.scene and not args.blend):
        parser.error("end-flash requires a 0-1 intensity and a standalone End textured sky draw")
    if args.scene and (args.dimension != "End" or args.program != "gbuffers_skytextured"
                       or args.benchmark or args.format != "float" or args.blend):
        parser.error("scene requires an End textured sky RGBA32F draw")
    if not all(math.isfinite(v) for v in (args.camera_pitch, args.camera_yaw, args.quad_offset_x, args.quad_offset_y)):
        parser.error("camera rotations and quad offsets must be finite")
    if args.entity_color is not None and not all(0 <= v <= 1 for v in args.entity_color):
        parser.error("entity colour and weight must be within [0, 1]")
    pitch, yaw = map(math.radians, (args.camera_pitch, args.camera_yaw))
    cp, sp, cy, sy = math.cos(pitch), math.sin(pitch), math.cos(yaw), math.sin(yaw)
    rotation = ((cy, 0.0, sy), (sp * sy, cp, -sp * cy), (-cp * sy, sp, cp * cy))
    def rotate(vector):
        return tuple(sum(row[j] * vector[j] for j in range(3)) for row in rotation)
    camera_matrix = [rotation[row][col] if row < 3 and col < 3 else float(row == col)
                     for col in range(4) for row in range(4)]
    inverse_matrix = [rotation[col][row] if row < 3 and col < 3 else float(row == col)
                      for col in range(4) for row in range(4)]
    if args.water and args.material_id is None:
        args.material_id = 10001
    if not all(0 <= v <= 1 for v in (args.albedo, args.light, args.alpha)):
        parser.error("albedo, light, and alpha must be within [0, 1]")
    if args.light_high is not None and not 0 <= args.light_high <= 1:
        parser.error("light-high must be within [0, 1]")
    if not (0 < args.quad_extent <= 1 and 0 < args.depth <= 1):
        parser.error("quad-extent and depth must be within (0, 1]")
    if not all(math.isfinite(v) for v in (args.fog_start, args.fog_end, *args.fog_color)):
        parser.error("fog inputs must be finite")
    run = session or RenderSession(args.request_33)
    native, gl = run.native, run.gl
    source_key = args.variant_root.resolve(), args.source_root.resolve()
    if source_key not in run.variants:
        run.variants[source_key] = native.load_variants(*source_key)
    index, files = run.variants[source_key]
    selected = {}
    for row in index:
        if (row["Profile"], row["Dimension"], row["Program"], row["LoaderModel"], row["GpuIdentity"]) == (args.profile, args.dimension, args.program, "Iris render-stage model", "Intel"):
            selected[row["Stage"]] = row
    if set(selected) != {"vsh", "fsh"}:
        raise RuntimeError("No complete selected source-derived variant pair")
    args.output_dir.mkdir(parents=True, exist_ok=True)
    resources = []
    try:
        driver = gl.strings()
        if "Intel" not in driver["vendor"] or not driver["profile_mask"] & 2:
            raise RuntimeError(f"Intel compatibility context required: {driver}")
        u, i, f, p = C.c_uint, C.c_int, C.c_float, C.c_void_p
        bind = gl.bind
        gen_framebuffers = bind("glGenFramebuffers", None, i, C.POINTER(u))
        bind_framebuffer = bind("glBindFramebuffer", None, u, u)
        framebuffer_texture = bind("glFramebufferTexture2D", None, u, u, u, u, i)
        check_framebuffer = bind("glCheckFramebufferStatus", u, u)
        delete_framebuffers = bind("glDeleteFramebuffers", None, i, C.POINTER(u))
        active_texture = bind("glActiveTexture", None, u)
        use_program = bind("glUseProgram", None, u)
        uniform_location = bind("glGetUniformLocation", i, u, C.c_char_p)
        uniform_1i = bind("glUniform1i", None, i, i)
        uniform_1f = bind("glUniform1f", None, i, f)
        uniform_3f = bind("glUniform3f", None, i, f, f, f)
        uniform_4f = bind("glUniform4f", None, i, f, f, f, f)
        uniform_matrix_4fv = bind("glUniformMatrix4fv", None, i, i, C.c_ubyte, C.POINTER(f))
        attrib_location = bind("glGetAttribLocation", i, u, C.c_char_p)
        vertex_attrib_1f = bind("glVertexAttrib1f", None, u, f)
        get_error = gl.gl.glGetError
        get_error.restype = u
        def legacy(name, restype, *types):
            fn = getattr(gl.gl, name)
            fn.restype, fn.argtypes = restype, types
            return fn
        gen_textures = legacy("glGenTextures", None, i, C.POINTER(u))
        bind_texture = legacy("glBindTexture", None, u, u)
        tex_image = legacy("glTexImage2D", None, u, i, i, i, i, i, u, u, p)
        tex_parameter = legacy("glTexParameteri", None, u, u, i)
        delete_textures = legacy("glDeleteTextures", None, i, C.POINTER(u))
        viewport = legacy("glViewport", None, i, i, i, i)
        enable = legacy("glEnable", None, u)
        disable = legacy("glDisable", None, u)
        blend_func = legacy("glBlendFunc", None, u, u)
        blend_separate = bind("glBlendFuncSeparate", None, u, u, u, u)
        clear_color = legacy("glClearColor", None, f, f, f, f)
        clear = legacy("glClear", None, u)
        read_pixels = legacy("glReadPixels", None, i, i, i, i, u, u, p)
        clear_buffer = bind("glClearBufferfv", None, u, i, C.POINTER(f))
        matrix_mode = legacy("glMatrixMode", None, u)
        load_identity = legacy("glLoadIdentity", None)
        mult_matrix = legacy("glMultMatrixf", None, C.POINTER(f))
        scale = legacy("glScalef", None, f, f, f)
        translate = legacy("glTranslatef", None, f, f, f)
        frustum = legacy("glFrustum", None, *([C.c_double] * 6))
        begin = legacy("glBegin", None, u)
        end = legacy("glEnd", None)
        vertex = legacy("glVertex3f", None, f, f, f)
        normal = legacy("glNormal3f", None, f, f, f)
        color = legacy("glColor4f", None, f, f, f, f)
        multi_tex = bind("glMultiTexCoord2f", None, u, f, f)
        flush = legacy("glFinish", None)
        def link(selected, files):
            key = tuple(selected[stage]["ContentHash"] for stage in ("vsh", "fsh")) + (args.no_pack_dither,)
            if key in run.programs:
                return run.programs[key]
            stages = []
            for stage in ("vsh", "fsh"):
                row = selected[stage]
                source = files[row["ContentHash"].lower()][0].read_bytes()
                if args.no_pack_dither and stage == "fsh":
                    source = source.replace(b"sky += visibility * ((threshold - 0.5) / 255.0);", b"")
                shader, passed, log = gl.compile(source, stage)
                resources.append(("shader", shader))
                if not passed:
                    raise RuntimeError(f"{stage} compilation failed: {log}")
                stages.append(shader)
            program = gl.create_program()
            for shader in stages:
                gl.attach_shader(program, shader)
            gl.link_program(program)
            ok = i()
            gl.get_program_iv(program, 0x8B82, C.byref(ok))
            if not ok.value:
                message = gl.log(program, False)
                gl.delete_program(program)
                raise RuntimeError("Program link failed: " + message)
            run.programs[key] = program
            return program
        program = link(selected, files)
        programs = {"candidate": program}
        if args.benchmark:
            references = ("1.0.9", "1.1.0", "dev2") if args.prism_matrix else ("1.1.0", "1.1.1-dev.1")
            if args.eclipse_matrix:
                references = ("1.1.0", "1.1.1-dev.2", "1.1.1-dev.3")
            if args.benchmark_version:
                references = args.benchmark_version
            for version in references:
                old_key = (args.benchmark/(version+"-variants"), args.benchmark/version/"shaders")
                if old_key not in run.variants:
                    run.variants[old_key] = native.load_variants(*old_key)
                old_index, old_files = run.variants[old_key]
                old_pair = {r["Stage"]:r for r in old_index
                            if (r["Profile"],r["Dimension"],r["Program"],r["LoaderModel"],r["GpuIdentity"]) ==
                               (args.profile,args.dimension,args.program,"Iris render-stage model","Intel")}
                programs[version] = link(old_pair, old_files)
        width, height = args.size, args.height or args.size
        if not (32 <= width <= 1920 and 32 <= height <= 1080):
            raise ValueError("Fixture width must be 32–1920 and height must be 32–1080")
        textures = (u * 3)()
        gen_textures(3, textures)
        resources.append(("textures", textures))
        # GL_RGBA32F output and GL_RGBA8 1x1 fixtures. Nearest sampling and clamp are fixed.
        active_texture(0x84C0)
        bind_texture(0x0DE1, textures[0])
        tex_image(0x0DE1, 0, 0x8814 if args.format == "float" else 0x8058, width, height, 0, 0x1908, 0x1406, None)
        tex_parameter(0x0DE1, 0x2801, 0x2600)
        tex_parameter(0x0DE1, 0x2800, 0x2600)
        for unit, value in ((0, args.albedo), (1, args.light)):
            active_texture(0x84C0 + unit)
            bind_texture(0x0DE1, textures[unit + 1])
            byte = round(value * 255)
            if unit == 0 and args.flash_client_jar:
                from io import BytesIO
                from zipfile import ZipFile
                from PIL import Image
                sprite = "assets/minecraft/textures/environment/celestial/end_flash.png"
                with ZipFile(args.flash_client_jar) as client:
                    image = Image.open(BytesIO(client.read(sprite))).convert("RGBA")
                data = image.tobytes()
                pixel = (C.c_ubyte * len(data)).from_buffer_copy(data)
                tex_image(0x0DE1, 0, 0x8058, *image.size, 0, 0x1908, 0x1401, C.cast(pixel, p))
            elif unit == 1 and args.light_rgb is not None:
                if not all(0 <= c <= 1 for c in args.light_rgb):
                    raise ValueError("light RGB outside unit interval")
                pixel = (C.c_ubyte * 4)(*[round(c * 255) for c in args.light_rgb], 255)
                tex_image(0x0DE1, 0, 0x8058, 1, 1, 0, 0x1908, 0x1401, C.cast(pixel, p))
            elif unit == 1 and args.light_high is not None:
                bright = round(args.light_high * 255)
                pair = (C.c_ubyte * 8)(byte, byte, byte, 255, bright, bright, bright, 255)
                tex_image(0x0DE1, 0, 0x8058, 2, 1, 0, 0x1908, 0x1401, C.cast(pair, p))
            elif unit == 0 and args.pattern != "flat":
                side = width if args.pattern == "fine" else 64
                data = bytearray()
                for y in range(side):
                    for x in range(side):
                        if args.pattern == "fine":
                            t = ((x * 1640531513 ^ y * 2654435761) % 971) / 970
                        else:
                            t = 0.5 + 0.25 * math.cos(x * math.tau / side) + 0.25 * math.sin(y * math.tau / side)
                        value = min(1.0, max(0.0, args.albedo + (t - 0.5) * 0.62))
                        data.extend((round(value * 171), round(value * 139), round(value * 255), round(args.alpha * 255)))
                buf = (C.c_ubyte * len(data)).from_buffer(data)
                tex_image(0x0DE1, 0, 0x8058, side, side, 0, 0x1908, 0x1401, C.cast(buf,p))
            elif unit == 0 and args.alpha_pattern == "sparse":
                tex_w = 64
                buf = (C.c_ubyte * (tex_w * tex_w * 4))()
                a_byte = round(args.alpha * 255)
                for ty in range(tex_w):
                    for tx in range(tex_w):
                        idx = (ty * tex_w + tx) * 4
                        # 25% coverage in vertical rain-streak bands (hits center texel)
                        on = (tx % 4) == 0
                        buf[idx] = byte
                        buf[idx + 1] = byte
                        buf[idx + 2] = byte
                        buf[idx + 3] = a_byte if on else 0
                tex_image(0x0DE1, 0, 0x8058, tex_w, tex_w, 0, 0x1908, 0x1401, C.cast(buf, p))
            else:
                pixel = (C.c_ubyte * 4)(byte, byte, byte, round(args.alpha * 255) if unit == 0 else 255)
                tex_image(0x0DE1, 0, 0x8058, 1, 1, 0, 0x1908, 0x1401, C.cast(pixel, p))
            for parameter, setting in ((0x2801, 0x2600), (0x2800, 0x2601 if args.pattern == "broad" and unit == 0 else 0x2600), (0x2802, 0x812F), (0x2803, 0x812F)):
                if unit == 0 and args.flash_linear and parameter in (0x2801, 0x2800):
                    setting = 0x2601
                tex_parameter(0x0DE1, parameter, setting)
        framebuffer = u()
        gen_framebuffers(1, C.byref(framebuffer))
        resources.append(("framebuffer", framebuffer))
        bind_framebuffer(0x8D40, framebuffer)
        framebuffer_texture(0x8D40, 0x8CE0, 0x0DE1, textures[0], 0)
        if args.scene or args.weather_depth:
            depth_buffer = u()
            bind("glGenRenderbuffers", None, i, C.POINTER(u))(1, C.byref(depth_buffer))
            resources.append(("renderbuffer", depth_buffer))
            bind("glBindRenderbuffer", None, u, u)(0x8D41, depth_buffer)
            bind("glRenderbufferStorage", None, u, u, i, i)(0x8D41, 0x81A6, width, height)
            bind("glFramebufferRenderbuffer", None, u, u, u, u)(0x8D40, 0x8D00, 0x8D41, depth_buffer)
        status = check_framebuffer(0x8D40)
        if status != 0x8CD5:
            raise RuntimeError(f"Framebuffer incomplete: 0x{status:04x}")
        viewport(0, 0, width, height)
        for capability in (0x0BE2, 0x0B71, 0x0B44, 0x0BD0, 0x8DB9):
            disable(capability)  # blend, depth, cull, dither, framebuffer sRGB
        if flash:
            enable(0x0BE2)
            blend_separate(0x0302, 1, 1, 0)  # Native CELESTIAL OVERLAY.
        if args.blend:
            enable(0x0BE2)
            blend_func(0x0302, 0x0303)  # GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA
        # RGBA32F must retain values beyond normalized RGBA8. Probe readback
        # before the shader draw, then restore the fixture's distinct clear color.
        probe_value = (-0.25, 0.125, 1.25, 0.5)
        clear_buffer(0x1800, 0, (f * 4)(*probe_value))  # GL_COLOR
        probe = (f * 4)()
        read_pixels(16, 16, 1, 1, 0x1908, 0x1406, C.cast(probe, p))
        readback_probe = list(probe)
        if args.format == "unorm8":
            probe_value = tuple(round(max(0, min(1, v)) * 255) / 255 for v in probe_value)
        if get_error() or any(abs(a - b) > 1e-6 for a, b in zip(readback_probe, probe_value)):
            raise RuntimeError(f"RGBA32F readback failed: expected {probe_value}, got {readback_probe}")
        clear_color(0.03125, 0.0625, 0.125, 0.25)
        clear(0x00004100 if args.scene else 0x00004000)
        matrix_mode(0x1701)  # projection
        load_identity()
        if args.scene:
            legacy("glOrtho", None, *([C.c_double] * 6))(-1, 1, -1, 1, 0.1, 2)
        elif args.perspective:
            # The off-center face fills the same raster for either diagonal.
            # Its corners have different camera distances, unlike the default
            # symmetric quad which masks normalized-varying interpolation bugs.
            frustum((args.quad_offset_x - args.quad_extent) * 0.5,
                    (args.quad_offset_x + args.quad_extent) * 0.5,
                    (args.quad_offset_y - args.quad_extent) * 0.5,
                    (args.quad_offset_y + args.quad_extent) * 0.5,
                    args.depth * 0.5, args.depth * 4)
        else:
            scale(1 / args.quad_extent, 1 / args.quad_extent, 1)
            translate(-args.quad_offset_x, -args.quad_offset_y, 0)
        # Counter-rotate projection to preserve identical raster geometry while
        # rotating all view-space quantities; this tests coordinate invariance.
        mult_matrix((f * 16)(*inverse_matrix))
        matrix_mode(0x1700)  # modelview
        load_identity()
        mult_matrix((f * 16)(*camera_matrix))
        if flash:
            # Transform Minecraft's flat XZ quad into the screen plane. Keep
            # its border inside the framebuffer to detect discontinuities.
            translate(0, 0, -args.depth)
            legacy("glRotatef", None, f, f, f, f)(90, 1, 0, 0)
            scale(0.75 * args.quad_extent, 1, 0.75 * args.quad_extent)
        uniforms = {"texture": 0, "lightmap": 1, "fogColor": tuple(args.fog_color),
                    "fogStart": args.fog_start, "fogEnd": args.fog_end,
                    "isEyeInWater": args.eye_medium if args.eye_medium is not None else int(args.underwater), "renderStage": args.stage,
                    "rainStrength": args.rain, "nightVision": args.night_vision,
                    "sunPosition": rotate((args.sun_x, args.sun_y, args.sun_z)),
                    "moonPosition": rotate((0.0, 0.2, -1.0)), "skyColor": (0.4, 0.6, 0.85),
                    "entityColor": tuple(args.entity_color or (0.0, 0.0, 0.0, 0.0))}
        def activate(program):
            use_program(program)
            for name, matrix in (("gbufferModelView",camera_matrix),("gbufferModelViewInverse",inverse_matrix)):
                location = uniform_location(program, name.encode())
                if location >= 0:
                    uniform_matrix_4fv(location, 1, 0, (f * 16)(*matrix))
            for name, value in uniforms.items():
                location = uniform_location(program, name.encode())
                if location >= 0:
                    if isinstance(value, tuple) and len(value) == 4:
                        uniform_4f(location, *value)
                    elif isinstance(value, tuple):
                        uniform_3f(location, *value)
                    elif isinstance(value, int):
                        uniform_1i(location, value)
                    else:
                        uniform_1f(location, value)
            material = attrib_location(program, b"mc_Entity")
            if material >= 0:
                vertex_attrib_1f(material, args.material_id or 0)
        color(*(args.end_flash,) * 4 if flash else (args.vertex_rgb,) * 3 + (1,))
        normal(*args.normal)
        activate(program)
        def draw(bounds=(-1, -1, 1, 1), depth=args.depth):
            left, bottom, right, top = bounds
            corners = ((left, bottom, 0, 0), (right, bottom, 1, 0),
                       (right, top, 1, 1), (left, top, 0, 1))
            indices = {"quads": (0, 1, 2, 3), "forward": (0, 1, 2, 0, 2, 3),
                       "reverse": (0, 1, 3, 1, 2, 3)}[args.triangulation]
            begin(0x0007 if args.triangulation == "quads" else 0x0004)
            for index in indices:
                x, y, s, t = corners[index]
                multi_tex(0x84C0, s, t)
                block_coord = 0.03125 + 0.9375*s if args.light_gradient else args.block_coord
                sky_coord = 0.03125 + 0.9375*t if args.light_gradient else args.sky_coord
                multi_tex(0x84C1, block_coord, sky_coord)
                if flash:
                    vertex(x, 0, -y)
                else:
                    vertex(x * args.quad_extent + args.quad_offset_x,
                           y * args.quad_extent + args.quad_offset_y, -depth)
            end()
        scene = None
        if args.weather_depth:
            if args.program != "gbuffers_weather" or not args.blend or args.benchmark:
                raise ValueError("depth fixture requires blended precipitation without timing")
            # Occlude the left quarter with near depth. Check that the
            # visible layer does not write depth under a read-only mask.
            enable(0x0B71)
            clear(0x0100)
            enable(0x0C11)
            legacy("glScissor", None, i, i, i, i)(0, 0, width//4, height)
            clear_buffer(0x1801, 0, (f * 1)(0))
            disable(0x0C11)
            depth_mask = legacy("glDepthMask", None, C.c_ubyte)
            depth_mask(0)
        if not args.skip_draw:
            draw()
        if args.weather_depth:
            depth_mask(1)
            sample = (f * 4)()
            read_pixels(1, 1, 1, 1, 0x1908, 0x1406, C.cast(sample, p))
            assert list(sample) == [0.03125, 0.0625, 0.125, 0.25]
            read_pixels(width//2, height//2, 1, 1, 0x1902, 0x1406, C.cast(sample, p))
            assert sample[0] == 1
            disable(0x0B71)
        if args.scene:
            def pixel(x, y, component=0x1908):
                values = (f * (4 if component == 0x1908 else 1))()
                read_pixels(int((x + 1) * width / 2), int((y + 1) * height / 2),
                            1, 1, component, 0x1406, C.cast(values, p))
                return list(values)

            scene = {"background_before": pixel(0, 0.75), "sky_depth": pixel(0, 0.75, 0x1902)}
            enable(0x0B71)
            # Stand-ins use fixed pipeline colours and disjoint rectangles.
            # Terrain below uses the actual shader pair for this source version.
            depth_mask = legacy("glDepthMask", None, C.c_ubyte)
            terrain_pair = {row["Stage"]: row for row in index
                            if (row["Profile"], row["Dimension"], row["Program"],
                                row["LoaderModel"], row["GpuIdentity"]) ==
                            (args.profile, "End", "gbuffers_terrain", "Iris render-stage model", "Intel")}
            activate(link(terrain_pair, files))
            draw((-1, -1, 1, -0.2), 0.36)
            terrain = pixel(0, -0.6)
            if pixel(0, -0.6, 0x1902)[0] >= 1:
                raise RuntimeError("Terrain fixture did not write depth")
            use_program(0)
            color(1, 0, 0, 1)
            draw((-0.2, -0.8, 0.2, -0.4), 0.6)
            if pixel(0, -0.6) != terrain:
                raise RuntimeError("Occluded primitive leaked through terrain")
            scene["terrain"] = terrain
            for name, x, rgba, blend in (
                ("translucent", -0.8, (0.2, 0.8, 0.3, 0.5), (0x0302, 0x0303)),
                ("dragon-radiance", -0.4, (0.3, 0.1, 0.25, 0.5), (0x0302, 1)),
                ("particle", 0.0, (0.8, 0.4, 0.1, 0.75), (0x0302, 0x0303)),
                ("portal", 0.4, (0.2, 0.1, 0.5, 1), None),
                ("gateway", 0.8, (0.1, 0.5, 0.6, 1), None),
            ):
                old = pixel(x, 0.25)
                color(*rgba)
                if blend:
                    enable(0x0BE2)
                    blend_func(*blend)
                    depth_mask(0)
                draw((x-0.15, 0.08, x+0.15, 0.42), 0.36)
                if blend:
                    disable(0x0BE2)
                    depth_mask(1)
                    weight = 1 if blend[1] == 1 else 1 - rgba[3]
                    expected = [a * rgba[3] + b * weight for a, b in zip(rgba, old)]
                else:
                    expected = list(rgba)
                result = pixel(x, 0.25)
                if max(abs(a-b) for a,b in zip(expected, result)) > 2e-6:
                    raise RuntimeError(f"Incorrect {name} composition: {result}, expected {expected}")
                depth = pixel(x, 0.25, 0x1902)[0]
                if bool(depth < 1) == bool(blend):
                    raise RuntimeError(f"Incorrect {name} depth-mask result: {depth}")
                scene[name] = {"before": old, "after": result, "depth": depth}
            scene["background_after"] = pixel(0, 0.75)
            if scene["background_before"] != scene["background_after"]:
                raise RuntimeError("The foreground changed an untouched background pixel")
        flush()
        pixels = (f * (width * height * 4))()
        read_pixels(0, 0, width, height, 0x1908, 0x1406, C.cast(pixels, p))
        error = get_error()
        center_offset = 4 * ((height // 2) * width + width // 2)
        center = list(pixels[center_offset:center_offset + 4])
        finite = all(math.isfinite(v) for v in pixels)
        changed = any(abs(center[j] - [0.03125, 0.0625, 0.125, 0.25][j]) > 0.01 for j in range(4))
        expected_changed = not (args.skip_draw or args.expect_discard)
        if error or not finite or (changed != expected_changed):
            raise RuntimeError(f"Draw/readback failed: GL error 0x{error:04x}, finite={finite}, changed={changed}, expected_changed={expected_changed}, center={center}")
        timing = {"status": "NOT MEASURED"}
        if args.benchmark:
            gen_queries = bind("glGenQueries", None, i, C.POINTER(u))
            begin_query = bind("glBeginQuery", None, u, u)
            end_query = bind("glEndQuery", None, u)
            query_result = bind("glGetQueryObjectui64v", None, u, u, C.POINTER(C.c_uint64))
            delete_queries = bind("glDeleteQueries", None, i, C.POINTER(u))
            draws = args.timing_draws or 12
            versions = list(programs)
            rotations = [order[n:]+order[:n] for order in (versions,versions[::-1]) for n in range(len(versions))]
            if args.all_orders:
                rotations = list(permutations(versions))
            warmup_start = time.monotonic()
            for order in rotations * args.benchmark_warmup_rounds:
                for name in order:
                    activate(programs[name])
                    for _ in range(draws):
                        draw()
            flush()
            warmup_seconds = time.monotonic() - warmup_start
            rounds = 120 if args.all_orders else 56 if args.prism_matrix else 24
            queries = (u*(rounds*len(versions)))()
            gen_queries(len(queries), queries)
            samples=[]
            try:
                for rep in range(rounds):
                    for slot,name in enumerate(rotations[rep%len(rotations)]):
                        activate(programs[name])
                        idx=rep*len(versions)+slot
                        begin_query(0x88BF,queries[idx])
                        for _ in range(draws):
                            draw()
                        end_query(0x88BF)
                        samples.append(dict(round=rep, slot=slot, version=name))
                # Submit all queries before waiting for the final one. Poll
                # availability so GL_QUERY_RESULT never synchronises a draw.
                legacy("glFlush", None)()
                available = u()
                query_available = bind("glGetQueryObjectuiv", None, u, u, C.POINTER(u))
                deadline = time.monotonic() + 30
                while not available.value:
                    query_available(queries[-1], 0x8867, C.byref(available))
                    if not available.value:
                        if time.monotonic() >= deadline:
                            raise RuntimeError("GPU timer-query availability timed out")
                        time.sleep(0.001)
                for query,row in zip(queries,samples):
                    nanos = C.c_uint64()
                    query_result(query,0x8866,C.byref(nanos))
                    if get_error() or not nanos.value:
                        raise RuntimeError("GPU timer query failed")
                    row["batch_ns"] = nanos.value
                summaries={}
                for name in versions:
                    per_draw=sorted(r["batch_ns"]/draws/1000 for r in samples if r["version"]==name)
                    summaries[name]={"median_us":statistics.median(per_draw),"p95_us":per_draw[math.ceil(0.95*len(per_draw))-1]}
                    summaries[name]["p99_us"] = per_draw[math.ceil(0.99 * len(per_draw))-1]
                    summaries[name]["sample_variance_us2"] = statistics.variance(per_draw)
                timing=dict(query_retrieval="batched with GL_QUERY_RESULT_AVAILABLE", draws_per_sample=draws, warmup_batches_per_version=len(rotations)*args.benchmark_warmup_rounds, warmup_seconds=warmup_seconds, samples=samples, per_draw=summaries)
            finally:
                delete_queries(len(queries),queries)
        out_of_normalized_range = sum(v < 0 or v > 1 for v in pixels)
        png_path = None
        if not args.skip_png:
            rgba = bytes(round(max(0, min(1, v)) * 255) for v in pixels)
            png_path = args.output_dir / "render.png"
            png(png_path, width, height, rgba)
        (args.output_dir / "pixels.rgba32f").write_bytes(bytes(pixels))
        result = {"status": "NATIVE GPU RENDER VERIFIED", "synthetic": True, "driver": driver,
                  "variant": {stage: {"source": selected[stage]["OriginalSource"], "hash": selected[stage]["ContentHash"]} for stage in selected},
                  "profile": args.profile, "dimension": args.dimension, "program": args.program,
                  "fixture": {"albedo": args.albedo, "light": args.light, "light_rgb": args.light_rgb, "light_high": args.light_high, "alpha": args.alpha, "water_material": args.water, "material_id": args.material_id, "block_coord": args.block_coord, "sky_coord": args.sky_coord, "light_gradient": args.light_gradient, "uniforms": uniforms,
                              "gbufferModelView": camera_matrix,
                              "geometry": {"full_screen_quad_extent": args.quad_extent, "view_depth": args.depth,
                                           "offset": [args.quad_offset_x, args.quad_offset_y],
                                           "triangulation": args.triangulation, "perspective": args.perspective,
                                           "normal": args.normal, "camera_pitch": args.camera_pitch, "camera_yaw": args.camera_yaw, "projection_counter_rotated": True},
                              "blend": args.blend, "alpha_pattern": args.alpha_pattern, "texture_pattern": args.pattern, "pack_dither": not args.no_pack_dither},
                  "framebuffer": f"{width}x{height} {args.format}; sRGB conversion, depth test, culling and GL dither disabled for base draw",
                  "readback_probe_rgba32f": readback_probe, "out_of_normalized_range_channels": out_of_normalized_range,
                  "center_rgba_float": center, "range": [min(pixels), max(pixels)], "finite": finite,
                  "scene": scene, "draw_changed_clear": changed, "gl_error": error, "timing": timing, "png": str(png_path) if png_path else None}
        (args.output_dir / "result.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
        print(json.dumps({"status": result["status"], "center": center, "png": str(png_path)}))
    finally:
        for kind, object_ in reversed(resources):
            if kind == "renderbuffer":
                bind("glDeleteRenderbuffers", None, i, C.POINTER(u))(1, C.byref(object_))
            elif kind == "framebuffer":
                delete_framebuffers(1, C.byref(object_))
            elif kind == "textures":
                delete_textures(3, object_)
            else:
                gl.delete_shader(object_)
        if session is None:
            run.close()


if __name__ == "__main__":
    main()
