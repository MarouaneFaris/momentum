# Issue tracker: GitHub

Issues and PRDs for this repo live as GitHub issues. Use the `gh` CLI for all operations.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --json number,title,body,labels,comments`.
- **List issues**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: `gh issue close <number> --comment "..."`

Infer the repo from `git remote -v` — `gh` does this automatically when run inside a clone.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with `gh pr view 42` and fall back to `gh issue view 42`.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

A spec from `/to-spec` is a PRD: label it `prd` + `prd:ready`, never `ready-for-agent`, even though the skill says otherwise. See **PRD / Epic issues** below.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Epic branch discovery

Before creating a branch for an issue, check if it belongs to an epic:

```bash
gh api graphql -f query='
{
  repository(owner:"MarouaneFaris", name:"momentum") {
    issue(number: ISSUE_NUMBER) {
      parent { number title }
    }
  }
}'
```

If `parent` is non-null:
- Epic branch = `epic/{parent.number}-{kebab(parent.title)}`
- Base branch on it: `git checkout -b type/scope-description epic/{parent.number}-...`
- PR targets it: `gh pr create --base epic/{parent.number}-...`

If `parent` is null: base on `main`, PR targets `main`.

## PRD / Epic issues

Issues labeled `prd` are documentation — never implement them directly.

When you encounter a `prd` issue:
- Do **not** apply `ready-for-agent` or `ready-for-human`
- Advance the state label instead (see `docs/agents/triage-labels.md`)
- To act on it: break it into sub-issues, then link them (see below)

State transitions:
- After writing/reviewing PRD → move to `prd:ready`
- After spawning all sub-issues → move to `prd:active`
- After epic branch merges to main → move to `prd:complete`

## Linking sub-issues when creating issues from a PRD

After creating each sub-issue, register it under the PRD. GitHub wants the issue's internal `id` here, not its number, sent as a number (`-F`, not `-f`):

```bash
id=$(gh api repos/MarouaneFaris/momentum/issues/{new_issue_number} --jq .id)
gh api repos/MarouaneFaris/momentum/issues/{prd_number}/sub_issues \
  --method POST -F sub_issue_id="$id"
```

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets. The `wayfinder:*` labels are created on first use: run `gh label create <label>` if one is missing.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue, with the same call as **Linking sub-issues** above (the map takes the place of the PRD). Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitHub's native issue dependencies. Add an edge with `gh api --method POST repos/MarouaneFaris/momentum/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-id>`, where `<blocker-id>` is the blocker's internal `id` (`gh api repos/MarouaneFaris/momentum/issues/<n> --jq .id`), not its number. GitHub reports open blockers in `issue_dependencies_summary.blocked_by`. A ticket is unblocked when every blocker is closed.
- **Frontier query**: list the map's open sub-issues, drop any with an open blocker (`issue_dependencies_summary.blocked_by > 0`) or an assignee; first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then append a context pointer (gist + link) to the map's Decisions-so-far.
