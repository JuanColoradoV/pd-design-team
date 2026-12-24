# Figma adapter

How the team reads from and writes to Figma through an MCP connection. Use this when `design_tool` in
`PROJECT.md` is figma. Tool names were checked against Figma's docs and a connected remote server's tool list
in December 2026; verify them against what your connection exposes, since they change.

## Detect

- Brief: URLs like `figma.com/design/:fileKey/:name?node-id=1-2` (also `/file/`, `/board/` for FigJam).
- Repo: Code Connect files, or tokens exported from Figma variables.
- MCP: Figma tools (`get_design_context`, `get_metadata`, `get_variable_defs`, `get_screenshot`, and a
  write tool such as `use_figma`) in the session's tool list. Names vary by server; check, don't assume.
  If none are connected, use the fallback ladder in `README.md`.
- Which server: Figma has two, and they differ. The remote one (`https://mcp.figma.com/mcp`) can write and
  needs a link or node id. The desktop one (local, app open) can also read the current selection but can't
  write to the canvas. No `use_figma` in the tool list means plan for reading only.

## Capabilities

Typical; verify in session.

| Capability | Typical |
|------------|---------|
| Read system | yes: variables, styles, components |
| Write canvas | remote server only, through `use_figma` |
| Render/screenshot | yes: `get_screenshot` |
| Inspect bindings | yes: `get_design_context` shows variable bindings and component references |
| Prototype | limited; verify |
| Export | the asset export tool on the remote server; code references; Code Connect where available |

## Read the system

If `create_session` is in the tool list, call it once with the file key before other file tools and pass the
returned id as `sessionId` in later calls for the same task.

| Tool | Use for |
|------|---------|
| `get_metadata(fileKey, nodeId)` | Structure overview: node ids, names, types, positions, sizes. |
| `get_design_context(fileKey, nodeId)` | Primary read for a node: reference code, variable bindings, screenshot. Best for "what is this and which tokens does it use." |
| `get_variable_defs(fileKey, nodeId)` | Variables used by that node, not the file's full inventory. |
| `get_libraries(fileKey)`, `search_design_system(fileKey, queries)` | Libraries on the file, and components, variables, and styles by name. Remote only. Search here before declaring a gap. |
| `get_screenshot(fileKey, nodeId, maxDimension)` | Visual render, often returned as a short-lived URL. Raise `maxDimension` for fine detail. |

From a URL `.../design/:fileKey/:name?node-id=1-2`, take `fileKey` and `nodeId` `1:2`. For a branch URL
(`/design/:fileKey/branch/:branchKey/:name`), pass `branchKey` as the `fileKey`; the other key opens the parent
file.

## Write

Write calls (such as `use_figma`) are easy to get subtly wrong, so Figma requires its own guidance to be
loaded first: `figma-use` before `use_figma`, and `figma-design-to-code` before `get_design_context`. Load
them as skills if your runtime has them, otherwise as MCP resources (`skill://figma/figma-use/SKILL.md`). If
neither is available, read the tool's own schema first. Those skills cover how to call the tools; this
contract still decides what gets built.

When writing, bind Figma variables and styles, use the project's semantic text styles, and use real
component variants (`design-system.md`). If a needed token or variant is missing, stop, flag it to
`SYSTEM-BACKLOG`, and use the closest existing part with the substitution noted.

## Audit

Run this after each batch of frames, before the next task, for `pd-mocks` and any skill that renders
frames. The reason: a screenshot can look right while the bindings underneath are wrong (a raw hex that
resembles a token, a detached copy of a component), and those defects surface later as drift in
handoff. Audit every frame, not a sample.

For each frame, read `get_design_context` (and `get_metadata` where needed) plus `get_screenshot`:

1. **Text clipping** at any edge, including nested containers; sane wrapping.
2. **Overflow:** children sitting outside parent bounds, card to card.
3. **Color binding:** every fill and stroke resolves to a bound variable in the design context output,
   not just visually plausible. Look especially for near-miss colors that look right but aren't the
   bound token (two similar warm hues, an off-white one step from the surface token).
4. **Icons are real shapes:** no placeholder geometry (a magnifier has a handle, arrows have heads),
   preferably real instances from the system's icon set.
5. **Column alignment:** sibling columns in a row share widths.
6. **Instance integrity:** every element meant to be a system component is an actual instance of the
   named component (main-component reference present), not a detached or hand-assembled lookalike.
7. **Type-style binding:** every text layer uses the bound text-style object, not a local override that
   matches size and weight by eye.

Report findings in one table and fix before the next batch:

| Frame | Issue type | Detail | Severity |
|-------|-----------|--------|----------|
| ... | Text clipping | CTA label clipped on right edge | High |

Use the severity scale in `compliance.md`. If a finding can't be fixed with real system parts after two
attempts (for example no matching icon exists), log it to `SYSTEM-BACKLOG` as a blocking gap and note
the unresolved finding in the artifact; don't ship a fabricated substitute silently.

## Export & handoff

Screenshots and design context feed `pd-handoff`; Code Connect maps components to code where the project
uses it and it is available (`pd-handoff`).

## Known quirks

- Desktop server (observed 2026): `get_variable_defs` returned variables for the current selection, not for an
  arbitrary node id. On a "nothing selected" error, ask the user to select the relevant frame and retry. The
  remote server takes a node id instead.
- `get_metadata` with no node id is documented to list the top-level pages, but it once returned only some of
  them (observed 2026). If a page you expect is missing, use a node id from the file URL.
- Calls are rate-limited by seat, and View and Collab seats get very few per month (Figma docs, December 2026).
  On a limit error, say which frames were not audited instead of guessing.
