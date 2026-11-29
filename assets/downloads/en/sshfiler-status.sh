#!/bin/sh
# Writes the status SSHFiler shows in its tab. Usage: sshfiler-status.sh TEXT [COLOR]
# Without TEXT, removes the status. For Codex, run it with SSHFILER_AGENT=codex.
agent="${SSHFILER_AGENT:-claude}"
if [ "$agent" = claude ]; then
  cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
else
  # Codex passes the session's folder as "cwd" in the JSON on stdin.
  [ -t 0 ] || cwd=$(grep -o '"cwd" *: *"[^"]*"' | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/')
  cwd="${cwd:-$PWD}"
fi
dir="$HOME/.$agent/sshfiler-status"
name=$(printf '%s' "$cwd" | tr '/' '_')
mkdir -p "$dir" 2>/dev/null
if [ -z "$1" ]; then
  rm -f "$dir/$name.json"
else
  printf '{"cwd":"%s","text":"%s","color":"%s","agent":"%s"}\n' \
    "$cwd" "$1" "${2:-gray}" "$agent" > "$dir/$name.json" 2>/dev/null
fi
exit 0
