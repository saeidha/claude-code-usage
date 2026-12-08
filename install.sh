#!/usr/bin/env bash
# claude-usage installer. Downloads the script, shows its version, installs it.
#
#   curl -fsSL https://raw.githubusercontent.com/saeidha/claude-code-usage/main/install.sh | bash
#
# Options (environment variables):
#   CLAUDE_USAGE_BIN   install directory (default: $HOME/.local/bin)
#   CLAUDE_USAGE_URL   download URL of the claude-usage script (default: main branch on GitHub)
set -euo pipefail

URL="${CLAUDE_USAGE_URL:-https://raw.githubusercontent.com/saeidha/claude-code-usage/main/claude-usage}"
BIN_DIR="${CLAUDE_USAGE_BIN:-$HOME/.local/bin}"
DEST="$BIN_DIR/claude-usage"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  # ORG is the Claude orange (#D97757), the same color as the README badges.
  BOLD=$'\033[1m'; ORG=$'\033[38;2;217;119;87m'; RED=$'\033[31m'; DIM=$'\033[2m'; RST=$'\033[0m'
else
  BOLD=""; ORG=""; RED=""; DIM=""; RST=""
fi

step() { printf '%s==>%s %s\n' "$ORG" "$RST" "$*"; }
die()  { printf '%serror:%s %s\n' "$RED" "$RST" "$*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || die "curl is required"
[ "$(uname -s)" = "Darwin" ] || [ "$(uname -s)" = "Linux" ] || die "macOS or Linux only"

TMP="$(mktemp "${TMPDIR:-/tmp}/claude-usage.XXXXXX")" || die "mktemp failed"
trap 'rm -f "$TMP"' EXIT

step "Downloading claude-usage"
curl -fL --progress-bar "$URL" -o "$TMP" || die "download failed: $URL"

# Sanity check: must be our script, not an HTML error page.
head -1 "$TMP" | grep -q '^#!/usr/bin/env bash' || die "downloaded file is not claude-usage"
VERSION="$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "$TMP" | head -1)"
[ -n "$VERSION" ] || die "could not read version from download"

OLD=""
if [ -x "$DEST" ]; then
  OLD="$("$DEST" version 2>/dev/null | awk '{print $2}' || true)"
fi

if [ -n "$OLD" ]; then
  step "Updating claude-usage $OLD -> $VERSION"
else
  step "Installing claude-usage $VERSION"
fi

mkdir -p "$BIN_DIR" || die "cannot create $BIN_DIR"
cp "$TMP" "$DEST" && chmod 755 "$DEST" || die "cannot write $DEST"

INSTALLED="$("$DEST" version 2>/dev/null || true)"
printf '%s✓%s %s installed at %s\n' "$ORG" "$RST" "${INSTALLED:-claude-usage $VERSION}" "$DEST"

for dep in python3 awk tput; do
  command -v "$dep" >/dev/null 2>&1 || printf '%swarning:%s %s not found (claude-usage needs it)\n' "$RED" "$RST" "$dep"
done
command -v jq >/dev/null 2>&1 || printf '%snote:%s jq not found (only needed for install-snapshot: brew install jq)\n' "$DIM" "$RST"

case ":$PATH:" in
  *":$BIN_DIR:"*)
    printf '\nRun: %sclaude-usage%s\n' "$BOLD" "$RST" ;;
  *)
    printf '\n%s%s is not in PATH.%s Add it, then open a new terminal:\n' "$BOLD" "$BIN_DIR" "$RST"
    printf '  echo '\''export PATH="%s:$PATH"'\'' >> ~/.zshrc   # or ~/.bashrc / ~/.bash_profile\n' "$BIN_DIR" ;;
esac
