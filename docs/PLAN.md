# Plan: Skill `unity-flow`

Stand: 30.11.2026 · Grundlage: Erfahrungen aus einer Sitzung in einem VR-Projekt des Studios (VR-Hauptszene, Manager, Rig) mit Superpowers

## Ziel

Ein kompakter, globaler Skill für Feature- und System-Arbeit in Unity-Projekten. Er übernimmt die Teile von Superpowers, die sich gelohnt haben, und lässt den Rest weg:

| Aus Superpowers | Lohnte sich? | In `unity-flow` |
|---|---|---|
| Rückfragen vor dem Bauen (brainstorming) | ja, fand echte Entscheidungen | ja, aber gebündelt in **einer** Nachricht statt Frage für Frage |
| Design-Dokument | bei Architektur ja | nur bei großen Aufgaben, max. ~1 Seite |
| Design-Prüfung durch frischen Agenten (builder check) | ja, 3 Lücken gefunden | optional, nur bei großen Aufgaben |
| Ausführlicher Umsetzungsplan (writing-plans) | nein, ~300 Zeilen Doppelarbeit | ersetzt durch 5–10 Zeilen Plan im Chat |
| Fortschrittsprotokoll, Workspace-Skripte | nein | entfällt (Token Optimizer übernimmt die Checkpoints) |
| Worktrees, Commit pro Aufgabe | nein, passt nicht zu Unity / deinen Regeln | entfällt; Commit-Regeln aus der CLAUDE.md gelten |
| Test zuerst (TDD) | ja, für Logik | ja für Logik; Szenen/Prefabs/UI über Play-Mode-Prüfungen |
| Unabhängige Schlussprüfung | ja, 2 echte Fehler gefunden | ja, ein Reviewer pro mittlerer/großer Änderung |

## Name

Vorschlag: **`unity-flow`**. Kurz, beschreibt den Arbeitsablauf, passt neben `unity-cli`, `unity-docs` und `unity-changelog`.

Alternativen: `unity-build-loop`, `sss-unity-workflow` (betont den Studio-Bezug), `unity-feature`.

## Ort und Geltung

> Umgesetzt: Quelle ist dieses Repo (`UnityFlowSkill`); `install.ps1` verlinkt `unity-flow/` per Junction nach `~/.claude/skills/unity-flow/`. Superpowers wird deinstalliert, die Abgrenzung weiter unten entfällt damit.

- Global unter `~/.claude/skills/unity-flow/`, wie dein `kanboard`-Skill. Gilt damit für alle Unity-Projekte.
- Projektspezifisches bleibt in der jeweiligen `CLAUDE.md`: Assemblies, Doku-Regeln, Board, Commit-Freigabe. Der Skill verweist nur darauf: „Projektregeln haben Vorrang.“

## Aufbau

```
unity-flow/
├── SKILL.md                         ~120–150 Zeilen, wird bei jedem Auslösen geladen
└── references/                      nur bei Bedarf gelesen
    ├── unity-verification.md        MCP-Rezepte und Fallstricke
    ├── review-brief.md              kompakte Vorlage für den Reviewer-Agenten
    └── design-note.md               1-Seiten-Vorlage für große Aufgaben
```

### SKILL.md, Inhalt

**Frontmatter / Auslöser** (englisch, wie deine anderen Skills):
> Use for feature or system work in a Unity project: new managers or systems, scenes, prefabs, UI, editor tools, refactors across several files. Sizes the task, asks only decisive questions, tests logic first, verifies scenes in play mode, ends with one independent review. Not for one-line fixes, questions about the code, Unity API lookups (unity-docs) or suspected engine bugs (unity-changelog).

**1. Größe bestimmen** (erste Handlung, eine Zeile an den Nutzer)

| Größe | Kennzeichen | Ablauf |
|---|---|---|
| S | eine Datei, Weg klar | direkt bauen, Test, Prüfung, fertig |
| M | mehrere Dateien, 1–2 Entscheidungen | erst lesen, dann **eine** Nachricht mit Entscheidungen + Plan (5–10 Zeilen), nach OK bauen, Schlussprüfung |
| L | neues System, Schnittstelle zwischen Assemblies, Architektur | wie M, plus Design-Notiz (max. 1 Seite) in `docs/specs/`, optional Design-Prüfung durch einen Agenten |

Der Nutzer kann die Größe überstimmen („mach einfach“ = S).

**2. Vor dem Bauen (M/L)**
- Erst lesen: Projekt-`CLAUDE.md`, `index.md`, die betroffenen TDD-Abschnitte, den Code. Nichts fragen, was dort steht.
- Fragen nur, wenn die Antwort ändert, was gebaut wird. Alle in einer Nachricht (`AskUserQuestion`, max. 4), jeweils mit Empfehlung.
- Eigene Annahmen offen als Vorschlag nennen, statt sie still zu treffen.
- Plan im Chat: Dateien, Namen/Signaturen, was getestet wird, was im Play Mode geprüft wird.

**3. Bauen**
- Logik: Test zuerst, Fehlschlag ansehen, dann implementieren. EditMode für reine Logik, PlayMode bei Lebenszyklus (OnEnable/Start, Coroutines, DontDestroyOnLoad).
- Entscheidungen aus MonoBehaviours und Editor-Callbacks in kleine statische Funktionen ziehen, damit sie ohne Play Mode testbar sind.
- Szenen, Prefabs, UI, Projekteinstellungen nur über den Editor (MCP `script_eval` oder `unity-cli`), nie YAML von Hand. Prefab-Änderungen an Fremd-Assets als Prefab-Variante.
- Unity-Checkliste für Randfälle (aus der Sitzung abgeleitet):
  - doppelte Eingabe während asynchroner Vorgänge
  - Aufruf, wenn nichts geladen / nichts konfiguriert ist
  - Szene nicht in der Build-Liste, falsches aktives Build-Profil
  - Lebenszyklus-Reihenfolge über mehrere Objekte, private Unity-Callbacks in Basisklassen
  - Editor vs. Player (`#if UNITY_EDITOR`, `EditorOnly`-Tag, Dev-Abkürzungen im Release)
  - Multi-Scene-Editing, Domain Reload / statische Felder
  - Asset-Referenzen auf gitignorierte Ordner (z. B. TMP)

**4. Prüfen** (Nachweis statt Behauptung)
- Kompiliert ohne Fehler, Konsole ohne neue Warnungen/Fehler.
- EditMode- und PlayMode-Suite komplett grün.
- Szenen-/UI-Arbeit: gescriptete Play-Mode-Prüfungen (Zustand per `script_eval` abfragen), bei Optik ein Screenshot.
- Was geprüft wurde, steht kurz in der Abschlussmeldung.

**5. Schlussprüfung (M/L)**
- Ein frischer Reviewer-Agent, Brief aus `references/review-brief.md`: Pfade statt Inhalte, Spec/Plan-Stelle, 3–5 Fokuspunkte (Randfälle, die die Tests nicht abdecken).
- Kritisch/Wichtig: mit Test beheben, der vorher fehlschlägt. Kleinigkeiten nur auflisten, nicht beheben.

**6. Abschluss**
- Doku nach den Regeln der Projekt-`CLAUDE.md` nachziehen.
- Commit vorschlagen, nicht ausführen, wenn das Projekt Freigabe verlangt; auf geschlossenes Unity hinweisen.
- Board über den `kanboard`-Skill aktualisieren, falls das Projekt eins nutzt.
- Abschlussmeldung: was gebaut wurde, was geprüft wurde, eigene Entscheidungen mit Risiko, zurückgestellte Kleinigkeiten.

**7. Sparsam mit Tokens, abgestimmt auf Token Optimizer**
- Dateien gezielt lesen (Grep, `offset`/`limit`). Unveränderte Dateien liefert Token Optimizer nur noch als Gliederung, also nicht erneut komplett lesen.
- MCP-Ausgaben klein halten: `test_run` mit `mode`/`filter`, `console_get` mit `level=warn` und `since`-Cursor, Screenshots mit `max-resolution`.
- Große Ergebnisse werden archiviert: mit `measure.py expand <id>` plus Filter (z. B. nur die Summary) nachlesen. Ein identischer MCP-Aufruf nach einer Archivierung wird blockiert, deshalb nicht einfach wiederholen.
- Kein eigenes Protokoll: Token Optimizer setzt Checkpoints vor Kompaktierung und vor Agent-Aufrufen; nach Kompaktierung mit `git status` und `resume-checkpoint` weitermachen.
- Höchstens ein Agent pro Änderung (plus optional einer für die Design-Prüfung bei L), jeder Agent-Aufruf löst einen Checkpoint aus.
- Zwischen Tool-Aufrufen höchstens eine kurze Zeile Kommentar.

**8. Zusammenspiel**
- `unity-docs` für API-Fragen, `unity-changelog` bei Verdacht auf Engine-Bugs, `unity-cli` für Editor-/Build-Steuerung, `kanboard` fürs Board, `/code-review` als Alternative zum eigenen Reviewer.
- Superpowers-Prozess-Skills (brainstorming, writing-plans, executing-plans, subagent-driven-development, using-git-worktrees) in Unity-Projekten nicht zusätzlich laden, außer der Nutzer verlangt sie.

### references/unity-verification.md

Rezepte, die in der Sitzung funktioniert haben, je 3–8 Zeilen:
- Neu kompilieren und Fehler lesen (`script_recompile`, bei `compilationFailed` ohne Fehlerliste den Status nachfragen).
- PlayMode-Tests nur asynchron (`async-tests: true`), EditMode synchron.
- Gescriptete Play-Mode-Prüfung: Play starten, Aktion per `script_eval`, Zustand im nächsten Aufruf abfragen (Coroutines brauchen Frames), Konsole mit Cursor lesen, Play stoppen.
- Szene / Prefab-Variante / UI per `script_eval` anlegen (Grundgerüst), Build-Profil-Szenenliste über `BuildProfile.scenes` setzen.
- Samples importieren (`Sample.FindByPackage(...).Import`), TMP Essentials (`TMP_PackageResourceImporter.ImportResources`).
- Fallstricke: Build-Index folgt dem **aktiven** Build-Profil; `playModeStartScene` vor dem Play setzen und danach löschen; `SessionState` für Übergaben vom Editor an die Laufzeit; Unity-Callbacks in Basisklassen `protected virtual`; `.gitignore`-Vorlagen schließen TMP aus.

### references/review-brief.md

Vorlage für den Reviewer, ~40 Zeilen statt ~150: Was gebaut wurde (3 Zeilen), Pfade zu Spec/Diff, Fokuspunkte, Unity-spezifische Prüfpunkte (Lebenszyklus, Editor/Player, Assembly-Regeln), Ausgabeformat (Kritisch/Wichtig/Klein, mit Datei:Zeile, Urteil), „nur lesen, keine Agents starten“.

### references/design-note.md

1-Seiten-Vorlage: Ziel und Warum, Nicht-Ziele, Rahmenbedingungen, Ansätze (2–3 mit Abwägung, gewählter markiert), Entscheidungen, was dem Umsetzenden überlassen bleibt.

## Abgrenzung zu Superpowers einstellen

Der Superpowers-Startup-Hook erklärt seine Skills für verpflichtend. Deine Anweisungen haben aber Vorrang. Zwei Wege:

1. **Eine Zeile in `~/.claude/CLAUDE.md`** (empfohlen): „In Unity-Projekten `unity-flow` statt der Superpowers-Prozess-Skills verwenden, außer ich verlange sie ausdrücklich.“ Superpowers bleibt für andere Projekte nutzbar.
2. **Superpowers pro Projekt abschalten** über `enabledPlugins` in der `.claude/settings.json` des Projekts. Spart zusätzlich den Startup-Text von Superpowers in jeder Sitzung, nimmt aber auch die Debugging-Skills mit.

## Erfolgskriterien

- `SKILL.md` unter ~150 Zeilen; Referenzen werden nur bei Bedarf gelesen.
- Eine mittlere Aufgabe braucht vor dem Bauen höchstens **eine** Rückfrage-Runde.
- Keine Plan- oder Protokolldateien außer der Design-Notiz bei großen Aufgaben.
- Gleiche Prüfqualität: Logik getestet, Szenen im Play Mode geprüft, ein unabhängiger Review.
- Messbar mit `token-dashboard`: nächste vergleichbare Aufgabe deutlich unter dieser Sitzung (Ziel: etwa halb so viele Tokens).

## Umsetzungsschritte

1. `SKILL.md` schreiben (Inhalt oben, englisch).
2. Die drei Referenzdateien schreiben.
3. Zeile in `~/.claude/CLAUDE.md` ergänzen (nach deiner Wahl zwischen Weg 1 und 2).
4. Testlauf an einer echten, mittleren Aufgabe, z. B. dem Aufbau eines neuen Systems (Architektur → Größe L) oder einer kleineren M-Aufgabe; danach Tokens mit `token-dashboard` vergleichen und den Skill nachschärfen.

Aufwand für 1–3: eine kurze Sitzung, keine Agents nötig.
