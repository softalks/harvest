---
name: start
description: "Close the current session so it can be discarded: find anything that would be lost, choose the command that owns each gap (an llm-wiki command, git, or the user), propose one action at a time with an explicit question, run it only on /harvest:yes, and end with a discard verdict. Writes no wiki content of its own. Runs only when the user types the command."
argument-hint: "[--explain <0-10>]"
disable-model-invocation: true
allowed-tools: Read, Glob, Grep, Bash(ls:*), Bash(date:*), Bash(jq:*), Bash(command -v llm-wiki), Bash(git status:*), Bash(git rev-parse:*), Bash(git log:*), Bash(git remote -v), Bash(git -C * status*), Bash(git -C * rev-parse*), Bash(git -C * log*), Bash(git -C * remote -v), Bash(llm-wiki lint:*)
---

## Your task

Harvest the current session: find what would be lost if it were discarded
now, and save it one approved action at a time, so that the session can be
discarded and a new one can continue with only the wiki and the repositories.

Arguments: $ARGUMENTS

Before anything else, read `${CLAUDE_SKILL_DIR}/references/harvest.md` in
full: the commands, the gaps, how proposals are made and run, the explain
levels, and the verdict. If it cannot be read, say so and stop.

Harvest writes no wiki content of its own: every write is made by the command
that owns it, or by git, and only after the user answers `/harvest:yes`.

Run shell commands one per call, without pipes or chains, so the pre-approved
ones match. Send independent reads together in one turn.

### Explain level

`--explain N` (a whole number from 0 to 10) sets the level for this run and
becomes the last level set in the session. Without it, use the last level set
in this session, else 5. An invalid value is reported and ignored. Say the
level in force when you make the first proposal.

### Find the wiki plugin

Harvest proposes llm-wiki's commands, so it needs llm-wiki
([nvk/llm-wiki](https://github.com/nvk/llm-wiki), tested against v1.0.0).
Run `command -v llm-wiki`. The plugin root is two levels above the path it
prints; read the `description` in the frontmatter of each `commands/*.md`
there: they decide which command owns each gap. With no CLI and no wiki, stop: "Install the
llm-wiki plugin and run `/wiki init <topic>` first." With no CLI but a wiki,
go on, skip lint, and end `Discard verdict: not yet`.

### Resolve the destinations

Do NOT search the filesystem to find wikis; open known files (`wikis.json`,
`_index.md`, `config.md`, `log.md`) instead of listing directories:

1. **HUB**: read `$HOME/.config/llm-wiki/config.json` (with the file-reading
   tool); prefer `hub_path` (expand a leading `~` only), `resolved_path` as
   legacy fallback; with no config, try `$HOME/wiki/_index.md`. The hub exists
   when its `wikis.json` can be read. A path that does not exist means there
   is no hub; a hub that exists but cannot be read is an error to report.
2. **Local wikis**: `.wiki/` in CWD, plus `.wiki/` at the root of each
   repository the session worked in.
3. With neither, stop: "No wiki found. Run `/wiki init <topic>` first."
4. For every wiki read `_index.md`, `config.md`, and the rule files at its
   root or about it: `README.md`, `CLAUDE.md`, `AGENTS.md` (for a local wiki,
   also the repository's agent instructions). Those rules outrank this skill's
   defaults, including how changes are reviewed and saved.

Current session id, when the harness provides it: `${CLAUDE_SESSION_ID}`.

## Step 1: Read The Session

Read the whole current session (reference: "Source Session"). If the context
was compacted, read the earlier turns back from the transcript; with `jq`,
this prints the conversation text alone:

```bash
jq -r 'select(.type=="user" or .type=="assistant") | .message.content | if type=="string" then . else (map(select(.type=="text").text) | join("\n")) end | select(length>0)' <file>
```

Then open the tool calls and results around errors, decisions, and sources.

## Step 2: Find The Gaps

Look for anything that exists only in this session or this container and
would be lost (reference: "Gaps"). Its examples are not a boundary. Ignore
what a previous `/wiki:ll` reported as lessons. For each candidate, check the
wikis and git before counting it, and find its owner from the commands'
descriptions. Keep the list to yourself: it is not shown as a list.

With no gaps, go to Step 4.

## Step 3: Propose, One At A Time

Take the most important open gap (reference: "Proposals") and make one
proposal: one action, its destination, the justification at the explain
level, and one explicit question that stands alone. Then stop and wait.

The answer decides what follows:

- `/harvest:yes`: run the proposal (reference: "Running A Proposal"), check
  that the gap closed, and make the next proposal.
- `/harvest:no`: the gap is declined; make the next proposal.
- `/harvest:doubt`: rethink the proposal (see that command) and ask again.
- `/harvest:explain`: explain the same proposal at the new level and ask the
  same question again.
- Anything else: conversation. Answer it and ask the same question again.
  Never run anything on free text.

When no open gap remains, go to Step 4.

## Step 4: Verdict

Run `llm-wiki lint <wiki-root> --fail-on critical` for each wiki the run's
commands wrote to (the exit code is the result). List the gaps closed, with
the paths or references written, the gaps declined, and the raw sources
written that are not compiled yet, with their `/wiki:compile` command. Give
the line that starts the next session, `/wiki:query --resume`. End with the
verdict from the reference: `Discard verdict: safe`, or `Discard verdict: not yet`
followed by exactly what remains. Never discard, archive, or clear the
session yourself.

## Examples

```bash
# Start at the level in force (5 unless set earlier in the session)
/harvest:start

# Start with short justifications
/harvest:start --explain 2

# Answer the proposal on the table
/harvest:yes
/harvest:no
/harvest:doubt
/harvest:doubt the decision is already in the README

# Change how much harvest explains, or see the level and its meaning
/harvest:explain 8
/harvest:explain --less
/harvest:explain
```
