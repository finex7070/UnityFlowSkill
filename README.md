# unity-flow

A compact Claude Code skill for feature and system work in Unity projects. It keeps the parts of a
structured agent workflow that pay off in Unity (decisive questions up front, test-first logic, play-mode
verification through the editor, one independent review) and drops the rest (long plan files, progress
ledgers, worktrees, per-task commits). It is tuned to keep tokens low and works alongside the (optional)
Token Optimizer plugin.

## Layout

```
unity-flow/
├── SKILL.md                      loaded when the skill triggers (~110 lines)
└── references/                   read only when needed
    ├── unity-verification.md     Unity MCP recipes and pitfalls
    ├── review-brief.md           prompt template for the review agent
    └── design-note.md            one-page design template for large tasks
docs/PLAN.md                      why the skill looks like this (German)
install.ps1                       links the skill into ~/.claude/skills
```

## Install

```powershell
.\install.ps1          # junction ~/.claude/skills/unity-flow -> .\unity-flow
.\install.ps1 -Remove  # remove the junction again
```

Start a new Claude Code session afterwards; the skill list is read at session start.

## Requirements

- A Unity project. Project-specific rules (assemblies, docs, commit approval, board) live in the
  project's `CLAUDE.md` and take precedence over the skill.
- Nothing else is required. These companions are used when present, each with a fallback
  ([SKILL.md §0](unity-flow/SKILL.md#0-companions-are-optional)):

| Companion | Role in unity-flow |
|---|---|
| [`unity-docs`](https://github.com/finex7070/UnityDocsSkill) skill | confirms Unity / package APIs while planning, building and reviewing |
| [`unity-changelog`](https://github.com/finex7070/UnityChangelogSkill) skill | checks failures from Unity or package code before debugging them |
| Unity MCP server / `unity-cli` | compile, tests, scene and prefab work, play-mode checks |
| [Token Optimizer](https://github.com/alexgreensh/token-optimizer) plugin | archived large results, read outlines, checkpoints across compaction |
| [`kanboard`](https://github.com/finex7070/KanboardSkill) skill | board status and comments after finished work |
