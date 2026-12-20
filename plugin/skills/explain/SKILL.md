---
name: explain
description: "Set how much harvest justifies its proposals (0 to 10), and explain the proposal on the table again at the new level. Without arguments, show the level in force and what each value means. Runs only when the user types the command."
argument-hint: "[<0-10> | --more | --less]"
disable-model-invocation: true
---

## Your task

Set or show the **explain level**: how much harvest justifies its proposals.
Here harvest explains itself; `/harvest:doubt` is for the user to explain
themselves.

Arguments: $ARGUMENTS

The levels are defined in the "Explain Levels" section of
`${CLAUDE_SKILL_DIR}/../start/references/harvest.md`. Read it if it is not in
your context.

The level in force is the last one set in this session (by `/harvest:start
--explain N` or by this command), else 5. It is not stored anywhere.

- **No arguments:** show the level in force, where it comes from (set in this
  session, or the default 5), and what each value means, from the reference's
  table. Change nothing.
- **`N`**, a whole number from 0 to 10: set it.
- **`--more`** / **`--less`**: raise or lower it by one. At 10 or at 0, say
  that it is already at the limit and change nothing.
- **Anything else:** say that it is not a valid value, show the level in
  force, and change nothing.

After setting a new level, if a harvest proposal in this session is on the
table without an answer, state it again at the new level and ask the same
question. With no proposal on the table, only confirm the new level.
