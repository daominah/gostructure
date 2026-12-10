# Customize Online AI Chats

Personal instructions for AI chats on the web, outside the local agent.

Source of truth for conventions is `.claude/skills/` and `.claude/CLAUDE.md`.
[./chat_personalization.md](./chat_personalization.md) is a hand-written summary of them,
shared by ChatGPT and Claude.ai.
Update it by hand when the writing style rules change.

**Limit:** 1500 characters, set by ChatGPT, the stricter of the two.

## ChatGPT

Go to `Settings` > `Personalization` > `Custom instructions`
and paste the content of [./chat_personalization.md](./chat_personalization.md).

## Claude.ai

Go to `Settings` > `Your Claude` > `Instructions`
and paste the content of [./chat_personalization.md](./chat_personalization.md).

## GitHub Copilot

Not in use now: no Copilot instructions file is maintained here.
The generator that combined skills into a Copilot file was removed
when this folder moved from `.github/` to `doc/`.
Recover it from git history (`.github/copilot_from_skills.go`) when coming back.

To apply rules globally across all repositories in JetBrains IDEs,
go to `Settings` > `Tools` > `GitHub Copilot` > `Customizations` > `Global`
and paste the content there (or paste directly to file
`$HOME/AppData/Local/github-copilot/intellij/global-copilot-instructions.md`).

For a single repository, Copilot reads `.github/copilot-instructions.md`.

**Limit:** about 4000 characters before content may be truncated.
