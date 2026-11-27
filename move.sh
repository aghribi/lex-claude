#!/usr/bin/env bash
# Move live Claude Code sessions to another account, in their own cmux
# surfaces, so work survives one account hitting its usage limit.
# Ported from MagicLex/lex-claude move.sh, without its team mode.
#
#   move.sh --to <alias> [--dry-run] [--message TEXT] [<session-id>...]
#   move.sh --restart [--dry-run] [--message TEXT] [<session-id>...]
#
# Accounts (ag account): main is ~/.claude, <alias> is ~/.claude-<alias>,
# a directory or a symlink to one (the alias of main). Directories are compared
# resolved. Sources are every other account. --restart resumes each session on
# its own account instead, in place, so a fresh process loads changed hooks,
# config and environment. It restarts only idle sessions (the session file's
# status) and skips a busy one; a session named by id may also read "shell"
# (its turn ended, a background shell of its own runs). --message replaces the
# kickoff prompt the resumed session gets.
#
# LEX_MOVE_SELF=1 (set by `ag switch`, which runs this detached): the calling
# session may move itself; it is stopped once idle, so its turn can end.
#
# Per session: link its transcript into the target account's projects dir
# (a no-op when the accounts share projects/), stop the old process (its shell
# stays), then type the resume command into the same surface. Without ids,
# every live session of every other account moves. Sessions with no cmux
# surface, open in two surfaces, or sharing a surface with another session are
# left running and get a printed resume line.
#
# Background agents, shells and monitors die with the old process; the kickoff
# prompt tells the resumed session to relaunch what it still needs.
set -euo pipefail

MAIN_DIR="$HOME/.claude"
SELF_MOVE="${LEX_MOVE_SELF:-0}"
KICK="Moved to the other Claude account: the previous one hit its usage limit. Background agents, shells and monitors from before the move did not survive. Check which ones are still needed, relaunch them, then carry on with the work."

die() { echo "move: $*" >&2; exit 1; }

to="" dry=0 restart=0 msg="" ids=()
while [ $# -gt 0 ]; do
  case "$1" in
    --to) to="${2:-}"; shift 2 ;;
    --restart) restart=1; shift ;;
    --message) msg="${2:-}"; [ -n "$msg" ] || die "--message needs text"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    -*) die "unknown flag $1" ;;
    *) ids+=("$(printf '%s' "$1" | tr 'a-z' 'A-Z')"); shift ;;
  esac
done
real() { (cd -P "$1" 2>/dev/null && pwd); }
MAIN_REAL=$(real "$MAIN_DIR")
acct_dir() { case "$1" in main) echo "$MAIN_DIR" ;; *) echo "$HOME/.claude-$1" ;; esac; }
# Unset, not set to ~/.claude: credentials are keyed on the config dir, so an
# explicit default path would not find the main login.
launch_for() { if [ "$1" = "$MAIN_REAL" ]; then echo "env -u CLAUDE_CONFIG_DIR lex-claude claude"; else echo "CLAUDE_CONFIG_DIR=$1 lex-claude claude"; fi; }
if [ "$restart" = 1 ]; then
  [ -z "$to" ] || die "--restart keeps each session on its own account: no --to"
  dst=""
  KICK="Restarted in place so a fresh process loads the changed hooks and environment. Background agents, shells and monitors from before did not survive: relaunch what is still needed, then carry on."
else
  [ -n "$to" ] || die "usage: move.sh --to <alias> | --restart [--dry-run] [--message TEXT] [<session-id>...]"
  dst=$(real "$(acct_dir "$to")") || true
  [ -n "$dst" ] || die "no account '$to'; add it with: ag account add $to"
  [ "$SELF_MOVE" = 1 ] && KICK="Switched to account $to on the user's request (/switch). Background agents, shells and monitors from before the switch did not survive. Check which ones are still needed, relaunch them, then carry on with the work."
fi
[ -z "$msg" ] || KICK=$msg
command -v jq >/dev/null || die "jq missing"
command -v cmux >/dev/null || die "cmux missing: no surface to resume in"

slug() { printf '%s' "$1" | sed 's#[^A-Za-z0-9]#-#g'; }

# This script's own ancestors: never stop the session that runs the move,
# unless it asked to move itself.
self=" "; p=$$
if [ "$SELF_MOVE" != 1 ]; then
  while [ "${p:-0}" -gt 1 ]; do self="$self$p "; p=$(ps -o ppid= -p "$p" | tr -d ' '); done
fi

# pid -> surface ref, from cmux's process table. JSON, not --format tsv:
# cmux 0.65.1 TSV drops the process rows.
surfaces=$(cmux --json top --all --processes 2>/dev/null | jq -r '.. | objects
  | select((.ref? // "") | startswith("surface:")) | .ref as $s
  | .processes[]? | .. | objects | select(.kind? == "process") | "\(.pid) \($s)"')

trusted() {  # trusted <config-dir> <cwd>: the cwd or a parent accepted the trust dialog
  local json="$1/.claude.json"; [ "$1" = "$MAIN_REAL" ] && json="$HOME/.claude.json"
  [ -f "$json" ] || return 1
  jq -e --arg d "$2" '[.projects // {} | to_entries[] | select(.value.hasTrustDialogAccepted == true)
    | .key as $k | select($d == $k or ($d | startswith($k + "/")))] | length > 0' "$json" >/dev/null 2>&1
}

accts=()   # every account, resolved, once
for d in "$MAIN_DIR" "$HOME"/.claude-*; do
  r=$(real "$d") || continue
  [ -d "$r/sessions" ] || continue
  case " ${accts[*]-} " in *" $r "*) ;; *) accts+=("$r") ;; esac
done
srcs=()
for r in "${accts[@]-}"; do [ "$r" != "${dst:-}" ] && srcs+=("$r"); done

# "pid id surface" of every live session on every account, to refuse a
# session open twice or a surface holding two sessions.
live=$(for d in "${accts[@]-}"; do for s in "$d"/sessions/*.json; do
  [ -f "$s" ] || continue
  sp=$(jq -r '.pid // empty' "$s"); si=$(jq -r '.sessionId // empty' "$s" | tr 'a-z' 'A-Z')
  [ -n "$sp" ] && kill -0 "$sp" 2>/dev/null || continue
  echo "$sp $si $(printf '%s\n' "$surfaces" | awk -v p="$sp" '$1==p {print $2; exit}')"
done; done)

moved=0
for f in $(for d in "${srcs[@]-}"; do ls "$d"/sessions/*.json 2>/dev/null; done); do
  [ -f "$f" ] || continue
  src="${f%/sessions/*}"
  if [ "$restart" = 1 ]; then tgt=$src; else tgt=$dst; fi
  launch=$(launch_for "$tgt")
  pid=$(jq -r '.pid // empty' "$f"); id=$(jq -r '.sessionId // empty' "$f" | tr 'a-z' 'A-Z')
  cwd=$(jq -r '.cwd // empty' "$f"); name=$(jq -r '.name // "?"' "$f")
  [ -n "$pid" ] && [ -n "$id" ] && [ -n "$cwd" ] && kill -0 "$pid" 2>/dev/null || continue
  case "$self" in *" $pid "*) continue ;; esac
  if [ ${#ids[@]} -gt 0 ]; then
    case " ${ids[*]} " in *" $id "*) ;; *) continue ;; esac
  fi
  pdir="$src/projects/$(slug "$cwd")"
  jsonl=$(ls "$pdir" 2>/dev/null | grep -ix "$id.jsonl" | head -1) || true
  [ -n "$jsonl" ] || { echo "skip $name: no transcript under $pdir"; continue; }
  sid="${jsonl%.jsonl}"   # on-disk case, as --resume expects
  status=$(jq -r '.status // "?"' "$f")
  named=0; case " ${ids[*]-} " in *" $id "*) named=1 ;; esac
  if [ "$restart" = 1 ]; then
    # A restart ends the process: a busy one would lose its tool call and subagents part-way.
    case "$status:$named" in idle:*|shell:1) ;; *) echo "skip $name: $status"; continue ;; esac
  fi
  surface=$(printf '%s\n' "$surfaces" | awk -v p="$pid" '$1==p {print $2; exit}')
  if [ -z "$surface" ]; then
    echo "skip $name: no cmux surface. Stop it, then run in $cwd: $launch --resume $sid"
    continue
  fi
  n_open=$(printf '%s\n' "$live" | awk -v i="$id" '$2==i' | wc -l | tr -d ' ')
  n_surf=$(printf '%s\n' "$live" | awk -v s="$surface" '$3==s' | wc -l | tr -d ' ')
  if [ "$n_open" -gt 1 ] || [ "$n_surf" -gt 1 ]; then
    echo "skip $name: open in $n_open processes, $n_surf sessions on $surface. Stop the extra ones, then run in $cwd: $launch --resume $sid"
    continue
  fi
  if [ "$dry" = 1 ]; then echo "would $([ "$restart" = 1 ] && echo restart || echo move) $name ($sid, $status) on $surface"; continue; fi

  tdir="$tgt/projects/$(slug "$cwd")"; mkdir -p "$tdir"
  [ -e "$tdir/$jsonl" ] || ln -s "$pdir/$jsonl" "$tdir/$jsonl"
  [ ! -d "$pdir/$sid" ] || [ -e "$tdir/$sid" ] || ln -s "$pdir/$sid" "$tdir/$sid"
  # Not gated on the target's own trust: upstream saw Claude Code 2.1.316
  # still prompt for a folder whose parent the target had accepted.
  accept=0; trusted "$src" "$cwd" && accept=1

  # Read again right before the kill: the session may have taken a new turn
  # since. A self-move waits for its own turn to end.
  if [ "$restart" = 1 ]; then
    case "$(jq -r '.status // "?"' "$f"):$named" in idle:*|shell:1) ;; *) echo "skip $name: busy again"; continue ;; esac
  elif [ "$SELF_MOVE" = 1 ]; then
    for _ in $(seq 1 60); do [ "$(jq -r '.status // "?"' "$f" 2>/dev/null)" = idle ] && break; sleep 1; done
    [ "$(jq -r '.status // "?"' "$f" 2>/dev/null)" = idle ] || { echo "skip $name: still busy after 60s"; continue; }
  fi
  kill -TERM "$pid" 2>/dev/null || true
  for _ in $(seq 1 20); do kill -0 "$pid" 2>/dev/null || break; sleep 1; done
  if kill -0 "$pid" 2>/dev/null; then kill -KILL "$pid"; sleep 1; fi

  cmux send --surface "$surface" "$launch --resume $sid $(printf '%q' "$KICK")" >/dev/null
  cmux send-key --surface "$surface" Enter >/dev/null

  # The target account asks for folder trust once per project. Accept it only
  # when the source account already trusts that folder.
  ok=0
  for _ in $(seq 1 45); do
    screen=$(cmux read-screen --surface "$surface" --lines 40 2>/dev/null || true)
    if [ "$accept" = 1 ] && printf '%s' "$screen" | grep -q "Yes, I trust this folder"; then
      cmux send-key --surface "$surface" Down >/dev/null
      cmux send-key --surface "$surface" Enter >/dev/null
      accept=0
    fi
    # Done once a new live pid serves the session; the old file may linger.
    if (for s in "$tgt"/sessions/*.json; do [ "$(jq -r '.sessionId // empty' "$s" 2>/dev/null | tr 'a-z' 'A-Z')" = "$id" ] && p2=$(jq -r '.pid // empty' "$s") && [ "$p2" != "$pid" ] && kill -0 "$p2" 2>/dev/null && exit 0; done; exit 1); then ok=1; break; fi
    sleep 2
  done
  if [ "$ok" = 1 ]; then echo "$([ "$restart" = 1 ] && echo restarted || echo moved) $name ($sid) on $surface"; moved=$((moved+1))
  else echo "FAIL $name ($sid): not running under $tgt after 90s; check $surface"; fi
done
[ "$dry" = 1 ] || echo "$moved session(s) $([ "$restart" = 1 ] && echo restarted || echo "moved to $to")."
