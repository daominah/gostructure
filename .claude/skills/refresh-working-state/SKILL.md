---
name: refresh-working-state
description: Re-checks every surface a task in progress touches, from the local stack and remote main to pull requests, CI, deployed versions, the ticket, and Slack, applies mechanical progress updates to the local working doc and the pull request and ticket descriptions, and reports what is done, what the agent does next on its own, and what needs the user to unblock. Use when the user asks "refresh", "refresh state", "where are we", "what changed", or "what's done, doing, next" during a task, with or without a ticket.
---

# Refresh Working State

A refresh helps the user resume a task at a glance, whether it has a ticket or not:
what is done ("Done"), what is in progress ("Doing"),
what the agent carries on alone ("Next: I can do alone"),
and what waits on them to unblock ("Next: needs you to unblock").
Teammates change the surfaces in the meantime, so every refresh re-reads them.

The tools named below (GitHub, Linear, Slack, ArgoCD) stand for their role:
apply the same checks to any equivalent tool the project uses.
Likewise, "main" stands for the default branch, which some older repositories call "master".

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

- **Keep our branches up to date with remote main, without asking,**
  even when the pull request is already approved: a branch behind main can block its merge.
  Every refresh, fetch remote main first (the local copy of main can be outdated),
  then merge it into each branch behind it, rerun the tests and push.
- Check what the newly merged pull requests change in our files or our environment.
- When a merge conflict or a clash with our logic has no sure resolution (unsure or a trade-off),
  report it under "needs you to unblock"; for a merge conflict, leave the branch as it was.
- Database migrations: our migration number against the highest on main.

### Pull request status and CI

- State, draft or ready, requested reviewers, review verdicts, feedback not yet addressed.
- **Mergeable now, by GitHub's own verdict:**
  check the review decision and the merge state of the pull request;
  an approval alone does not ensure it can be merged.
  When it is blocked, report what is needed to unblock it.
- CI per pull request: green, red, running.
  For red, read the failing log and check whether the same test fails on main
  or on a teammate's branch; if it does, it is not ours.
- CI duration, if it increased significantly against main.

### Deployed versions

- **Our latest code on the dev environment:** compare the versions dev runs
  (the image tags in the ArgoCD manifests) with the build of our latest commit.
- Production: the versions live, when our change depends on them.

### Ticket status

- Status, assignee, due date.
  The assignee may not match the owner, who drives the ticket forward:
  the author of its implementing pull requests, backed by the ticket's history in Linear.
  When neither tells, treat the ticket as the user's own: the user refreshes mostly their own tickets.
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
On a ticket the user owns, mechanical updates go ahead without asking; update the working doc first.
Ticking progress never needs a go; the rules below apply to changing others' text.
Never update a ticket a teammate owns: list what lags behind under "needs you to unblock".
Follow the project's own rules for its style and content.

Take care with text the user did not write (check the creator field in Linear).
These changes need the user's go, but never stop the refresh to ask:
leave the text as it is and list the change under "needs you to unblock".

- **A ticket a teammate created and the user now owns** (check the creator field;
  the assignee may not match the owner): keep their business purpose verbatim, credited to them.
  Before each rewrite, list "Draft a new description for {ticket}?" under "needs you to unblock".
  After the user's go, write the draft in the local working doc,
  and update the ticket only once the user approves the draft.
- **Someone else edited it since our last write:** do not change their text.
  Read the description right before writing to tell.

## Report

Before the report, the only writes are the catch-up with remote main
and the mechanical updates to the local working doc and the descriptions.

Then report, and pause for 60 seconds or until the user replies.

To pause, start a background `sleep 60` right after the report and end the turn without writing anything more.
With no "I can do alone" step, skip the closing line and the timer: the report ends the turn.

When the timer fires:

- **The user has not replied:** go on with the "I can do alone" steps.
- **The user replied in the meantime:** ignore the timer.
  The reply already replaced the "I can do alone" steps, even when it is about something else:
  the user asks for them explicitly when wanted.

One pause per refresh, so the agent never loops on its own:

- The refresh report is the only one that ends with the closing line and the timer.
- When the "I can do alone" steps are done or one hits a blocker,
  report again with the same template, without the closing line and the timer, and end the turn.
- New "I can do alone" steps in that report are only listed:
  they run when the user asks, with a direct go or a new refresh.

Walk the "needs you to unblock" items one by one only when the user actively asks for a walk, never on your own.

In the template, leave out any section with no item.
Do not repeat under "Next" anything already listed under "Doing".
When the user and the agent do an activity together,
its remaining steps wait for the user to continue it: never go on with them alone.

```markdown
**Done**

- {high-level summary of what the task has achieved since it started}

**Doing**

- {anything started and not finished, by whom, the main activity first, e.g. a step the user and the agent do together (with the step reached), the agent or a subagent still implementing, a CI run, a pending review, a deploy rolling out}

**Next: I can do alone**

- {step the agent can take without the user}

**Next: needs you to unblock**

- {what is needed: a decision, a go for a shared resource, an action only the user can take}: {what it unblocks}

**Links**

- {only when a ticket exists:} {full URL of the ticket}: {status, assignee}
- {full URL of each pull request}: {draft or ready, review state, CI}

{only when "Next: I can do alone" has steps:}
I will go on with the part I can do alone in 60 seconds unless you reply.

{only when a question the agent asked before the refresh is still unanswered:}
Still open from before: {the question in full, so the user does not scroll up}
```

An "I can do alone" step is one of these actions, and nothing else:

- Edit code and tests in our clones, and commit locally:
  stage files by name, never the local working doc.
- Merge remote main into our branch (already done during the refresh, see "Catching up with remote main");
  a conflict whose resolution is unsure goes under "needs you to unblock".
  Never rebase: the user asks for a rebase explicitly.
- Update the local working doc.
- Run tests, builds, and local end-to-end runs; start or restart our local services.
- Investigate a failing CI, and re-run a failed CI job.
- Push our pull request branch, never with force.
- Restructure our own pull request description, mark it ready for review, and request reviewers.
- For review feedback the user already decided on in chat:
  fix it in the code, or reply to the comment with the agreed reason for skipping it.
- On a ticket the user owns, never one a teammate owns:
  - Rewrite its description, if the user also created it.
  - Move its status.
  - Once every point of the reviewer's feedback is fixed or skipped as decided,
    comment on it to ask the reviewer for the next review round.
    No other ticket comment.
- Draft a Slack message, without sending it.

Any other step, such as acting on review feedback the user has not decided on,
goes under "needs you to unblock".

Going on never answers a question the agent asked before the refresh:
the report ends on that question, and it stays open until the user answers it.
A step that depends on its answer is not an "I can do alone" step.
