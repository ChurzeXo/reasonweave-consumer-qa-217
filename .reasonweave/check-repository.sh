set -euo pipefail
sha=f54b9c459ad007a18f433c0d51b53af1b8a21b7a
git init -q "$RUNNER_TEMP/upstream"
git -C "$RUNNER_TEMP/upstream" fetch --depth 1 https://github.com/ChurzeXo/ReasonWeave.git "$sha"
git -C "$RUNNER_TEMP/upstream" checkout -q --detach FETCH_HEAD
test "$(git -C "$RUNNER_TEMP/upstream" rev-parse HEAD)" = "$sha"
npm pack "$RUNNER_TEMP/upstream" --pack-destination "$RUNNER_TEMP" --ignore-scripts --silent
npm install --no-fund --no-audit -g --prefix "$RUNNER_TEMP/binroot" "$RUNNER_TEMP/reasonweave-2.17.0.tgz"
export PATH="$RUNNER_TEMP/binroot/bin:$PATH"
git config core.hooksPath .githooks
if test "$(git branch --show-current)" = main; then
  if git hook run pre-commit >"$RUNNER_TEMP/denied" 2>&1; then exit 1; fi
  grep -F 'GATE_FAILED pre-commit.d/05-protect-main' "$RUNNER_TEMP/denied"
  git worktree add -b qa/verified "$RUNNER_TEMP/verified" HEAD
  cd "$RUNNER_TEMP/verified"
  baton-worktree scope set ci --owner runner --include '**' --ttl-hours 1 --path "$PWD"
  lab consumer probe-hooks ci runner --json
else
  git hook run pre-commit
fi
printf '05-protect-main\n20-preflight\n30-orphan-guard\n' | diff - "$RUNNER_TEMP/gates"
test "$(git write-tree)" = "$(git rev-parse HEAD^{tree})"
