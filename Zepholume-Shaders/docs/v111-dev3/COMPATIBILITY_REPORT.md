# Compiler and loader compatibility

Structural validator checked 112 programs. WSL Kali glslang 16.2.0 linked 546 unique pairs across 588 logical cases. Windows Application Control blocked the Windows binary despite its verified hash. Separate Intel WGL 3.3 compatibility tests compiled 966 unique stages and linked 588 logical pairs. The final line-ending and localization update produced a byte-identical program index.

Installed Iris 1.11.4 on Fabric 26.1.2, Iris 1.10.8 on Fabric 1.21.11 and Oculus 1.8.0 on Forge 1.20.1 each produced 315 logical results and 234 unique pairs. Those outputs passed glslang and Intel OpenGL 3.3 compile and link using the standalone AST patcher harness. The fixture uses stage macros and terrain/overlay variants. It excludes full shaderpack loading, draw submission and actual gameplay.

Five existing profiles, 23 settings and 23 localized option labels survive. Static reference scan found no unreferenced setting. Two additional profile overrides exercise features off and high overrides. No required loader feature flag, sampler or buffer was added.

- [Iris programs](https://shaders.properties/current/reference/programs/gbuffers/)
- [Rendering uniforms](https://shaders.properties/current/reference/uniforms/rendering/)
- [Rendering properties](https://shaders.properties/current/reference/shadersproperties/rendering/)
- [Configuration overview](https://shaders.properties/current/reference/shadersproperties/overview/)
- [Feature flags](https://shaders.properties/current/reference/shadersproperties/features/)
- [Khronos glslang](https://github.com/KhronosGroup/glslang)
- [OpenGL timer query](https://registry.khronos.org/OpenGL/extensions/ARB/ARB_timer_query.txt)
