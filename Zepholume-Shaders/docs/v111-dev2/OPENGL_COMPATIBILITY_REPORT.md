# OpenGL compatibility

The Intel UHD Graphics 730 driver build 32.0.101.7085 returned exact OpenGL **3.3.0 compatibility**, profile mask `0x2`, and GLSL 3.30 after a WGL `wglCreateContextAttribsARB` request for version 3.3 with the compatibility bit. All 930 unique standalone stages compiled and all 588 dimension/profile/feature/model program pairs linked in that context. A synthetic layered End scene also executed there with finite RGBA32F readback and depth checks. Standalone models describe loader macros, while the actual loader transforms are tested and reported separately.

The benchmarking lane uses a legacy WGL request and obtained OpenGL 4.6 compatibility on the same GPU. The requested 3.3 driver report records its actual version and both requests stay separate. Installed-loader programs can be emitted at a higher GLSL version than the authored 330 compatibility stages. In particular the Oculus fixture can produce 410 core. The native 3.3 pass therefore qualifies the authored pack stages, not the full Oculus runtime on a 3.3-only endpoint.

See `opengl-33-final-matrix.json` and `synthetic-scene-matrix.json` in the evidence directory.
