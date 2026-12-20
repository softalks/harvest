---
name: doubt
description: "Answer the harvest proposal on the table with a doubt: neither yes nor no. Without text, harvest asks what the doubt is; with text, it rethinks the proposal with it. Either way it asks again and runs nothing. Runs only when the user types the command."
argument-hint: "[doubt]"
disable-model-invocation: true
---

## Your task

The user answers the harvest proposal on the table with a **doubt**. Here the
user explains themselves; `/harvest:explain` is for harvest to explain itself.

Arguments: $ARGUMENTS

Harvest is defined by `/harvest:start`. If its instructions and its reference
are not in your context any more, read
`${CLAUDE_SKILL_DIR}/../start/SKILL.md` and
`${CLAUDE_SKILL_DIR}/../start/references/harvest.md` first.

1. Find the proposal on the table: the last proposal of a harvest in this
   session that has no answer yet. With none, say that there is no harvest
   proposal to answer, and stop.
2. **Without text:** ask the user one explicit question about their doubt,
   naming the proposal: whether the gap is real, whether the destination is
   right, or whether the action is the right one. Then wait. Their next
   message, in free text, is the doubt.
3. **With the doubt** (the text given, or the answer to that question):
   rethink the proposal as the reference's "Proposals" says. State it again
   in full, at the explain level in force, with a new explicit question. The
   rethought proposal may be a different action, or the conclusion that the
   gap is not real; then the question asks whether to treat it as closed.

Run nothing. Only `/harvest:yes` runs a proposal.
