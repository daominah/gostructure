---
name: remind-writing-style
description: Cleanup pass that rewrites recently edited docs, Markdown, and code comments to follow the user's personal writing-style rules. Use when the user asks to respect, be aware of, or re-check the writing style rules in what the agent just wrote.
disable-model-invocation: false
---

# Remind Writing Style

The writing rules already exist, scattered across `CLAUDE.md` and several skills.
Agents forget them for no particular reason:
while coding, while writing a doc that was the whole task,
or while dropping a comment into a config or shell script.
So this skill is a deliberate second pass:
after the work is done, re-read what was just written and make it conform.
It does not invent new rules. It mirrors the existing ones in one place
so the fix does not require opening five other files.

The rule blocks below copy all or part of their source.
Each block cites that source, which stays authoritative if the two ever diverge.

The user triggers this on purpose, usually after glancing at the output
and suspecting the style slipped. Bias toward acting:
find the violations, fix them in place, then report what changed.

## Scope

Check every file in scope:

- By default, what the agent added or edited in the current session:
  - The agent's last reply.
    When the user invokes this skill right after an agent reply,
    that reply likely violates some of the writing style rules:
    check it, and rewrite it in full when it does.
  - Markdown and documentation files, including design, plan,
    architecture-decision, spec, findings, and readme docs.
  - Comments in any touched file: source code, but also config and scripts
    like `.env`, `.sh`, YAML, Dockerfile, SQL, and HTML comments.
- If the user names specific files or directories, check those instead.

Only inspect the writing itself.
Do not touch code logic, identifiers, or test assertions.
Skip generated and vendored files and prose the user wrote by hand.

## How to run

1. List the files in scope.
2. For each file, apply the rule sections that match its type,
   and fix the violations in place.
3. Summarize per file what changed, one line for files already clean
   so the user knows they were checked.

The failure that recurs most, worth extra attention:
**line breaks placed at a fixed character count instead of at semantic boundaries.**
It slips in both Markdown prose and code comments, in any language
(mine are mostly Go, Python, and JavaScript).
When in doubt, re-read every paragraph you touched and confirm each line ends
at a clause or phrase boundary, not chopped mid-phrase just to stay under 80.
See "Breaking Lines at Semantic Boundaries" below for the good and bad examples.

## Rules for every file

From `CLAUDE.md` "Writing Style":

- Avoid dashes (`-` or `—`) in the middle of sentences;
  rephrase or use colons instead.
  Compound words are allowed: "real-time", "back-end".
- Use standard straight quotes (`'` and `"`) instead of curly quotes.
- Write placeholders with curly braces and a camelCase name: `{id}`, `{fileName}`.
- When a long text packs several points into one line or one paragraph,
  split them into a list, on any writing surface.
  Same rule as "No Dense Paragraphs" below, in more detail but only for Markdown.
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

From `CLAUDE.md` "Naming":

**On any writing surface**, when naming terms, concepts, sections, or variables:
prefer short, code-style terms over verbose descriptions,
but use full words instead of abbreviations.
Ask for confirmation before choosing names if the context is ambiguous.

From `CLAUDE.md` "Code and Pull Request Citations":

Refer to a pull request as `{repo}/pull/{number}` (the GitHub URL path without the owner),
not `{repo} #{number}`, on any writing surface.

## Rules for comments (code, config, scripts)

Everything in "every file", plus this from `CLAUDE.md` "Code Comments":

Code comments should explain intent and non-obvious behavior.
Avoid generating comments that just restate the function or variable name.

Break comment lines at semantic boundaries,
following skill `writing-style-markdown` section
"Breaking Lines at Semantic Boundaries" (apply the same rule to comment text instead of markdown).

## Rules for test comments

Everything in "every file" and "comments", plus the following from skill `test-comments`.

Use the GIVEN/WHEN/THEN comment format in tests.
Comments describe business behavior, not implementation,
so even non-technical stakeholders can understand them.

- **GIVEN** (optional): Setup or preconditions.
- **WHEN**: Action being tested.
- **THEN**: Expected result.

```
// GIVEN the system has the hash of a user's plain password
hash, err := HashPassword("s3cret")
require.NoError(t, err)

// WHEN the user logs in with the correct password
ok := VerifyPassword(hash, "s3cret")

// THEN the system confirms the password is correct
require.True(t, ok)
```

## Rules for Markdown and documentation files

Everything in "every file", plus the following from skill `writing-style-markdown`.

**Lists: Use Bullet Points by Default**

Prefer bullet points over numbered lists (easier to edit and reorder).

Use numbered lists only when:

- You must reference a specific step later.
- Explicit numbering is required for clarity.

**No Dense Paragraphs**

When a long text packs several points into one line or one paragraph,
split them into a list.
Small separate points are easier to take in.

**Avoid:**

```
The export works for CSV and JSON, the file size limit is 50 MB, and the export
link expires after 7 days, which support should mention to customers.
```

**Prefer:**

```
- The export works for CSV and JSON.
- The file size limit is 50 MB.
- The export link expires after 7 days: support should mention it to customers.
```

**Bold: Key Phrases for Skimming**

In a list of points (findings, review items, results),
bold the phrase that carries each point,
so a reader who only skims the bold text still gets the message.
Bold a phrase, not a whole sentence.

```
- **The export link expires after 7 days**, so old links in emails stop working.
- **Large files fail silently** above 50 MB: no error is shown.
```

**Quotes: No Blockquote Syntax**

Do not use `> ` blockquotes: they clutter raw Markdown.

Quote a short text inline with double quotes:
`Alice, our CTO: "we should cache the results for one hour."`

For a longer quote, write one lead-in line naming the source and saying it is verbatim,
then copy the text without quotation marks.
Make the end obvious: the list ends, or the next heading starts.

```
Feature request from Alice, our CTO, 2026-01-15, copied verbatim:

- Users can export their data as CSV.
- The export finishes within one minute for 10,000 rows.
```

**Breaking Lines at Semantic Boundaries**

Goal: keep raw Markdown readable in editors and source view without relying on
soft wrap. Assume a typical view width of about 80 to 100 characters.

The target is the raw Markdown source, not rendered output in a browser or Markdown viewer.

Generally break lines in raw Markdown at around 80 characters.

Prefer breaking at semantic boundaries to strictly breaking by character count.
Lines may exceed 80 characters but must not exceed 100.

Do not split a short sentence or separate a parenthetical from its phrase
just to stay under 80 characters. Keep the semantic unit on one line.

Exceptions:

- Markdown table.
- Code block.
- Agent Skill frontmatter.

The following paragraph has **good** line breaks at semantic boundaries:

```
The VAPID key pair we generate proves that the push request comes from your server.
Each push request is signed with the private key,
the push service verifies the signature before delivering.
```

**Avoid** writing everything on one long line:

```
The VAPID key pair we generate proves that the push request comes from your server. Each push request is signed with the private key, the push service verifies the signature before delivering.
```

**Avoid** the opposite failure just as much: wrapping strictly at a character
count, which chops lines mid-phrase and splits a parenthetical from its phrase.
This is the miss that slips through most often, so check for it explicitly:

```
The VAPID key pair we generate proves that the push request comes from your
server. Each push request is signed with the private key, the push service
verifies the signature before delivering.
```

Both bad versions render identically; the fix is to end each line at a clause
or phrase boundary, as the good example above does.

**Diagrams: Use Mermaid by Default**

Always use Mermaid syntax for diagrams.
Prefer sequence diagrams when they fit the purpose instead of other diagram types.
Put a diagram in a Markdown file, never in a chat reply:
a terminal does not render Mermaid, so the reader only sees the source.
In chat, use a list or a table instead, and point to the file that holds the diagram.
In `sequenceDiagram` Note text and message labels, avoid `;`, `:`, `#`, and `|`.
Also avoid bare `<` and `>` in note and message text.
For placeholders, use curly braces: `{id}`, `{src}`.
For comparisons, use Unicode operators directly: `≤`, `≥`, `≠`.
For strict `<` or `>`, spell out as "greater than" or "less than".
Use `<br>` instead of `<br/>` inside notes.
In `flowchart` node labels, double-quote any label containing punctuation:
`A["text with: colons; semicolons"]`.
