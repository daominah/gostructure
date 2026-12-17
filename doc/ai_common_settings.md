# AI Common Settings

## Tools

### Cursor

Cursor is an IDE built around AI models.
It supports chat, inline edits, and agentic workflows directly inside the editor,
which makes it easy to get started for developers new to AI agents:
the setup is minimal and the AI assistance is visible at every step.

The main downside is pricing: Cursor charges per token,
so costs grow quickly with frequent use.

### Claude Code

Claude Code is a CLI-based AI coding agent made by Anthropic.
It runs in your terminal and can read, write, and execute code across your project.

It uses a flat subscription model with a usage limit that resets every 5 hours and every week.

Claude Code is my primary AI coding tool.

### GitHub Copilot

GitHub Copilot suggests lines or blocks of code as you type in your editor.
It uses a fast model and small context window, not suitable for complicated tasks.

## Quick Configuration (Claude Code)

Run [install_dotclaude_to_home.sh](../.claude/install_dotclaude_to_home.sh)
to copy this repo's `.claude/` configuration into your home directory:

- `CLAUDE.md`: the always-on [rules](#rules).
- `skills/`: the [skills](#skills), minus unfinished or local-only ones.
- `hooks/`: the scripts behind [hooks](#hooks-claude-code).
- `statusline-command.sh`: the [status line](#status-line-claude-code) renderer.
- `home_settings.json`: merged into `~/.claude/settings.json` one top-level key at a time,
  so [settings](#settings-config) that exist only in your home file survive.

The script is one-way (repo to home) and safe to re-run after each edit:
it reports what it created, overwrote, or left unchanged.

It sets up nothing under [Extensions](#extensions):
MCP servers, plugins, and routines each need their own command.

Each item above can live at user scope in your home directory (affecting all projects)
or at project scope in a single repo; the script writes the user scope.
Cursor reads the copied `.claude/skills/` too and has its own rules format,
but the rest here is Claude Code only.

### Rules

Rules are persistent context that the agent always includes in every session.
Use them for security boundaries, personal preferences, project conventions, etc.

- Claude Code: `.claude/CLAUDE.md` or `CLAUDE.md` in user home or project dir.
- Cursor: `.mdc` files in `.cursor/rules/` in project dir.
  User rules need to be copied manually to the IDE settings.

### Skills

Skills are reusable instruction packages that teach agents how to perform specific tasks
(e.g. codebase visualization, Excel processing, coding conventions).

Unlike rules, which are always loaded into every session,
only each skill's **name** and **description** are loaded into context,
while full instructions are loaded on demand
when the agent decides, based on the description, that a skill is relevant.

Long rules can be converted into skills to save context window space.

A skill is a directory containing a `SKILL.md` (required)
with a name, description, and prompt body.
The directory can also include scripts, templates, and reference files
that the agent uses when the skill is active.

- Claude Code: place skill directories under `.claude/skills/`.
  Let the agent load it automatically when relevant (based on the description)
  or invoke with `/skill-name` in the chat.
- Cursor: can also load skills from `.claude/skills/`,
  so skills in this repo work in both tools.

References:

- [Open standard Agent Skills](https://agentskills.io/home)
- [Claude Code Skills](https://code.claude.com/docs/en/skills#extend-claude-with-skills)
- [Cursor Skills](https://cursor.com/docs/context/skills)

### Settings (/config)

Settings live in `settings.json`, at user scope in `~/.claude/`
or at project scope in `.claude/`.
This repo tracks the keys worth carrying to a new machine in
[.claude/home_settings.json](../.claude/home_settings.json).
The [installer](../.claude/install_dotclaude_to_home.sh) merges them one top-level key at a time,
so keys that exist only in your home file are preserved.

The `/config` dialog edits these keys interactively;
the quoted labels below are the names it shows.

Most keys explain themselves. The ones below explain why I set them this way.

#### Artifact Tool Cost

`enableArtifact: false` removes the Artifact tool,
which publishes HTML pages to claude.ai.
Measured with `/context` on Claude Code 2.1.251,
that frees about 9.2k tokens of the always-on system tools block, every session.

**Do not delete the line because it looks like it does nothing**:
an unset `enableArtifact` defaults to on.
Keep it in user settings, which wins over project and local settings:
those can only turn the tool off, never back on.

#### Push Notifications

Two separate keys, easy to confuse:

- `inputNeededNotifEnabled`, labeled "Push when actions required":
  fires when a permission prompt or question is waiting for you.
  This is the one for walking away and forgetting to approve.
- `agentPushNotifEnabled`, labeled "Push when Claude decides":
  lets Claude send a notification on its own initiative.

Both deliver to the Claude mobile app, not the browser.
For a notification on the machine you are sitting at,
set `preferredNotifChannel`, labeled "Local notifications".

### Status Line (Claude Code)

Claude Code can display a status line at the bottom of the terminal.
The setup in this repo uses [.claude/statusline-command.sh](../.claude/statusline-command.sh),
which renders `Opus 4.7, 240k/1000k ctx, repo-name[branch]`.

The script uses `jq` to parse the JSON input from Claude Code,
so on Windows install it via:

```bash
winget install jqlang.jq  # jq is automatically added to PATH after install
```

### Hooks (Claude Code)

Hooks are shell commands the CLI runs automatically on events
(session start, tool use, stop, and others). They make an action deterministic,
so the agent does not have to remember a CLAUDE.md rule.

Typical use case: load short essential knowledge about the project or company
at session start, so the agent never misses it.
See [.claude/hooks/load-project-context.sh](../.claude/hooks/load-project-context.sh):
a SessionStart hook that injects project-specific Markdown docs
when the cwd is inside `~/workspace`.

To ask the agent to set one up, the only inputs it needs are:

- **Trigger directories**: where the session must start for the hook to fire.
- **Target context**: which files or directories to inject into the session context.

Verify hooks work by the `SessionStart:startup` log on session start.

#### Cost

Always-on context is not free. It eats a percent of the context window.
Be careful with trigger directories.
Prompt caching absorbs most of the repeated cost.

## Extensions

These live outside `.claude/`, so
[Quick Configuration](#quick-configuration-claude-code) cannot carry them to a new machine.
Each one needs its own command.

### MCP Servers

MCP (Model Context Protocol) is an open standard
for connecting AI agents to external data sources,
so you spend less time switching tools and gathering context by hand:
agents can read design docs in Google Drive, update tickets in Jira,
pull data from Slack, or use your own custom tooling.

Some common MCP endpoints:
[Linear](https://linear.app/docs/mcp),
[Atlassian](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/setting-up-ides/#Cursor),
[Slack](https://docs.slack.dev/ai/mcp-server), etc.

GitHub needs no MCP: the `gh` CLI already handles git operations and pull requests.

Cursor stores MCP server lists in `mcp.json`:

- Project scope: `.cursor/mcp.json`
- User scope: `~/.cursor/mcp.json`

Claude Code MCP servers can be added via
[claude.ai/settings/connectors](https://claude.ai/settings/connectors)
or by CLI `claude mcp add`

Added servers are stored in `~/.claude.json` (not meant for manual editing).

For project-shared servers, edit `.mcp.json` at the project root.

#### Telegram unofficial MCP

A personal Telegram account exposed through the community MCP
[chigwell/telegram-mcp](https://github.com/chigwell/telegram-mcp),
code-reviewed before use and pinned to a release tag (currently `v3.1.13`).

- At https://my.telegram.org/apps, log in with your phone and create an application,
  then copy its `api_id` and `api_hash` into the cloned repo's `.env`.
- Generate `TELEGRAM_SESSION_STRING` yourself by running
  `uv run --directory <clone-path> session_string_generator.py --phone` (or `--qr`),
  and let it write the value back into `.env`.
  This step is interactive (phone number, then a login code from your Telegram app),
  so the agent cannot run it for you.
  If `uv` is not found (e.g. in git bash after a winget install),
  prepend its install directory to `PATH` first.
- Register at user scope with `claude mcp add` (Claude can help here)
  pointing the command at `uv run main.py` in the clone.
  The tools load after a session restart.

### Plugins (Claude Code)

Plugins are community-built extensions that add capabilities to Claude Code,
such as new skills, MCP servers, and hooks.

Some common plugins:

| Plugin               | Type    | Usage                                                                               |
|----------------------|---------|-------------------------------------------------------------------------------------|
| claude-code-setup    | Skill   | Answers questions about Claude Code features and recommends tools and automations.  |
| claude-md-management | Skill   | Audits and improves CLAUDE.md files; appends learnings from a session.              |
| skill-creator        | Skill   | Helps create, modify, and evaluate skills.                                          |
| gopls-lsp            | Passive | Go language server for code intelligence. No need for user or Claude invocation.    |
| context7             | MCP     | Retrieves up-to-date documentation for libraries via MCP.                           |
| pyright-lsp          | Passive | Python language server for code intelligence.                                       |
| typescript-lsp       | Passive | JavaScript/TypeScript language server for code intelligence.                        |
| frontend-design      | Skill   | Creates distinctive, production-grade frontend interfaces with high design quality. |

The language server plugins only tell Claude Code how to start a server.
The server programs are a separate install, done by `.claude/install_plugins_dependencies.sh`:

| Plugin         | Program it needs             | Requires |
|----------------|------------------------------|----------|
| gopls-lsp      | `gopls`                      | Go       |
| pyright-lsp    | `pyright-langserver`         | Node.js  |
| typescript-lsp | `typescript-language-server` | Node.js  |

- **A missing program is installed.**
  An existing one is never changed: the script only suggests the update command.
- **Go and Node.js are not installed for you**: the script says when one is missing or too old.
- **TypeScript stays at version 6**,
  because `typescript-language-server` (tested with 6.1.0) fails to start with version 7.
- **It asks for your password** (`sudo`) only when the global npm directory belongs to root.
- **Restart Claude Code** after installing.

Export installed plugins as a reinstall script, which also installs the programs above:

```bash
# run the following commands from the root of this repo
PLUGINS=$(jq -r '.plugins | keys[]' ~/.claude/plugins/installed_plugins.json)
echo '#!/bin/bash' > .claude/install_plugins.sh
echo "# Auto-generated with the script in ai_common_settings.md" >> .claude/install_plugins.sh
echo "$PLUGINS" | sed 's/^/claude plugin install /' >> .claude/install_plugins.sh
echo 'bash "$(dirname "$0")/install_plugins_dependencies.sh"' >> .claude/install_plugins.sh
```

Update all installed plugins to latest:

```bash
jq -r '.plugins | keys[]' ~/.claude/plugins/installed_plugins.json \
    | xargs -I{} claude plugin update {}
```

### Routines (claude.ai)

Routines are remote agents that run on a cron schedule in Anthropic's cloud.

Runs share the same 5-hour and weekly limits as your interactive Claude Code sessions,
so small recurring prompts cost less than calling the Anthropic API directly,
where every token is metered.

Create one from any signed-in Claude Code session by running `/schedule`.
Manage them at [claude.ai/code/routines](https://claude.ai/code/routines).

Each run starts in a fresh sandbox with no access to your local context,
so to customize behavior (rules, skills, hooks, settings),
commit them at the standard paths inside the source repo
(`CLAUDE.md`, `.claude/skills/`, `.claude/hooks/`, `.claude/settings.json`);
the sandbox clones the repo and picks them up automatically.

#### Example: Three daily time checks

The following sets up a workaround, so I can reduce waiting time
between Claude's 5-hour limit windows:

```
/schedule create 3 routines:
"Daily morning ping" at 05:20 Asia/Saigon
"Daily midday ping" at 10:20 Asia/Saigon
"Daily afternoon ping" at 15:20 Asia/Saigon
All 3 use:
cheapest Haiku model,
repo github.com/daominah/gostructure,
prompt: What time is it?
Output ONLY the timestamp in this exact format: 2006-01-02 15:04:05 GMT+7
No preamble, no explanation, no extra text.
Use the Bash tool to check, do not answer from memory.
```

Notes:

- A source repo is required even when the prompt does not need it.
  Prefer a public repo to skip GitHub auth setup;
  private repos need the Claude GitHub integration authorized.
- Why the prompt is so strict: Haiku is dumb, needs specific instructions.
- With these times the last window reset lands at 20:20
  (the 15:20 ping plus its 5-hour window),
  which leaves a fresh quota for a late-night session before a 22:00 bedtime.

### Other Extensions (Claude Code)

| Extension   | Description                                                                                                              |
|-------------|--------------------------------------------------------------------------------------------------------------------------|
| Subagents   | Spawn isolated child agents for focused subtasks (e.g. code review, exploration). Results report back to the main agent. |
| Agent Teams | Multiple independent sessions coordinate via a shared task list. Experimental, disabled by default.                      |
| Hooks       | Run shell commands automatically on events, e.g. auto-format after edits, block writes to protected files.               |
| Commands    | Legacy predecessor of Skills.                                                                                            |

## Analyzing Your Usage (Claude Code)

Analyze past sessions to find friction patterns and setup gaps worth fixing.

- `/insights` (built-in): narrative HTML report, 30-day window, single machine.
  Polished and quick to skim, but suggestions tend to be generic.
- `/agent-conversation-analysis` (custom skill in this repo):
  per-task star scoring with correction counts and setup gaps.
  Cross-references commits against Claude's edits to estimate
  how much code was written manually, and merges sessions across machines,
  so the suggestions stay closer to your actual workflow.
