---
name: unity-flow
description: Use for feature or system work in a Unity project - new managers or systems, scenes, prefabs, UI, editor tools, or refactors across several files. Sizes the task first, asks only decisive questions (in one batch), tests logic test-first, verifies scenes and UI in play mode through the editor, and ends with one independent review. Not for one-line fixes, questions about existing code, Unity API lookups alone (unity-docs), suspected engine bugs alone (unity-changelog) or pure editor/build control (unity-cli).
---

# unity-flow

A lean build loop for Unity work: think before building where it matters, prove what you built, keep
tokens low. Project rules (`CLAUDE.md`: assemblies, docs, commit approval, board) always win over this
skill.

## 0. Companions are optional

The skill works on its own. Use a companion when it is available (listed in the skills list or the
tools list), otherwise take the fallback. Never stop or ask the user to install something because a
companion is missing.

| Companion | Use it for | Without it |
|---|---|---|
| `unity-docs` skill | any Unity / package API detail you are not certain of | check the member in the editor (`script_eval` with `dry-run`, or reflection), or read the package source in `Library/PackageCache/` |
| `unity-changelog` skill | a failure that traces into UnityEngine / UnityEditor / package code | read the package's `CHANGELOG.md` in `Library/PackageCache/`, report it as a suspected engine issue |
| Unity MCP tools (`mcp__unity-editor-mcp__*`) | compile, tests, scenes, play mode | `unity-cli`; else batch mode `-executeMethod` with the editor closed; else give the user exact editor steps |
| Token Optimizer plugin | archived large results, checkpoints | keep outputs small yourself; after a compaction, restate the plan in chat |
| `kanboard` skill | board status and comments | mention what to update on the board in the final message |

## 1. Size the task (first action, tell the user in one line)

| Size | Signs | Flow |
|---|---|---|
| **S** | one file or an obvious path | build → test → verify → report |
| **M** | several files, one or two real decisions | read → one message with decisions + plan → build → verify → review |
| **L** | new system, interface between assemblies, architecture | as M, plus a design note (`references/design-note.md`, max one page, in the project's `docs/specs/`) |

The user can override ("just do it" = S). If the work grows mid-task, say so and step up.

## 2. Before building (M / L)

- **Read first:** project `CLAUDE.md`, `index.md`, the relevant design-doc sections, the code you will
  touch. Never ask what the project already answers or re-open what the user decided.
- **Ask only what changes the result**, all in one message (`AskUserQuestion`, max 4 questions), each with
  your recommendation first. Everything else you decide yourself and state as a proposal.
- **Plan in chat, 5–10 lines:** files, type and method names, the Unity APIs you will rely on, what gets
  a test, what gets a play-mode check. Confirm uncertain APIs now (`unity-docs`), not after the compile
  error. No separate plan file. Wait for the OK on M/L.
- **L only:** write the design note, then optionally one fresh agent reads it as "the builder" and returns
  only the questions it would have to guess on. Bring the ones only the user can answer back in one
  message.

## 3. Build

- **Logic is test-first.** Write the test, run it, watch it fail for the right reason, implement, run it
  green. EditMode for plain logic; PlayMode when it needs the frame loop (OnEnable/Start, coroutines,
  DontDestroyOnLoad, scene loading).
- **Make decisions testable:** pull branching out of MonoBehaviours and editor callbacks into small static
  or plain C# methods and test those without play mode.
- **Unity API from the docs, not from memory** whenever a member, signature or version detail is not
  certain (`unity-docs`, or the fallback in section 0).
- **Scenes, prefabs, UI, project settings only through the editor**, never by editing YAML. Changes to
  third-party prefabs go into a prefab variant. Recipes: `references/unity-verification.md`.
- **Check these Unity edge cases** for anything you add:
  - second request while an async load/unload runs; call when nothing is loaded or configured
  - scene not in the build list, wrong active build profile
  - lifecycle order across objects; Unity callbacks in base classes must be `protected virtual`
    (a private `OnEnable` is silently skipped when a subclass declares its own)
  - editor vs player: `#if UNITY_EDITOR`, `EditorOnly` tag, dev shortcuts that must not ship
  - multi-scene editing, domain reload and static state
  - assets referenced from git-ignored folders (e.g. `Assets/TextMesh Pro/`)

## 4. Verify (evidence, not claims)

- Compiles clean; console shows no new errors or warnings.
- Full EditMode and PlayMode suites green, not only the new tests.
- Scene / UI work: scripted play-mode checks (query state after the action, frames later), one
  screenshot when the look matters.
- **A failure or warning that comes from Unity or package code** (stack trace through UnityEngine /
  UnityEditor / `Library/PackageCache`, import or validation errors after adding a package): check
  `unity-changelog` before debugging it yourself.
- Report what was checked and how. A step you could not verify is named as open, not as done.

## 5. Review (M / L)

- One fresh reviewer agent with `references/review-brief.md`: paths instead of pasted content, the
  design note if any, 3–5 focus cases your tests do not cover.
- Critical / important findings: reproduce with a failing test, fix, rerun the suites. Re-grade by the
  effect on a real user, not by the reviewer's label.
- Minor findings: list them in the final message, do not fix unasked.

## 6. Finish

- Sync docs as the project's `CLAUDE.md` demands (symbol index, design docs, component list).
- Commit: if the project requires approval, propose the message and wait; remind to close Unity before
  git operations that move the working tree.
- Board: update it if the project uses one (`kanboard`, see section 0).
- Final message: what was built, how it was verified, the decisions you made with their risk, deferred
  minors, what is still open (e.g. device test).

## 7. Token discipline

Always:
- Read narrowly: `Grep`, `offset`/`limit`; do not re-read whole files you already read unless they changed.
- Keep tool results small: tests with `mode`/`filter` while iterating and the full suite once; console
  only `warn`+ and only new entries; screenshots at reduced resolution.
- No ledger or progress files; the plan lives in chat (and in the design note on L).
- At most one review agent per change (plus the optional builder check on L).
- Between tool calls, at most one short line of narration.

With Token Optimizer installed:
- Unchanged files come back as an outline on re-read; read a range if you need the text.
- Large results get archived; read them back through `measure.py expand <id>` piped into a filter
  (e.g. only the summary). An identical MCP call after archiving is blocked, so do not just repeat it.
- It checkpoints before compaction and before agent calls; after a compaction, continue from
  `git status`, the plan in chat and `resume-checkpoint`.
