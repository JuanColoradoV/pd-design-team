# pd-design-team

**A design team for your AI agent.** 16 skills that plan, design, write, check their own work, and tell you
what they could not check. Free, MIT.

[![A light travels through sixteen objects, one per skill. It lights up the lead, the shared contract, and the nine specialists this job needs, and leaves five in the dark](.github/assets/team.gif)](https://github.com/JuanColoradoV/pd-design-team/blob/main/.github/assets/launch.mp4)

[Watch the 30-second video](https://github.com/JuanColoradoV/pd-design-team/blob/main/.github/assets/launch.mp4) · [Open the full example](examples/pantry-meal-planner/) · [Leer en español](README.es.md)

## Install

In Claude Code:

```
/plugin marketplace add JuanColoradoV/pd-design-team
/plugin install pd-design-team@pd-design-team
```

In Codex, Antigravity, Gemini CLI, or Cursor (it also covers Claude Code, so use one or the other, not both):

```bash
git clone https://github.com/JuanColoradoV/pd-design-team.git
cd pd-design-team && scripts/install.sh
```

Then ask for something:

> Use pd-design-lead to redesign our checkout flow.

It asks what it needs, proposes the smallest team for the job, and waits for your OK before it writes a file.

## What you get

**Real files, in your repo.** Research, flows, screen specs with every state, copy, visual specs, QA, and
developer handoff, all in `docs/design/`. Screens in Figma or Pencil when the agent is connected to them, or
a coded mock built from your own components and tokens.

![Three screens from the worked example, a fictional recipe app: a week planner, a recipe picker and a shopping list](.github/assets/files.jpg)

**A receipt for the work.** The QA report lists what was checked, what was found, and what was not tested.

![A printed QA report. Usability, contrast, target size and design versus spec were checked. It found 0 critical, 0 high, 5 medium and 4 low issues. Screen reader, automated scan and keyboard pass are marked not tested. Verdict: pass with conditions](.github/assets/receipt.jpg)

Both come from [`examples/pantry-meal-planner`](examples/pantry-meal-planner/), a complete run on a fictional
app. The plan, the mistakes, and the retro are in there too.

## A real session

![A real Claude Code session: pd-design-lead reads the brief, plans the smallest team, lists the checks it can't run this session, asks four questions, and waits for an OK before writing any file](.github/assets/demo.gif)

## Why it's different

- **Binds to your real design system.** Specialists use your live type roles, tokens, and component
  variants and never invent names. When something is missing they log a gap, use the closest real part,
  and the system-ops loop decides whether to add it.
- **Works through files, not chat.** Every specialist reads declared input artifacts and writes one
  output artifact with a standard header in `docs/design/`. Any model can pick up where another left off.
- **Honest by construction.** Research separates findings from assumptions and needs dated sources for
  market claims. QA reports the checks it performed ("no failures found in the checks performed on 6 screens:
  automated scan, keyboard, contrast; screen readers not tested") instead of claiming conformance. Nobody reports an audit it couldn't run.
- **Evaluates and adapts.** Each effort starts with a session check (which tools are connected, whether
  the model has vision, subagents, web search) and plans around reality with open fallbacks. Each effort
  ends with a retro that writes project lessons to `LEARNINGS.md`, which every specialist reads next time.
- **Accessibility is the floor.** WCAG 2.2 AA by default, applied in every discipline rather than bolted on
  at the end; usability heuristics in every QA pass.
- **Domain packs.** Regulated domains plug in through packs (a healthcare pack ships; a template is
  included). Regulatory checks run only when the project declares them.
- **Built to be tested against models.** A 53-scenario behavioral eval suite lets you check whether a
  new model actually follows the contract; results go in `evals/results/`.

## The team

Start with `pd-design-lead` for anything bigger than one discipline. For a single task, call the specialist:

> Use pd-ux-writing to rewrite the error messages on the signup form.

> Use pd-ux-qa to audit these screens for accessibility.

| Skill | Does |
|-------|------|
| [`pd-design-lead`](skills/pd-design-lead/SKILL.md) | Orchestrator: scope, session check, plan, route, index, retro |
| [`pd-foundations`](skills/pd-foundations/SKILL.md) | The shared contract every specialist loads first |
| [`pd-ux-research`](skills/pd-ux-research/SKILL.md) | Discovery, interviews, synthesis, personas, JTBD, opportunities |
| [`pd-ux-architecture`](skills/pd-ux-architecture/SKILL.md) | Content model, taxonomy, sitemap, navigation, findability |
| [`pd-ux-flows`](skills/pd-ux-flows/SKILL.md) | User flows, task flows, journey maps, state logic |
| [`pd-ux-design`](skills/pd-ux-design/SKILL.md) | Layout, interaction, screen specs, every state |
| [`pd-ux-writing`](skills/pd-ux-writing/SKILL.md) | Microcopy, errors, empty states, voice and tone, i18n |
| [`pd-visual-design`](skills/pd-visual-design/SKILL.md) | Type, color, spacing, hierarchy through tokens |
| [`pd-design-system`](skills/pd-design-system/SKILL.md) | Map a design to real system parts |
| [`pd-design-system-ops`](skills/pd-design-system-ops/SKILL.md) | Grow and guard the system: gaps, versions, deprecations |
| [`pd-mocks`](skills/pd-mocks/SKILL.md) | Build mocks in your design tool or in code, then audit them |
| [`pd-prototyping`](skills/pd-prototyping/SKILL.md) | Interactive prototypes and purposeful motion |
| [`pd-responsive`](skills/pd-responsive/SKILL.md) | Breakpoints, adaptive layout, platform conventions |
| [`pd-ux-qa`](skills/pd-ux-qa/SKILL.md) | Heuristics, accessibility, regulatory, design-vs-spec QA |
| [`pd-handoff`](skills/pd-handoff/SKILL.md) | Engineering-ready specs, token/component→code mapping |
| [`pd-metrics`](skills/pd-metrics/SKILL.md) | Success metrics, instrumentation, impact reading |

On a new project the lead first creates `docs/design/PROJECT.md` with the product, users, design system,
tools, compliance, and locale. It infers what it can and asks only for the rest.

## Design tools

It works with whatever your designers use, or with nothing but screenshots.

| Adapter | For | Status |
|---------|-----|--------|
| `figma.md` | Figma: read the system, build frames, verify bindings | Used in practice |
| `pencil.md` | Pencil `.pen` files via its MCP | Read path verified; write path from the vendor docs |
| `code.md` | Design systems in code: tokens, component libraries, Storybook | Used in practice |
| `manual.md` | No tool connected: screenshots, exports, inspect values | Used in practice |
| `diagrams.md` | Flows and architecture: Mermaid by default, whiteboards if connected | Used in practice |
| `penpot.md` | Penpot, including native design tokens | From docs; uses Penpot's official MCP, else falls back to code/manual |
| `sketch.md` | Sketch libraries, symbols, color variables | From docs; uses Sketch's official MCP, else falls back |
| `framer.md` | Framer components, styles, code components | From docs; uses Framer's official MCP, else falls back |

Reports from people using the doc-based adapters with a live connection are very welcome.

Adding a tool is one file: copy `_template.md`.

## More on installing

<details>
<summary>Where files go, updates, Codex settings, and claude.ai uploads</summary>

`install.sh` targets `~/.claude/skills` for Claude Code and `~/.agents/skills`, which Codex, Antigravity,
Gemini CLI, and Cursor share. It also removes its own older installs from `~/.codex/skills` and
`~/.gemini/skills`, where a second copy can duplicate or hide the current one. The standalone Antigravity IDE
needs `scripts/install.sh antigravity`. Pass one runtime (`scripts/install.sh claude`), install into a project (`--dir ./.claude/skills`), copy instead of link (`--copy`), or remove
(`--uninstall`). Symlinks mean one `git pull` updates every runtime.

**After updating an agent or this repo**, run `python3 scripts/doctor.py`. It reads each runtime's setup and
reports broken links, old copies, and duplicates, without changing anything.

**Codex 0.176 and later** shows the model skill names without their descriptions, so it may not pick a skill
on its own. Call skills by name ("use pd-design-lead"), or set `omit_skill_descriptions = false` under
`[features]` in `~/.codex/config.toml`.

**Uploaded skills** (e.g. claude.ai): `scripts/package.sh` builds one zip per skill plus an all-in-one
zip in `dist/`. Every specialist loads `pd-foundations`, so upload it (and `pd-design-lead`) together with
the specialists you want. Uploads don't update themselves: upload again after each release, because Claude
Code can load them next to your local copy.

</details>

## Layout

```
skills/
  pd-foundations/
    SKILL.md
    references/      contract: working agreement, project profile, adaptation, handoff protocol,
                     principles, accessibility, compliance, design system, integrations
      tools/         design-tool adapters
      domains/       domain packs (healthcare, _template)
    templates/       PROJECT.md, LEARNINGS.md, artifact, INDEX, SYSTEM-BACKLOG, CHANGELOG
  pd-*/SKILL.md      one folder per specialist (some with references/)
evals/               behavioral scenarios for checking a model against the contract
scripts/             validate.py · doctor.py · install.sh · package.sh
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), the [code of conduct](CODE_OF_CONDUCT.md), the
[security policy](SECURITY.md), and the [accessibility statement](ACCESSIBILITY.md). In short: keep skills generic (project data belongs in the
project's `PROJECT.md`), run `python3 scripts/validate.py`, and add or update an eval scenario for any
behavior you change.

## Who made this

I'm [Juan Colorado](https://juancoloradov.github.io/portfolio/), a product designer who builds. Design
teams are reliable because someone checks every step. An agent with one big prompt skips that, so I gave it a
team. If it helps you, a star helps other
people find it. If it breaks, [open an issue](https://github.com/JuanColoradoV/pd-design-team/issues).

## License

[MIT](LICENSE)
