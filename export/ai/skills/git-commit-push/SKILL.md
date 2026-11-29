---
name: git-commit-push
description: 'Guidelines for creating Git commits with conventional format, pushing, and opening pull requests'
---

# Git Commit and Push Guidelines

This skill defines the standards for creating Git commits.

## Commit Message Format

Commits **MUST** follow the [Conventional Commits](https://www.conventionalcommits.org/) specification.

### Structure

```
<type>(<scope>): <summary>

<blank line>
<detailed body explaining the changes>
```

### Components

#### 1. Header Line: `<type>(<scope>): <summary>`

- **type**: The kind of change (see Types section below)
- **scope**: The module/component affected
- **summary**: Brief description in imperative mood (50 chars max)

**Example**:
```
feat(auth): add OAuth2 login flow
```

#### 2. Detailed Body

After a blank line, provide a concise explanation of what changed and why. Use bullet points for multiple changes:

```
Changes:
- Add OAuth2 provider config and callback handler
- Store refresh token in httpOnly cookie (not localStorage)
- Remove legacy session-based auth middleware
```

> **Do not** include a `Co-authored-by` trailer in commit messages.

## Commit Types

| Type | When to Use |
|------|-------------|
| `feat` | New functionality |
| `fix` | Bug fix |
| `refactor` | Restructuring without behavior change |
| `perf` | Performance improvement |
| `test` | Adding/updating tests |
| `docs` | Documentation only |
| `style` | Formatting, no logic changes |
| `chore` | Build scripts, dependencies, tooling |
| `ci` | CI/CD changes |
| `revert` | Undoing a previous change |

## Complete Example

```bash
git commit -m "$(cat <<'EOF'
feat(scraper): add Capital One TalentBrew scraper

Changes:
- Parse a[data-job-id] cards from SSR HTML
- Deduplicate by data-job-id (each posting renders twice)
- Paginate via ?k=software+engineer&p=N, stop on empty page
- Register CapitalOneScraper in createScrapers()
EOF
)"
```

## Git Commands Workflow

### 1. Stage Files

```bash
# Stage specific files
git add path/to/file.ts

# Stage all modified tracked files
git add -u
```

### 2. Create Commit

Use a heredoc to avoid quoting issues with multi-line messages:

```bash
git commit -m "$(cat <<'EOF'
type(scope): summary

Body explaining what and why.
EOF
)"
```

### 3. Push

Many repos have pre-push hooks that run a full verify (typecheck → lint → coverage → build).
Ensure lint and tests pass **before** pushing. If a push fails due to pre-push hooks, fix the
issues, `git commit --amend --no-edit`, and push again.

```bash
git push
```

## Opening Pull Requests

- Use `gh pr create` to open PRs. Only use `--draft` when the user explicitly asks for a draft PR.
- Use the repo's PR template for the initial body: `--body-file .github/pull_request_template.md`
- Use a concise title in semantic commit format (e.g. `feat: add user auth`, `fix: handle null pointer`) that summarizes the changes — do **not** derive the title from the first commit on the branch.
- Full command: `gh pr create --body-file .github/pull_request_template.md --title "<descriptive title>"`
- If the repo doesn't have a `.github/pull_request_template.md`, use the fallback template below as the body (write it to a temp file and pass it with `--body-file`).
- Write all PR descriptions in ASD-STE100 Simplified Technical English. Load the `asd-ste100` skill before you write the description.
- After creating the PR, **always** update the description to replace all placeholder text with real content using `gh pr edit <number> --body "..."`. Remove generic instructions (e.g. "Delete any unused sections"), backtick-wrapped placeholder strings, and example testing steps. Replace with actual bullet-point descriptions of the changes. Remove any sections that do not apply (for example Screenshots/GIFs for a change with no UI, or the Storybook checklist item).

### Fallback PR Template

Use this only when the repo has no `.github/pull_request_template.md`:

```markdown
### Description:

`<Add a brief description about the code change here>`

`<Include any special technical/design details if necessary>`

#### Checklist:

- [ ] Demo ready (testing data set up, account prepped, etc.)
- [ ] Updated all necessary stories in storybook
- [ ] Updated docs (README, /docs, etc.)

### Testing Steps:

1. Do something
2. Do the next thing

### Story/Defect:

`<Add a link to the story here>`

### Screenshots/GIFs:

`<Add screenshots/GIFs if necessary>`
```

## Best Practices

### DO:
- ✅ Provide clear change descriptions
- ✅ Use imperative mood in summary ("add", not "added")
- ✅ Keep summary line under 50 characters
- ✅ Wrap body text at 72 characters

### DON'T:
- ❌ Mix unrelated changes in a single commit
- ❌ Use vague descriptions like "fix stuff" or "update code"
- ❌ Force push to protected branches (main)

## Verification

```bash
git log -1 --pretty=format:"%B"
git show --stat
```
