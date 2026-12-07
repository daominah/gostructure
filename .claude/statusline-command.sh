#!/bin/bash
# Status line script for Claude Code.
# Wired up in ~/.claude/settings.json under the "statusLine" key:
#   { "statusLine": { "type": "command", "command": "bash ~/.claude/statusline-command.sh" } }
# Output format: "Opus 5.5, 90k/400k ctx, repo-name[branch]"

# Read stdin (the JSON payload Claude Code pipes in on every status line refresh:
# model, cwd, session_id, context_window, ...) into $input
input=$(cat)

# Strip any " (...)" suffix from model name, e.g. "Opus 4.7 (1M context)" -> "Opus 4.7".
# The stripped size ("1M") is reused below for a fresh long-context session.
model_full=$(echo "$input" | jq -r '.model.display_name // .model.id // "unknown"')
model=$(echo "$model_full" | sed -E 's/ *\([^)]*\)//g')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
session_id=$(echo "$input" | jq -r '.session_id // empty')
# Resolve relative cwd (Claude Code on Windows sends ".") to absolute path
if [ -n "$cwd" ] && [[ "$cwd" != /* ]] && [[ "$cwd" != [A-Za-z]:* ]]; then
  cwd=$(cd "$cwd" 2>/dev/null && pwd) || cwd=""
fi
# Convert Windows path (C:\...) to Unix path (/c/...) so bash tools work correctly
if command -v cygpath >/dev/null 2>&1 && [[ "$cwd" == [A-Za-z]:* ]]; then
  cwd=$(cygpath -u "$cwd" 2>/dev/null) || true
fi

# Tokens in the prompt of the last request: what /context counts as used.
used_tokens=$(echo "$input" | jq -r '
  .context_window.current_usage
  | if . == null then empty
    else (.input_tokens // 0) + (.cache_creation_input_tokens // 0) + (.cache_read_input_tokens // 0)
    end')

if [ -n "$used_tokens" ] && [ -n "$used_pct" ]; then
  # Do not trust context_window_size:
  # Claude Code may report the model's maximum (1M for Opus 5.5)
  # while the session's real window is smaller (400k),
  # and used_percentage is measured against the real window.
  # So derive the size from used tokens and percentage, rounded to 100k.
  # The percentage arrives as a whole number, off by up to 0.5,
  # so the true size lies between the estimates for pct + 0.5 and pct - 0.5.
  # Show the size only when both ends round to the same 100k,
  # otherwise (low usage, especially on large windows) show the percentage.
  ctx=$(jq -rn --argjson used "$used_tokens" --argjson pct "$used_pct" '
    def roundSize(p): $used * 100 / p / 100000 | round;
    ($used / 1000 | round) as $usedK
    | if $pct > 0.5 and roundSize($pct + 0.5) == roundSize($pct - 0.5)
      then "\($usedK)k/\(roundSize($pct) * 100)k"
      else "\($usedK)k (\($pct | round)%)"
      end')
elif [ -n "$used_pct" ]; then
  ctx="${used_pct}%"
else
  # Fresh session: no usage reported yet, so the size cannot be derived.
  # Show "?" for used rather than fake-0 (the auto-loaded baseline is non-zero).
  default_window_cap=400000 # cap of every current model as of December 2026: adjust by hand
  model_id=$(echo "$input" | jq -r '.model.id // empty')
  if [[ "$model_id" == *"["* ]]; then
    # Long-context model id like "claude-opus-5-5[1m]":
    # take the size from the display name suffix trimmed above,
    # e.g. display name "Opus 5.5 (1M context)" shows as "Opus 5.5, ?/1000k ctx".
    ctx="?"
    if [[ "$model_full" =~ \(([0-9]+)([KkMm])[^\)]*\) ]]; then
      size_k=${BASH_REMATCH[1]}
      case "${BASH_REMATCH[2]}" in
        M|m) size_k=$(( size_k * 1000 )) ;;
      esac
      ctx="?/${size_k}k"
    fi
  else
    # Per-model cap that Anthropic pushes as a feature flag,
    # cached by Claude Code in ~/.claude.json, shaped like
    #   "tengu_glimmering_blanket": { "windows": { "claude-opus-5-5": 400000, ... }, ... }
    # The name means nothing: "tengu" prefixes every Claude Code flag,
    # "glimmering_blanket" is a random code name.
    # Undocumented, so it may vanish: then use default_window_cap.
    window_cap=""
    if [ -n "$model_id" ] && [ -r "$HOME/.claude.json" ]; then
      window_cap=$(jq -r --arg id "$model_id" \
        '.cachedGrowthBookFeatures.tengu_glimmering_blanket.windows[$id] // empty' \
        "$HOME/.claude.json" 2>/dev/null)
    fi
    if ! [[ "$window_cap" =~ ^[0-9]+$ ]]; then
      window_cap=$default_window_cap
    fi
    ctx="?/$(( window_cap / 1000 ))k"
  fi
fi

# Find the nearest ancestor of start_dir that contains any of the given markers.
# At each level the markers are checked in the given order;
# the first match returns immediately,
# so the innermost ancestor with any marker wins (cross-marker priority does not span levels).
# Echoes "<dir>|<marker>" on hit, or nothing.
#
# Args: start_dir marker1 [marker2 ...]
walk_up_for_markers() {
  local dir="$1"
  shift
  while :; do
    for m in "$@"; do
      if [ -e "$dir/$m" ]; then
        printf '%s|%s\n' "$dir" "$m"
        return
      fi
    done
    local parent
    parent=$(dirname "$dir")
    if [ "$parent" = "$dir" ]; then
      return
    fi
    dir="$parent"
  done
}

# Project detection: walk up for a repo marker, starting from the session's
# last edited file (recorded by hooks/statusline-track-edit.sh into
# ~/.claude/statuslinewd/<session_id>.path) if available, otherwise from cwd.
# Walk up for .git, then go.mod / requirements.txt / package.json.
# Final fallback: basename of cwd.
right=""
if [ -n "$cwd" ]; then
  session_path=""
  if [ -n "$session_id" ]; then
    state_file="${HOME}/.claude/statuslinewd/${session_id}.path"
    if [ -r "$state_file" ]; then
      session_path=$(head -1 "$state_file")
      # Convert Windows path to Unix path so dirname traversal works correctly.
      if command -v cygpath >/dev/null 2>&1 && [[ "$session_path" == [A-Za-z]:* ]]; then
        session_path=$(cygpath -u "$session_path" 2>/dev/null) || session_path=""
      fi
    fi
  fi
  if [ -n "$session_path" ]; then
    start_dir=$(dirname "$session_path")
  else
    start_dir="$cwd"
  fi
  hit=$(walk_up_for_markers "$start_dir" .git)
  if [ -z "$hit" ]; then
    hit=$(walk_up_for_markers "$start_dir" go.mod requirements.txt package.json)
  fi
  if [ -n "$hit" ]; then
    project_dir="${hit%|*}"
    project_marker="${hit##*|}"
    proj=$(basename "$project_dir")
    if [ "$project_marker" = ".git" ]; then
      branch=$(git -C "$project_dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$project_dir" rev-parse --short HEAD 2>/dev/null)
      if [ -n "$branch" ]; then
        right="${proj}[${branch}]"
      else
        right="$proj"
      fi
    else
      right="$proj"
    fi
  else
    right=$(basename "$start_dir")
  fi
fi

if [ -n "$right" ]; then
  printf "%s, %s ctx, %s" "$model" "$ctx" "$right"
else
  printf "%s, %s ctx" "$model" "$ctx"
fi
