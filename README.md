# pd-design-team

A product-design team for AI agents. One lead reads the request, decides which specialists the job needs, and leaves the rest out with a reason. A shared contract keeps their files consistent, and 14 specialists do the work.

## What you get

- **A plan first.** The lead writes down who works, in what order, and who stays out.
- **Files, not a picture.** Research, flows, screens, copy, visual specs, components, mocks, and handoff notes are saved in your project.
- **Your real design system.** The skills look for your own tokens and components before proposing new ones.
- **An honest QA report.** It lists what was checked and names what was not tested.

## How to start

Ask for design work in your own words. For example: "Let people plan the week's dinners from recipes they've saved, and get a shopping list for the plan." The lead takes it from there. For a small job, name one specialist, such as pd-ux-writing for an error message or pd-ux-qa to review a screen.

## The 16 skills

- Lead and contract: pd-design-lead, pd-foundations
- Understand: pd-ux-research, pd-ux-architecture, pd-ux-flows
- Design: pd-ux-design, pd-ux-writing, pd-visual-design, pd-responsive
- System: pd-design-system, pd-design-system-ops
- Build and show: pd-mocks, pd-prototyping
- Check and deliver: pd-ux-qa, pd-handoff, pd-metrics

## Works with your tools

There are notes for Figma, Pencil, Penpot, Sketch, Framer, and plain code. A design tool is optional.

## Privacy

The plugin is text instructions. It has no server, no background processes, and no analytics of its own, so its author receives and keeps nothing.

The skills ask Claude to read and write files in your project. If you have already connected other services, the skills can also use them:

- **Design tools**, such as Figma or Penpot: read your design system and create or edit mocks.
- **Requirements trackers**, such as Linear, Jira, or GitHub Issues: read the request and link the handoff back to it.
- **Analytics**, such as Amplitude or PostHog: read event data for the metrics plan.

Research notes, briefs, and tracker items you share may contain names or other personal data. The research skill asks for consent and for de-identified storage. Read the full [Privacy policy](PRIVACY.md).

## Limits

The accessibility and compliance checks help you find problems early. They do not certify a product or replace testing with people.

## Help

- [Documentation and full example](https://github.com/JuanColoradoV/pd-design-team#readme)
- [Report a problem](https://github.com/JuanColoradoV/pd-design-team/issues)
- [Privacy](https://github.com/JuanColoradoV/pd-design-team/blob/claude-directory/PRIVACY.md)

Made by Juan Colorado. The full example, the videos, and the source are in the main branch of the project repository. MIT license.
