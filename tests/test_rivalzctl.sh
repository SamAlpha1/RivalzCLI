#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin"

cat >"$TMP/bin/node" <<'SH'
#!/usr/bin/env bash
if [[ "${1:-}" == "-p" ]]; then
  printf '%s\n' "${FAKE_NODE_VERSION:-20.0.0}" | cut -d. -f1
else
  printf '%s\n' "${FAKE_NODE_VERSION:-20.0.0}"
fi
SH
cat >"$TMP/bin/npm" <<'SH'
#!/usr/bin/env bash
if [[ "${1:-}" == "--version" ]]; then
  echo "10.0.0"
  exit 0
fi
exit "${FAKE_NPM_INSTALL_STATUS:-0}"
SH
cat >"$TMP/bin/sudo" <<'SH'
#!/usr/bin/env bash
exec "$@"
SH
chmod +x "$TMP/bin/"*

export PATH="$TMP/bin:$PATH"

# Unsupported Node versions must fail before sudo/npm install is invoked.
set +e
FAKE_NODE_VERSION=18.19.0 bash "$ROOT/rivalzctl.sh" install >"$TMP/old-node.out" 2>&1
status=$?
set -e
test "$status" -eq 2
grep -q "Node.js 20+" "$TMP/old-node.out"

# A failed npm install must remain a failure and must not print a success claim.
set +e
FAKE_NODE_VERSION=20.0.0 FAKE_NPM_INSTALL_STATUS=7 bash "$ROOT/rivalzctl.sh" install >"$TMP/npm-fail.out" 2>&1
status=$?
set -e
test "$status" -ne 0
if grep -q "Rivalz CLI installed" "$TMP/npm-fail.out"; then
  echo "install reported success after npm failed" >&2
  exit 1
fi

# A successful install reports success only after npm exits successfully.
FAKE_NODE_VERSION=20.0.0 FAKE_NPM_INSTALL_STATUS=0 bash "$ROOT/rivalzctl.sh" install >"$TMP/success.out" 2>&1
grep -q "Rivalz CLI installed" "$TMP/success.out"

echo "RivalzCLI shell tests passed."
