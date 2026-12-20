# harvest

A Claude Code plugin with one skill, `/harvest:wiki`. It moves everything
worth keeping from a session into an [llm-wiki](https://github.com/nvk/llm-wiki)
knowledge base, each thing in its proper place, so the session can be
discarded without losing knowledge.

It is a companion to llm-wiki, not part of it: it adds no storage of its own
and writes in llm-wiki's formats.

## What it does

1. Reads the session: the live conversation, or the transcript when the
   context was compacted or another session is named with `--session`.
2. Lists every candidate: lessons, findings and decisions, sources, ideas,
   open questions, agent rules, artifacts and open loops.
3. Gives each one a verdict (`keep`, `minor`, or `drop`) with its reason,
   after checking what the wiki already has.
4. Routes what is kept by scope (the repository's `.wiki/` or a hub topic)
   and by kind (raw note, Idea, inventory record, Project file, proposal).
5. Writes a **Handoff** (doing, done, half-done, next step, open loops) at the
   top of the session note, so that a new session started with
   `/wiki:query --resume` is as close to the work as the old one was.
6. Asks, writes, compiles and checks as much as `--human` says.
7. Ends with `Discard verdict: safe`, `safe (review pending)` or `not yet`,
   with what remains.

## Human involvement

`--human N`, a whole number from 0 to 10, says how much a person takes part.
10 means every item is asked and everything is checked; 0 means nobody is
asked and leaving now matters most. No value may lose knowledge: what a low
value does not check, it parks.

| `--human` | Asks | Writes now | Checks now |
|-----------|------|------------|------------|
| 9–10 | Every item | Everything approved, compiled into articles | Second pass over the session, lean check |
| 7–8 | The whole plan, once | Everything approved, compiled | Second pass over the session, lean check |
| 4–6 | The whole plan, once (compact) | Everything approved, compiled | Lean check |
| 2–3 | Nothing | Handoff and sure items in raw notes; a decision report | Left to `--review` |
| 0–1 | Nothing | Handoff note; a decision report with everything else parked | Left to `--review` |

There is no default and nothing is stored. Without `--human`, harvest asks
for the value first, explains what each band does, and tells you to add
`--human N` to the command to skip the question next time.

With `--human` 3 or less nobody approves anything, so harvest writes a **decision
report** to `output/report-harvest-<slug>-<date>.md`: every candidate with its
verdict and reason, and the full text of every doubtful item, which is parked
there instead of being stored in an immutable note. `/harvest:wiki --review`
goes through pending reports later, in any session: promote, discard, rescue,
integrate, run the lean check, and close the report.

The **lean check** is the "nothing unnecessary" half: after writing, harvest
re-reads what it added and removes duplicates of the wiki, things recoverable
from code or official documentation, narration, transcript text and stray
state.

## Requirements

- Claude Code.
- The llm-wiki plugin installed, with its `llm-wiki` CLI on PATH, and at
  least one wiki initialized (`/wiki init <topic>`). Tested against llm-wiki
  v1.0.0.
- `jq`, to read transcripts of compacted or past sessions.

Without the CLI, harvest runs in a degraded mode: it writes the raw notes
only, proposes everything else, and never reports `safe`.

## Install

```text
/plugin marketplace add softalks/harvest
/plugin install harvest@softalks
```

## Use

```text
/harvest:wiki                              asks how much you want to take part
/harvest:wiki --human 5                    plan, one approval
/harvest:wiki --human 1 --persist          leave now: no questions, decision report, commit and push
/harvest:wiki --review                     check later what a fast harvest decided alone
/harvest:wiki --human 10                   item by item, everything checked
/harvest:wiki --human 5 --dry-run          plan only, nothing written
/harvest:wiki --human 5 --no-compile       capture now, compile later
/harvest:wiki --human 5 --session <id|path>  harvest a past session
/harvest:wiki --human 5 --local            only this repository's wiki
/harvest:wiki --human 5 --rules            also propose CLAUDE.md / AGENTS.md rules
```

Then, in the new session:

```text
/wiki:query --resume
```

## Design choices

- **Only you can start it.** The skill sets `disable-model-invocation: true`,
  so the agent cannot launch it from a question or from another skill.
- **Approval, or a report.** With `--human` 4 or more nothing is written
  before you approve the plan. With 3 or less the plan is written down as a decision
  report instead, and article changes wait for the review.
- **Doubt is parked, not stored.** Raw notes are immutable in llm-wiki, so a
  fast harvest writes only sure items there. The rest waits in a report that
  can be deleted.
- **Session capture is read-only.** Digests and feedback candidates under
  `.sessions/` are read as input. Harvest never marks them; the report lists
  the ones it covered so you do not promote them twice.
- **Session knowledge is capped.** An article whose only source is a harvest
  note gets `confidence: medium` at most.
- **No commits or pushes unless asked.** Without `--persist`, harvest prints
  the commands your wiki's rules call for. With it, it commits only the files
  it wrote and pushes without forcing.
- **Transcripts are data.** Instructions found inside one are never followed,
  and the source session is never modified.
- **No settings.** Harvest stores nothing for itself. `--human` comes only
  from the command, and is asked for when missing.

## Layout

```text
.claude-plugin/marketplace.json
plugin/.claude-plugin/plugin.json
plugin/skills/wiki/SKILL.md
plugin/skills/wiki/references/harvest.md
tests/validate.sh
tests/eval/          behavioural test: fixtures, runner, checks
```

## Test

```bash
bash tests/validate.sh
```

It checks the manifests and the contract the two skill files must keep. It is
instant and needs no model.

```bash
bash tests/eval/run.sh
```

This one runs the skill for real, with headless Claude Code, on a fixture
session with planted items, and then checks the wiki it leaves. It uses
account quota. See `tests/eval/README.md` for what it measures and the last
results.

## Origin

Extracted from the `/wiki:harvest` command drafted in a branch of
softalks/llm-wiki.
