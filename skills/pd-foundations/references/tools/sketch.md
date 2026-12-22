# Sketch adapter

Sketch is a macOS design tool; documents are `.sketch` files. Use this when `design_tool` is `sketch`.
Checked against Sketch's official docs in December 2026, not in a live session; verify tool names against what
is connected.

## Detect

- Repo files: `*.sketch` (a zip archive of JSON), exported tokens or assets.
- Brief: Sketch Cloud or workspace links, or a mention of Sketch libraries.
- MCP: Sketch ships an official local server (sketch.com/docs/mcp-server). It needs Sketch 2025.2.4 or later,
  not the Mac App Store version, with the app running and the server switched on (it is off by default).
  Documented tools: `get_guide`, `get_document_info`, `get_layer_tree_summary`, `get_libraries`,
  `get_design_assets`, `get_symbol_overrides`, `get_screenshot`, `run_code`, `get_comments`, `save_comment`.
  Sketch runs on macOS only, so a remote or Linux session usually has no access to it.

## Capabilities

Typical of the official server; verify in session. Without it, assume none of these are available directly.

- Read system: yes, `get_libraries`, `get_design_assets`, and `get_symbol_overrides`.
- Write canvas: yes, `run_code`, which runs code against the Sketch API.
- Render/screenshot: yes, `get_screenshot`.
- Inspect bindings: through `run_code`, or in the app's inspector.
- Prototype: Sketch has prototyping links; coverage through the MCP unknown.
- Export: PNG, SVG, PDF, and slices via the app; tokens as CSS or JSON.

## Read the system

The reusable parts in Sketch are Libraries (shared documents), Symbols with overrides, Color Variables,
and Text Styles and Layer Styles. Read them by name from the library or from user-provided exports.
Symbols are the component equivalent: overrides are the property axes, so list which overrides each
symbol exposes. Quote names exactly.

## Write

With the server connected, read `get_guide` before the first `run_code` call, then build with real symbols, library styles, and color variables rather than
local values. Without one, deliver a spec and a code prototype (`manual.md`) and name the symbol and style
to use for each element so the designer can place them.

## Audit

Follow `README.md`. In the app, check that layers use a Text Style and a Color Variable (not a
detached or local value), that symbols are linked to the library (not detached), and that nothing clips
outside its frame (artboard in older versions). From images alone, only clipping, overflow, and alignment are checkable; state that
the binding checks were not performed.

## Export & handoff

Export slices as SVG or PNG; Sketch exports Color Variables as CSS or JSON and Text and Layer
Styles as JSON, so use those files for `pd-handoff` rather than retyping values. Sketch's own handoff, if the team uses it, is outside this adapter.

## Known quirks

Unverified. A frequent one in practice: symbols detached from the library look identical but stop
receiving updates, so check the link, not the look.
