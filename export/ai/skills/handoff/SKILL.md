---
name: handoff
description: Write a handoff document summarising the current conversation so a fresh agent can continue the work. Use when the user says "handoff", "/handoff", "write a handoff", or "create a handoff doc".
---

# Handoff Skill

Write a handoff document so a fresh agent can pick up where this session left off.

## Workflow

1. Run `tmp=$(mktemp "${TMPDIR:-/tmp}/handoff-XXXXXX"); mv "$tmp" "$tmp.md"`
   to get a temp file path (the final path is `$tmp.md`). Do NOT use
   `mktemp -t handoff-XXXXXX.md` or any template with a suffix after the
   `X`s — on macOS/BSD `mktemp`, the `X`s are only replaced with random
   characters when they are the literal last characters of the template, so
   a trailing `.md` causes the file to be named literally
   `handoff-XXXXXX.md.<random>` instead of getting real random characters in
   place of the X's.
2. Read the file (it will be empty; reading is required before writing).
3. Write the handoff document to that path.
4. Tell the user the file path.

## Document structure

```markdown
# Handoff — <short task title>

**Date:** <today>
**Session focus:** <one sentence>

## Context

<What problem is being solved and why. Reference existing artifacts (PRDs, ADRs,
issues, commit SHAs, file paths) by path or URL — do NOT duplicate their content.>

## State at handoff

<What is done, what is in progress, what is blocked. Be concrete: file paths,
function names, test names, CI job URLs.>

## Immediate next steps

1. <First thing the next agent should do>
2. ...

## Relevant files & locations

- `path/to/file` — <why it matters>

## Suggested skills for next session

<List any skills from the available skills that the next session should load,
with a one-line reason each. Omit if none are clearly relevant.>

## Open questions / risks

<Anything uncertain that the next agent should be aware of.>
```

## Rules

- If the user passed arguments after the trigger word, treat them as a
  description of what the next session will focus on and tailor the "Immediate
  next steps" and "Suggested skills" sections accordingly.
- Do NOT duplicate content already captured in PRDs, plans, ADRs, issues,
  commits, or diffs. Reference them by path or URL instead.
- Keep the document concise — a fresh agent should be productive within
  2 minutes of reading it.
- After writing, output the file path so the user can share or inspect it.
