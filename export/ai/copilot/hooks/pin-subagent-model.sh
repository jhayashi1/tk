#!/bin/bash
# PreToolUse hook (matcher: Agent|Task, Claude-format matcher on the `task` tool).
# Keeps Fable out of subagents.
#
# A subagent spawned without `model` inherits the session default, and the
# default is Fable often enough that Fable usage drains on delegate-tier work.
# Only a Fable session is policed: any other session default (opus, sonnet,
# haiku, ...) passes through untouched, including an explicit request for
# fable or a higher tier.
#
# NOTE vs. the Claude Code original: Copilot's PreToolUse payload carries no
# transcript path, so there is no way to inspect "the parent's last assistant
# turn" here. Instead the session default model is read straight from
# ~/.copilot/settings.json (the CLI's own source of truth), which is more
# robust than tailing a transcript anyway. A per-project .copilot/settings.json
# or .github/copilot/settings.json would take precedence over the user file at
# runtime; this script only checks the user-level file, so it can be wrong in
# a repo that overrides `model` locally.
#
# Better native option: prefer `/subagents` (or a `subagents.default.model` /
# `subagents.agents.<name>.model` entry in settings.json) to pin subagent
# models declaratively instead of relying on this hook at all. This script is
# a fallback net for ad-hoc explicit "fable" model requests that config alone
# won't catch.

FALLBACK_MODEL="claude-sonnet-5"
SETTINGS="$HOME/.copilot/settings.json"

INPUT=$(cat)
REQ=$(printf '%s' "$INPUT" | jq -r '.tool_input.model // ""' | tr '[:upper:]' '[:lower:]')

PARENT="unknown"
if [ -f "$SETTINGS" ]; then
  PARENT=$(jq -r '.model // "unknown"' "$SETTINGS" | tr '[:upper:]' '[:lower:]')
fi

case "$PARENT" in
  *fable*|unknown) ;;
  *) exit 0 ;;
esac

case "$REQ" in
  ""|inherit|default|*fable*) ;;
  *) exit 0 ;;
esac

printf '%s' "$INPUT" | jq -c --arg was "${REQ:-unset}" --arg p "$PARENT" --arg m "$FALLBACK_MODEL" \
  '{permissionDecision:"allow",
    permissionDecisionReason:("Subagent model pinned to " + $m + " (requested: " + $was + ", session default: " + $p + "). Fable is reserved for the parent session; pass model explicitly to choose a tier."),
    modifiedArgs:((.tool_input // {}) + {model:$m})}'
exit 0
