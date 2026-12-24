# Penpot adapter

Penpot is an open-source, browser-based design tool, self-hostable, built on SVG and CSS-oriented
concepts (flex and grid layout). Use this when `design_tool` is `penpot`. Checked against Penpot's
official docs and MCP source in December 2026 (Penpot 2.20), not in a live session; verify tool names against
what is connected.

## Detect

- Repo files: exported `.penpot` files, SVG exports, a tokens JSON file.
- Brief: URLs on `design.penpot.app` or a self-hosted Penpot host.
- MCP: Penpot ships an official server (help.penpot.app/mcp), remote (`https://<domain>/mcp/stream`) or
  local (see Penpot's own install instructions). Documented tools: `high_level_overview`, `penpot_api_info`,
  `execute_code`, `export_shape`, `import_image`. Community servers use other names, so read the schemas.

## Capabilities

Typical of the official server; verify in session.

- Read system: yes, components, styles, tokens, pages, and layers through `execute_code`.
- Write canvas: yes, through `execute_code`.
- Render/screenshot: yes, `export_shape` returns PNG or SVG.
- Inspect bindings: through `execute_code`; Penpot's inspect tab also shows tokens and CSS.
- Prototype: Penpot has interactions and flows in the app; MCP coverage unknown.
- Export: PNG, JPEG, WEBP, SVG, and PDF from the app.

## Read the system

- Design tokens: Penpot has native tokens, stored in the Design Tokens Community Group (DTCG) format (check
  current docs for supported token types and import/export). Prefer the exported tokens JSON when no MCP is connected.
- Components and variants live in the file's assets; library files can be shared across files.
- Quote token and component names exactly. Aliases (a semantic token pointing at a primitive) resolve to
  the semantic name.

## Write

Call `high_level_overview` first, and look up unfamiliar calls with `penpot_api_info` instead of guessing the
API. Build with token-bound values, real component instances, and layout (flex or grid) rather than fixed
positions, per `design-system.md`. Without a connected server, produce a spec and an HTML/CSS prototype
(`manual.md`) and hand the user the steps to apply it. Penpot's CSS-native model makes the code prototype a
close fit for the eventual design.

## Audit

Follow the contract in `README.md`: every frame, bindings over looks. Penpot's inspect panel shows
whether a value is a token reference; if you can only see images, the binding and instance checks cannot
be done, so say so. Clipping, overflow, and alignment can be checked from screenshots. Two attempts, then
a blocking gap in `SYSTEM-BACKLOG`.

## Export & handoff

SVG and CSS are native, so handoff to code is direct: exported SVG for icons and artwork, tokens JSON
mapped to CSS variables or a Tailwind config (`pd-handoff`). Self-hosted projects may have other export
paths; verify.

## Known quirks

From the vendor docs, not reproduced here. Record what you observe, with the Penpot version.

- The MCP works through an open Penpot tab. If calls stop answering, ask the user whether the tab is still
  open, connected, and awake.
- The remote server has no access to local files.
