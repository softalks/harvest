# harvest

## Version

- Any change under `plugin/` needs a new version, the same in
  `plugin/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
- The user decides the number. Propose one, say why, and wait for the answer
  before changing it or opening the pull request.
- Third number: rules or wording, same commands. Second: commands, options or
  how they are used. First: only when the user says so.
- `bash tests/validate.sh` fails if `plugin/` changed and the version did not.
  It does not judge the number.
