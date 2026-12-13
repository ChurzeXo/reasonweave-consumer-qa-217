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
git hook run pre-commit
printf '05-protect-main\n20-preflight\n30-orphan-guard\n' | diff - "$RUNNER_TEMP/gates"
test "$(git write-tree)" = "$(git rev-parse HEAD^{tree})"
