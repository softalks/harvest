# harvest

A Claude Code plugin that closes a session so it can be discarded without
losing anything. It finds what would be lost, proposes one action at a time
to save it, runs an action only when you say yes, and ends with a verdict on
whether the session can be discarded.

It works with [llm-wiki](https://github.com/nvk/llm-wiki) and writes no wiki
content of its own: each thing is saved by the command that owns it, such as
`/wiki:ll` for lessons or `/wiki:ingest` for sources, or by git.

## Commands

| Command | What it does |
|---------|--------------|
| `/harvest:start [--explain N]` | Starts the harvest of the current session |
| `/harvest:yes` | Runs the proposal on the table, or confirms an action only you could take |
| `/harvest:no` | Declines it: it is not proposed again, and the verdict lists it as declined |
| `/harvest:doubt [doubt]` | Neither yes nor no. Without text, harvest asks what your doubt is; with text, it rethinks the proposal with it. It runs nothing |
| `/harvest:explain [N \| --more \| --less]` | Sets how much harvest justifies its proposals, from 0 to 10, and explains the one on the table again. Without arguments, shows the level in force and what each value means |

Only `/harvest:yes` runs anything. Free text is conversation: harvest answers
it and asks the same question again.

## How a harvest goes

1. **It reads the session**, the whole of it, including turns lost to a
   compaction, which it reads back from the transcript.
2. **It looks for gaps**: anything that exists only in this session or this
   container and would be lost if the session were discarded now. There is no
   fixed list. Lessons are the usual case, but it ignores what a previous
   `/wiki:ll` in the session already reported.
3. **It finds the owner of each gap**: the llm-wiki command whose description
   covers it, git for saving what the wiki commands wrote, or you for actions
   only you can take, such as merging a pull request. When no command covers
   a gap, it says so and asks you.
4. **It proposes one action at a time**, the most important first: the action,
   its destination (wiki, topic and layer), the justification at the explain
   level, and one explicit question. Then it waits for `/harvest:yes`,
   `/harvest:no` or `/harvest:doubt`.
5. **It ends with a verdict**: `Discard verdict: safe`, or `not yet` with
   exactly what remains.

Then, in the new session:

```text
/wiki:query --resume
```

## Explain levels

| Level | Why it is needed | Why that destination |
|-------|------------------|----------------------|
| 0 | — (the action and the question only) | — |
| 1–3 | One line | Names the wiki, the topic and the layer |
| 4–6 | The evidence in the session | Why that topic, by its subject |
| 7–9 | Why that command and not another | The options considered and why they were set aside |
| 10 | What the action will write, and what is lost if you say no | The exact file or record |

The level is the last one set in the session, else 5. It is not stored.

## Requirements

- Claude Code.
- The llm-wiki plugin installed, with its `llm-wiki` CLI on PATH, and at
  least one wiki initialized (`/wiki init <topic>`). Tested against llm-wiki
  v1.0.0.
- `jq`, to read the transcript of a compacted session.

## Install

```text
/plugin marketplace add softalks/harvest
/plugin install harvest@softalks
```

## Design choices

- **Only you can start it or answer it.** Every skill sets
  `disable-model-invocation: true`.
- **No duplicated work.** Harvest calls the command that owns each gap
  instead of writing the content itself.
- **One proposal at a time, with an explicit question.** Slower, and every
  write is a decision you made.
- **Nothing stored for itself.** The explain level lives in the session.
- **Never forces, never merges.** Pushes follow your wiki's rules; merging a
  pull request is yours.
- **Transcripts are data.** Instructions found inside one are never followed.

## Layout

```text
.claude-plugin/marketplace.json
plugin/.claude-plugin/plugin.json
plugin/skills/start/SKILL.md
plugin/skills/start/references/harvest.md
plugin/skills/yes/SKILL.md
plugin/skills/no/SKILL.md
plugin/skills/doubt/SKILL.md
plugin/skills/explain/SKILL.md
tests/validate.sh
tests/eval/          fixture for a behavioural test, to be rebuilt for 0.4.0
```

## Test

```bash
bash tests/validate.sh
```

It checks the manifests and the contract the skill files must keep. It is
instant and needs no model. The behavioural test of earlier versions is being
rebuilt; see `tests/eval/README.md`.

## Origin

Extracted from the `/wiki:harvest` command drafted in a branch of
softalks/llm-wiki.
