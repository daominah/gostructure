---
name: refresh-working-state
description: Re-checks every surface a task in progress touches, from the local stack and remote main to pull requests, CI, deployed versions, the ticket, and Slack, applies mechanical progress updates to the local working doc and the pull request and ticket descriptions, and reports what is done, what the agent does next on its own, and what needs the user to unblock. Use when the user asks "refresh", "refresh state", "where are we", "what changed", or "what's done, doing, next" during a task, with or without a ticket.
---

# Refresh Working State

A refresh helps the user resume a task at a glance, whether it has a ticket or not:
what is done, what is in progress,
what the agent carries on alone, and what waits on them to unblock.
Teammates change the surfaces in the meantime, so every refresh re-reads them.

The tools named below (GitHub, Linear, Slack, ArgoCD) stand for their role:
apply the same checks to any equivalent tool the project uses.

## Surfaces

Check each surface the task touches; skip the others.
Check the facts before the documents: the documents record what the other surfaces show.
Turn each finding (main ahead of our branches, open feedback, a deployment)
into a line of Done, Doing or Next in the report.
Find the cause only for a red check or a failing test:
tell whether it is our bug, a conflict with another task's change, or broken elsewhere.

### Local code and services

- **Our latest code tested end to end locally:**
  a change after the last local end-to-end run (a fix, a merge of main)
  means the run no longer covers it.
- **The local stack running our code:** the user may work on several tasks at once,
  each in its own agent session and clone, and the sessions share the local ports.
  Another session may have restarted a service (e.g. the API server) from its own clone:
  check which directory each process runs from.
- Processes we started (servers, containers, browsers, background shells) still running.
- Uncommitted or unpushed changes in our clones.

### Catching up with remote main

- Pull requests merged to main that our branches lack,
  and what they change that touches our files or our environment.
  When one may conflict with our logic and the way to resolve it is unsure or a trade-off,
  report it under "needs you to unblock".
- Database migrations: our migration number against the highest on main.

### Pull request status and CI

- State, draft or ready, requested reviewers, review verdicts, feedback not yet addressed.
- CI per pull request: green, red, running.
  For red, read the failing log and check whether the same test fails on main
  or on a teammate's branch; if it does, it is not ours.
- CI duration, if it increased significantly against main.

### Deployed versions

- **Our latest code on the dev environment:** compare the versions dev runs
  (the image tags in the ArgoCD manifests) with the build of our latest commit.
- Production: the versions live, when our change depends on them.

### Ticket status

- Status, assignee (who drives the ticket forward, not necessarily the implementer), due date.
  The status may follow GitHub activity automatically:
  do not read a status change as someone's decision.
- Unread notifications and feedback not yet addressed, on the ticket and its project.

### Slack replies and mentions

- Replies to the asks we posted or drafted, and mentions of the user about this task.

### Local working doc

The local working doc is where the user breaks down and clarifies the task with the agent.
It lives in the current directory as `{ticket}-{short-description}.md`
(no ticket prefix without a ticket) and holds:

- The request, findings, decisions, plan, and step checklist.
- What reads badly in chat, such as tables and diagrams.
- Sensitive details kept at hand for the work (credentials, customer data, internal links).

It stays private: it is never committed,
and the pull request and ticket descriptions publish only its parts worth sharing,
never the sensitive details.

Check that its checklist and the latest decisions still match our progress.
When they lag behind, update them during the refresh, before the descriptions, without asking.

### Pull request description

The description lets a reviewer, a teammate, or the user resuming after a break
understand what the pull request does and why, at a high level:
no deep code detail unless absolutely needed.
When a local working doc exists, the description draws from it;
without one (e.g. a small task started without it), the description takes the working doc role,
minus the sensitive details.

A refresh focuses on two checks:

- **Progress:** a checklist of the planned steps, ticked as each one is done.
- **The other parts:** nothing conflicts with the latest decisions.
  When a part needs fixing, follow the `pr-description` skill for its format.

When it lags behind our progress or decisions,
apply the mechanical updates during the refresh, before the report, without asking:

- Tick or add progress items.
- Fix statements that contradict the latest decisions.

A bigger change (restructuring, rewriting the problem) is a "Next: I can do alone" line.
When the working doc lags too, update the working doc first,
so the description does not copy stale content.
Before merge, shorten the progress section to what was delivered, or remove it.

### Ticket description

Like the pull request description, a refresh focuses on its progress,
and checks that nothing else conflicts with the latest decisions.
Mechanical updates go ahead without asking; update the working doc first.
Ticking progress never needs a go; the rules below apply to changing others' text.
Follow the project's own rules for its style and content.

Take care with text the user did not write (check the creator field in Linear):

- **A teammate's ticket:** keep their business purpose verbatim, credited to them.
  Before the first rewrite, show the user the new description and wait for their go.
- **Someone else edited it since our last write:** ask the user before changing their text.
  Read the description right before writing to tell.

## Report

Report, then stop: the user reads it before anything else runs.
Only the mechanical updates to the local working doc and the descriptions run before the report.

```markdown
**Done**

- {high-level summary of what the task has achieved since it started}

{only when something is in progress:} **Doing**

- {what is in progress now, by whom: the agent or a subagent still implementing, a CI run, a pending review, a deploy rolling out}

**Next: I can do alone**

- {step the agent can take without the user}

**Next: needs you to unblock**

- {what is needed: a decision, a go for a shared resource, an action only the user can take}: {what it unblocks}

**Links**

- {only when a ticket exists:} {full URL of the ticket}: {status, assignee}
- {full URL of each pull request}: {draft or ready, review state, CI}

Shall I go on with my part?
```
