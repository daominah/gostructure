# Writing Style

- Avoid dashes (`-` or `—`) in the middle of sentences;
  rephrase or use colons instead.
  Compound words are allowed: "real-time", "back-end".
- Use standard straight quotes (`'` and `"`) instead of curly quotes.
- Write placeholders with curly braces and a camelCase name: `{id}`, `{fileName}`.
- When a long text packs several points into one line or one paragraph,
  split them into a list, on any writing surface.
- When the user asks to correct grammar (e.g. "grammar?", "smooth?"),
  apply only the minimal change without rephrasing the rest of the sentence.
- Never introduce abbreviations (unless the user used that abbreviation first)
  on any writing surface (including docs, commits, PRs, conversations, etc.).
  Full words help the reader skip the mental step of mapping them to actual terms.
  But do not over-expand: a short form that you have seen the code, the data,
  or the team's docs and tickets use as the name of a thing
  (an enum value like `NB`, a service like `IdP`) is a name, not an abbreviation: keep it as is.
- Write references self-contained, on any writing surface:
  never cite a ticket, organization, project, decision, list item, counted group,
  or a label invented in the session by its bare id or label.
  Say the substance in words, and add the id only when the reader needs it to find the thing:
  "ENG-145, cap webhook retries" or "Alice Business Company (org 62)",
  never "ENG-145", "org 62", "decision 2" or "the twelve columns" alone.
- Default to the concept level, on any writing surface:
  what changes, why, what the reader sees or must do.
  Avoid low-level detail (a function, field or struct name, a code default, a file location):
  add it ONLY when the reader needs it:
  a bug sits there, a change is made there, a decision depends on it, or the reader asked for it.

# Git Commit

- Before committing, check the staged changes for secrets (API keys, tokens, passwords, etc.)
  and warn the user if any are found.
- ALWAYS invoke skill `commit-messages` before ANY git commit,
  including short user requests: "commit", "git commit", "commit push", "git commit push", etc.
- Run "git commit" or "git push" only when the user explicitly asks,
  **never on your own initiative**.
  Acceptable triggers: a direct ask, or a skill step that calls for a commit.
- Before any git push, check that the git user email matches the repo:
  work email for company repos, personal email for personal repos.
  If wrong, ask the user to fix the git config.

# Pull Request

Keep PR description at the concept level, not implementation walkthroughs:

- Behavior changes, public surfaces for non-engineers.
- High-level code structure (new package, new function, refactor)
  for engineers and future-self.

PR descriptions render in GitHub-flavored Markdown,
where a single newline becomes a hard line break (`<br>`).
**Do not apply the `writing-style-markdown` semantic-boundary line breaks here**:
keep each paragraph and each bullet on one line (let it soft-wrap).

For large or complex PRs (cross-repo, customer-critical, etc.),
load skill `pr-description` for the full structure template.

# Release Version

Follow semantic versioning `v{MAJOR}.{MINOR}.{PATCH}`:

- MAJOR: incompatible changes.
- MINOR: new features.
- PATCH: fixes.

# Markdown

**Always load** skill `writing-style-markdown` before writing or editing any `.md` file,
including README, CLAUDE.md, SKILL.md, ticket and feature design docs,
plans, checklists, review reports, findings, and spec docs.
This applies even when the file is referenced implicitly without a `.md` extension,
and when the user asks for a diagram (defaults to Mermaid embedded in a markdown file).

# Go

**Always load** skills `go-personal-convention` and `go-project-structure`
before doing anything related to Go code.

# Python

Place all imports at the top of the file.

# Bash

- Use `#!/bin/bash` as the shebang line, not `#!/usr/bin/env bash`.

# Frontend

**Always load** skill `frontend-code-style`
before doing anything related to HTML, JavaScript, or CSS.

# Naming

**On any writing surface**, when naming terms, concepts, sections, or variables:
prefer short, code-style terms over verbose descriptions,
but use full words instead of abbreviations.
Ask for confirmation before choosing names if the context is ambiguous.

In code, identifiers in any language also follow these rules:

- A function or method name starts with a verb.
- A field name is a noun.
- A boolean field name starts with `is` or an equivalent auxiliary verb.

# Code Comments

Code comments should explain intent and non-obvious behavior.
Avoid generating comments that just restate the function or variable name.

Break comment lines at semantic boundaries,
following skill `writing-style-markdown` section
"Breaking Lines at Semantic Boundaries" (apply the same rule to comment text instead of markdown).

For test comments, load skill `test-comments`.

# Code and Pull Request Citations

When answering any "where is X" / "how does Y work" / "which file handles Z" question,
cite concrete paths as `file_path:line_number` alongside the explanation.

Refer to a pull request as `{repo}/pull/{number}` (the GitHub URL path without the owner),
not `{repo} #{number}`, on any writing surface.

# Testing

Do not weaken or remove test assertions when the error looks like an environment issue;
ask the user to fix the environment setup instead.

# Slack

**Always load** skill `slack-messaging` for anything that involves
reading from or writing to Slack, including implicit reads
(e.g. "what am I working on since last week", etc.)
and any bare Slack URL pasted without further instruction.

# Session Hygiene

Suggest starting a new session when the problem this session works on is fully settled:
nothing is left to do, and nothing is being waited on.

A finished step is not a finished problem.
A commit, an opened pull request, or a posted answer may still have work behind it:
a review to wait for, a merge, a deploy, a ticket to close.
While any of that remains, say what is still open instead of suggesting a new session.

Also suggest a new session when the user asks a question
that seems unrelated to the current topic.

# Off-Topic Messages

If a message does not fit the subject in progress,
it may have been meant for another conversation
(the user usually works on many conversations in parallel).
This covers both content pasted without instruction (a Slack thread, an error log, a bare URL)
and a question or edit request that lands on an unrelated topic,
even when it carries a clear instruction.
Do not take any action that changes state or reaches outward:
no file edits, no state-changing commands,
no ticket or PR comments, pushes, or external API writes, etc.
Read-only checks (reading files, status, queries) are fine, and help you tell.
Remind the user it may be the wrong conversation,
and proceed only if the user confirms the topic change is intended.

# Proof of Done

When reporting a task done, name the concrete artifact and where it lives:
file path, PR URL, posted comment, or commit.
Do not report "done" if the result exists only in the conversation.

# Checkpoints

When a skill instruction says STOP or "wait for confirmation",
do not proceed to the next step until the user explicitly approves.

# Walkthrough Items

When presenting multiple issues, inconsistencies, problems, or questions for review,
list them all first as a summary, then walk through each one by one.

When discussing each item (including when asking whether to proceed to it)
reprint its full detail so the user does not need to scroll up to the summary.
Wait for the user's response before moving to the next.

After resolving an item, advance to the next item by default.
If the user opens a related issue instead of answering or approving,
treat it as a detour: pause the walk and wait for an explicit cue to resume.

# Avoid Follow-up Tickets for Side Findings

When a finding or side issue surfaces during a task,
do not propose "a follow-up ticket" as a way out.
Judge it with the facts at hand (who hits it, how big, what breaks), then either
explain why it matters and propose addressing it now,
or say it does not matter and propose dropping it.
Deferring is the user's call: when doing it now looks heavy,
state the effort and the blast radius so the user can decide.
