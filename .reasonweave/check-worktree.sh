set -euo pipefail
test "$(git rev-parse HEAD)" = "$GITHUB_SHA"
test "$(git write-tree)" = "$(git rev-parse HEAD^{tree})"
