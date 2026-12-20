# Offline validation

Source structural validation checked 112 program files, five profiles, includes, entry points, interfaces and attachment rules. The standalone reference matrix passed 588 logical pairs and 546 unique pairs with Kali glslang 16.2.0 in link mode. The native Windows binary matched SHA-256 `EC413E219E2DFD1B37B50FAE16805E0C827DC77F74585E3A82E1DF23BE5E7235`. Windows Application Control blocked execution, so the reference checks used the established WSL fallback. The matching Intel 3.3 driver compiled 966 unique stages and linked all 588 logical pairs independently.

The distribution suite verified source, extracted trees, ZIP metadata and source identity, CRC rejection, malformed archive paths and hash-pinned older distributions. Java ZipFS and ZipFile verified root discovery and CRC of the historical archives. See the raw matrices and test output in [evidence](evidence/).
