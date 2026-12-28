#!/bin/bash

# dhms:summary=Print the chat title for the exact session attached to a herdr agent
# dhms:group=herdr
# dhms:name=agent-toasts-session-title
# dhms:hidden=true

# Reads one `herdr agent list` agent object on stdin and prints its chat title.
# A missing identity/title is an error: never substitute another chat's name.

set -euo pipefail

die() {
  echo "session-title: $*" >&2
  exit 1
}

nonblank() {
  [[ -n ${1//[[:space:]]/} ]]
}

# Single quotes doubled for an SQL string literal; ids are untrusted text.
sql_quote() {
  printf "'%s'" "${1//\'/\'\'}"
}

# Read-only lookup; a missing database is not created.
database_title() {
  local db=$1 query=$2 id=$3
  [[ -f $db ]] || return 0
  sqlite3 -readonly -bail -cmd '.timeout 1000' "$db" "${query/\?/$(sql_quote "$id")}"
}

codex_id() {
  local kind value first_line session_id
  kind=$(jq -r '.kind // empty' <<<"$session")
  value=$(jq -r '.value // empty' <<<"$session")
  nonblank "$value" || die "Codex session identity is missing"
  if [[ $kind == id ]]; then
    printf '%s\n' "$value"
    return
  fi
  [[ $kind == path ]] || die "Unsupported Codex session identity kind"
  # Read metadata only, never conversation records or nearby sessions.
  value=${value/#\~/$HOME}
  first_line=$(head -c 65537 -- "$value" | head -n 1) || die "Cannot read Codex rollout"
  ((${#first_line} <= 65536)) || die "Codex session metadata exceeds the read limit"
  session_id=$(jq -r 'select(type == "object" and .type == "session_meta" and (.payload | type) == "object") | .payload.id // empty' <<<"$first_line" 2>/dev/null) ||
    die "Codex rollout metadata must be a JSON object"
  nonblank "$session_id" || die "Codex rollout does not begin with session metadata"
  # A UUID in the filename must agree with the authoritative metadata.
  if [[ ${value##*/} =~ [0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12} ]] &&
    [[ ${BASH_REMATCH[0],,} != "${session_id,,}" ]]; then
    die "Codex rollout filename and metadata disagree"
  fi
  printf '%s\n' "$session_id"
}

codex_title() {
  local session_id home index title path best="" best_n=-1 n
  session_id=$(codex_id)
  home=${CODEX_HOME:-$HOME/.codex}
  index=$home/session_index.jsonl
  if [[ -f $index ]]; then
    # The last entry for this id wins; malformed lines are skipped.
    title=$(jq -Rr --arg id "$session_id" \
      'fromjson? | select(type == "object" and .id == $id) | .thread_name // ""' \
      "$index" | tail -n 1)
    if nonblank "$title"; then
      printf '%s\n' "$title"
      return
    fi
  fi
  # Only the current schema file is authoritative; never use older copies.
  for path in "$home"/state_*.sqlite; do
    [[ -f $path && ${path##*/} =~ ^state_([0-9]+)\.sqlite$ ]] || continue
    n=$((10#${BASH_REMATCH[1]}))
    ((n > best_n)) && best_n=$n best=$path
  done
  [[ -n $best ]] || return 0
  database_title "$best" "SELECT name FROM threads WHERE id = ?" "$session_id" ||
    die "Codex session name unavailable"
}

# Hermes titles its terminal "<marker> <chat name> · <model> · <folder>", without
# the name while the chat has none. The reported session id is not used: another
# Hermes started from the same pane replaces it, so it can name the wrong chat.
hermes_title() {
  local rest name prefix db full
  rest=$terminal_title
  [[ $rest =~ ^(✓|⏳|⚠)\ (.+)$ ]] || die "Hermes has no chat title in the terminal title"
  rest=${BASH_REMATCH[2]}
  name=${rest% · *}
  [[ $name == *" · "* ]] || die "The Hermes chat has no name yet"
  name=${name% · *}

  # Names over 28 characters are cut. Use the full one if only one chat fits.
  if [[ $name == *… ]]; then
    prefix=$(sql_quote "${name%…}")
    db=${HERMES_HOME:-$HOME/.hermes}/state.db
    if [[ -f $db ]] && full=$(sqlite3 -readonly -bail -cmd '.timeout 1000' "$db" \
      "SELECT min(title) FROM sessions WHERE substr(title, 1, length($prefix)) = $prefix HAVING count(*) = 1" 2>/dev/null) &&
      nonblank "$full"; then
      name=$full
    fi
  fi
  printf '%s\n' "$name"
}

info=$(cat)
jq -e 'type == "object"' <<<"$info" >/dev/null 2>&1 || die "Agent information must be a JSON object"
agent=$(jq -r '.agent // empty' <<<"$info")
session=$(jq -c '.agent_session' <<<"$info")
if [[ $session != null ]]; then
  jq -e --arg a "$agent" 'type == "object" and .agent == $a' <<<"$session" >/dev/null ||
    die "Agent session identity does not match the agent"
fi
terminal_title=$(jq -r '.terminal_title_stripped // "" | strings' <<<"$info")

case $agent in
codex)
  [[ $session != null ]] || die "Codex requires an exact session identity"
  title=$(codex_title)
  ;;
opencode)
  session_value=$(jq -r 'if .kind == "id" then .value // "" | strings else "" end' <<<"$session" 2>/dev/null || true)
  if nonblank "$session_value"; then
    # OpenCode 2.x keeps sessions in session_v2; older builds use session.
    # Try both, then the explicit "OC | " terminal title.
    db=${XDG_DATA_HOME:-$HOME/.local/share}/opencode/opencode.db
    title=$(database_title "$db" "SELECT title FROM session_v2 WHERE id = ?" "$session_value" 2>/dev/null) || title=""
    if ! nonblank "${title:-}"; then
      title=$(database_title "$db" "SELECT title FROM session WHERE id = ?" "$session_value" 2>/dev/null) || title=""
    fi
    if ! nonblank "${title:-}" && [[ $terminal_title == "OC | "* ]]; then
      title=${terminal_title#"OC | "}
    fi
  elif [[ $terminal_title == "OC | "* ]]; then
    title=${terminal_title#"OC | "}
  else
    die "OpenCode has no exact session id or chat title"
  fi
  ;;
claude)
  # Claude Code writes its own chat title to the terminal title, behind a
  # status glyph ("✳ <title>" idle, "◑ <title>" working) that herdr strips.
  nonblank "$terminal_title" || die "Claude Code has no chat title in the terminal title"
  title=$terminal_title
  ;;
hermes)
  title=$(hermes_title)
  ;;
*) die "Unsupported agent: ${agent:-unknown}" ;;
esac

nonblank "${title:-}" || die "No nonblank title exists for the exact chat session"
printf '%s\n' "$title"
