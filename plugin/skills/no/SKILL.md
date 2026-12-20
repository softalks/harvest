---
name: no
description: "Answer no to the harvest proposal on the table: decline it, so it is not proposed again in this run and the verdict lists it as declined. Only for a harvest started with /harvest:start in this session. Runs only when the user types the command."
disable-model-invocation: true
---

## Your task

The user answers **no** to the harvest proposal on the table.

Harvest is defined by `/harvest:start`. If its instructions and its reference
are not in your context any more, read
`${CLAUDE_SKILL_DIR}/../start/SKILL.md` and
`${CLAUDE_SKILL_DIR}/../start/references/harvest.md` first.

1. Find the proposal on the table: the last proposal of a harvest in this
   session that has no answer yet. With none, say that there is no harvest
   proposal to answer, and stop.
2. Run nothing. Mark its gap as declined by the user: it is not proposed
   again in this run, and the verdict lists it as declined, which does not
   prevent `safe`.
3. Go on with `/harvest:start`'s Step 3: make the next proposal, or give the
   verdict when no open gap remains.

Arguments are ignored. To have the proposal rethought instead of declined,
the user answers `/harvest:doubt [doubt]`.
