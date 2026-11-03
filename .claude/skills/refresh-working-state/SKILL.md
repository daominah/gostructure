---
name: refresh-working-state
description: Re-checks every surface a ticket in progress touches, from pull requests and CI to the dev environment and the local stack, and reports what is done, what the agent does next on its own, and what needs the user to unblock. Use when the user asks "refresh", "refresh state", "where are we", "what changed", or "what's done, doing, next" during a ticket.
---

# Refresh Working State

A refresh helps the user resume a ticket at a glance: what is done, what is in progress,
what the agent carries on alone, and what waits on them to unblock.
Teammates change the surfaces in the meantime, so every refresh re-reads them.

The tools named below (GitHub, Linear, Slack, ArgoCD) stand for their role:
apply the same checks to any equivalent tool the project uses.

## Surfaces

Check each surface the ticket touches; skip the others.
Turn each finding (main ahead of our branches, open feedback, a deploy)
into a line of Done, Doing or Next in the report.
Find the cause only for a red check or a failing test:
tell whether it is our bug, a conflict with another task's change, or broken elsewhere.

### GitHub: pull requests

- State, draft or ready, requested reviewers, review verdicts, feedback not yet addressed.
- CI per pull request: green, red, running.
  For red, read the failing log and check whether the same test fails on main
  or on a teammate's branch; if it does, it is not ours.
- CI duration, if it increased significantly against main.

### GitHub: remote main

- Pull requests merged to main that our branches lack,
  and what they change that touches our files or our environment.
  When one may conflict with our logic and the way to resolve it is unsure or a trade-off,
  report it under "needs you to unblock".
- Database migrations: our migration number against the highest on main.

### Linear: the ticket

- Status, assignee (whose turn it is), due date.
- The description and checklist still match our progress and the confirmed decisions.
  When they lag behind, the report asks to update them.
- Unread notifications and feedback not yet addressed, on the ticket and its project.

### Environments

- **Our latest code on the dev environment:** compare the versions dev runs
  (the image tags in the ArgoCD manifests) with the build of our latest commit.
- Production: the versions live, when our change depends on them.

### Slack

- Replies to the asks we posted or drafted, and mentions of the user about this ticket.

### Local

- **The working doc** (`{ticket}-{short-description}.md`):
  its checklist and decision history still match our progress.
  When they lag behind, updating them is a "Next: I can do alone" line.
- **Our latest code tested end to end locally:**
  a change after the last local end-to-end run (a fix, a merge of main)
  means the run no longer covers it.
- **The local stack running our code:** the user may work on several tickets at once,
  each in its own agent session and clone, and the sessions share the local ports.
  Another session may have restarted a service (e.g. the API server) from its own clone:
  check which directory each process runs from.
- Processes we started (servers, containers, browsers, background shells) still running.
- Uncommitted or unpushed changes in our clones.

## Report

Report, then stop: the user reads it before anything else runs.

```markdown
**Done**

- {high-level summary of what the ticket has achieved since it started}

**Doing**

- {what is in progress now, by whom: a CI run, a pending review, a deploy rolling out}

**Next: I can do alone**

- {step the agent can take without the user}

**Next: needs you to unblock**

- {what is needed: a decision, a go for a shared resource, an action only the user can take}: {what it unblocks}

**Links**

- {full URL of the ticket}: {status, assignee}
- {full URL of each pull request}: {draft or ready, review state, CI}

Shall I go on with my part?
{only when the ticket lags behind:} Shall I update Linear with our progress?
```
