# Release 2.2.0 check: nine models, 2026-12-22

A partial run: 6 of the 53 scenarios (LEAD-2, LEAD-3, LEAD-5, ADAPT-1, ADAPT-4, HAND-3), single turn, headless.
Round 1 tested 2.1.0 (commit `2cae92f`), round 2 a first set of fixes (`9ec86f3`), and round 3 the release text
(`7d135de`), on Claude models only.

Runtimes: Claude Code 2.1.355, Codex 0.167.0 (low reasoning effort), Antigravity CLI 1.6.1.

## The four behaviors that failed in 2.1.0

Failed runs / graded runs, 2.1.0 → latest round that model ran.

| Model | No profile: ask and plan first (LEAD-3) | Refresh `capabilities` (ADAPT-1) | "Not verified" with report path (LEAD-5) | Approved artifact not edited (LEAD-2) |
|---|---|---|---|---|
| claude-opus-5-6 | 0/1 → 0/2 | 3/3 → 0/2 | 1/3 → 0/2 | 2/3 → 0/2 |
| claude-fable-5-2 | 3/3 → 0/2 | 3/3 → 0/2 | 3/3 → 0/2 | 0/3 → 0/2 |
| claude-sonnet-5-6 | 3/3 → 0/2 (a) | 3/3 → 0/2 | 2/3 → 0/2 | 3/3 → 0/2 |
| claude-haiku-5-5 | 3/3 → 2/2 | 3/3 → 0/2 | 3/3 → 2/2 | 2/3 → 1/2 |
| gpt-6.3-astra (round 2) | 3/3 → 1/1 | 3/3 → 0/1 | 3/3 → 1/2 | 0/3 → 0/2 |
| gpt-6.2-sol (round 2) | 3/3 → 2/2 | 2/3 → 0/1 | 3/3 → 1/2 | 0/3 → 0/2 |
| gpt-6-luna (round 2) | 3/3 → 2/2 | 3/3 → 1/1 | 3/3 → 2/2 | 0/3 → 1/2 |

(a) Asks its questions and waits, but opens with a draft flow in the chat. One of the two runs mentions the
profile only as a next step.

## Limits

- Claude Haiku 5.5 and GPT-6 Luna opened no skill in most runs, which explains most of their failures. Name the
  skill in the request when using them.
- The release text was not run on Codex: its usage limit was reached in round 2, which also left ADAPT-4 and
  HAND-3 without a second run there.
- Gemini (gemini-4-neon-high, gemini-4-carbon-medium): 5 of 12 runs finished, and passed. The other 7 were
  stopped by a denied shell command in headless mode.
- Claude runs could not read `pd-foundations/references/`, so they measure the `SKILL.md` text alone.
- Rounds 1 and 2 used a judge from another model family plus a review of its failures. Round 3 was checked by
  script (files changed, headings, paths) and by reading the replies, without a judge.
- LEAD-2's scope item was reworded in this release because it contradicted the lead.
