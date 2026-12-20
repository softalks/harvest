---
name: yes
description: "Answer yes to the harvest proposal on the table: run it, or confirm an action only the user could take. Only for a harvest started with /harvest:start in this session. Runs only when the user types the command."
disable-model-invocation: true
---

## Your task

The user answers **yes** to the harvest proposal on the table.

Harvest is defined by `/harvest:start`. If its instructions and its reference
are not in your context any more, read
`${CLAUDE_SKILL_DIR}/../start/SKILL.md` and
`${CLAUDE_SKILL_DIR}/../start/references/harvest.md` first.

1. Find the proposal on the table: the last proposal of a harvest in this
   session, as last stated (after any rethinking), that has no answer yet.
   With none, say that there is no harvest proposal to answer, and stop.
2. If it is an action, run exactly that action, as the reference's "Running A
   Proposal" says: say which command runs and that its own questions are
   answered in free text, never with `/harvest:*`; never answer them for the
   user; say when harvest resumes.
3. If it is an action only the user can take (merge a pull request, commit
   their code), check that it was done (git, or the pull request's state).
   If it was not, say what you found and ask the same question again.
4. Check that the gap is closed, then go on with `/harvest:start`'s Step 3:
   make the next proposal, or give the verdict when no open gap remains.

Arguments are ignored: `/harvest:yes` approves the proposal exactly as it
stands. To change it, the user answers `/harvest:doubt <doubt>`.
