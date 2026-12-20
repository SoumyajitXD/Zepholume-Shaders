# Operation Eclipse development ledger

1. Located the clean Prism Dev.3 branch at `6dfcf0f35902f8f9dddab40392f12fb0727d192c`. Created the separate `eclipse-dev4` checkout from that revision. The installed Fabric copy and preserved Dev.3 distribution match SHA-256 `A831183DADA91AB65182624B28571943E98C2B8C09D7A9DF7E8115A8033CC4DE`.
2. Correlated all 18 original screenshots with the full 645-line log. Traced the actual 26.1.2 End draws and 1.11.4 Iris shader selection, blend state and vertex mapping.
3. Routed the modern flash through the existing passthrough branch and applied native zero-alpha masking to all End textured draws. Preserved the Dev.3 End fog fan, terrain, palette and entity paths.
4. Extended the Prism GLSL corpus, loader and WGL tests, pinned the additional historical ZIPs and closed a ZIP CRC verification gap. Set active metadata and packaging defaults to 1.1.1-dev.4.

Archived inventory, profile definitions, digests and dependency summary are under [evidence](evidence/). Previous validation, timing and packaging results remain under [Dev.3 reports](../v111-dev3/).
