#!/bin/sh
# Writes the status SSHFiler shows in its tab. Usage: sshfiler-status.sh TEXT [COLOR]
# Without TEXT, removes the status. For Codex, run it with SSHFILER_AGENT=codex.
agent="${SSHFILER_AGENT:-claude}"
# The hook passes JSON on stdin: the session's id and, for Codex, its folder.
input=""
[ -t 0 ] || input=$(cat)
field() { printf '%s' "$input" | grep -o "\"$1\" *: *\"[^\"]*\"" | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/'; }
session=$(field session_id)
if [ "$agent" = claude ]; then
  cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
else
  cwd=$(field cwd)
  cwd="${cwd:-$PWD}"
fi
dir="$HOME/.$agent/sshfiler-status"
# One file per session, so several sessions in one folder do not overwrite each other.
shared="$dir/$(printf '%s' "$cwd" | tr '/' '_').json"
file="$shared"
[ -z "$session" ] || file="$dir/$(printf '%s' "$session" | tr -c 'A-Za-z0-9._-' '_').json"
mkdir -p "$dir" 2>/dev/null
if [ -z "$1" ]; then
  rm -f "$file"
else
  printf '{"cwd":"%s","session":"%s","text":"%s","color":"%s","agent":"%s"}\n' \
    "$cwd" "$session" "$1" "${2:-gray}" "$agent" > "$file" 2>/dev/null
fi
# The per-folder file of the older script, and files of sessions that never ended.
[ "$file" = "$shared" ] || rm -f "$shared"
find "$dir" -name '*.json' -mtime +7 -exec rm -f {} + 2>/dev/null
exit 0
