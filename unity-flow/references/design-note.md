# Design note template (size L only, max one page)

Save as `docs/specs/YYYY-MM-DD-<topic>-design.md` in the project, unless the project says otherwise.
Write it in the project's doc language. It records decisions; the code and the design docs (TDD/GDD)
stay the source of truth once built.

```markdown
# Design: <topic>

Date · Work package · Owner

## Intent
Why this is built and for whom (2–4 lines).

## Goals / non-goals
- Goal ...
- Not in this change: ...

## Constraints
Assemblies, platforms, licences, project invariants that apply.

## Approaches
| | Approach | Trade-off | Decision |
|---|---|---|---|
| A | ... | ... | chosen (who, date) |
| B | ... | ... | rejected |

## Design
Scene / object layout, types and their jobs, data flow, edge-case behaviour that is decided.
Mark your own calls as "(builder's call)" and the user's as "(confirmed by <name>, <date>)".

## Tests and checks
What gets automated tests, what gets play-mode checks, what needs the device.

## Docs to update
Which sections of TDD / GDD / index / component list change.

## Left to the builder
Names, layout details and other choices that do not change the result.
```
