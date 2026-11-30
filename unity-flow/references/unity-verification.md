# Unity verification recipes (Unity MCP)

Read the section you need, not the whole file. Tool names are the Unity MCP tools
(`mcp__unity-editor-mcp__*`). Without them: `unity-cli` offers the same from the shell; without that,
run the same C# as a static editor method in batch mode (`-batchmode -executeMethod Ns.Class.Method`,
editor closed, read the log), or give the user the exact editor steps.

Unsure whether an API used below exists in the project's editor version? Check with `unity-docs` if
installed, else `script_eval` with `dry-run: true` (compile only) or reflection on the type.

## Compile

- `script_recompile` after writing scripts. If it reports `compilationFailed: true` with an empty error
  list, ask `script_recompile_status` once; the first answer can be stale.
- A test referencing a missing type fails at compile time. That is a valid RED step: read the error, make
  sure it is the missing type and not a typo.

## Tests

- EditMode: `test_run` `mode: editor` (synchronous). Use `filter` while iterating, the full suite once at
  the end of the task.
- PlayMode: `test_run` `mode: playmode` **with `async-tests: true`**. Without it the domain reload on
  entering play mode drops the request.
- Large results: iterate with `filter`, run the full suite once at the end. With Token Optimizer the full
  result is archived; read only the summary:
  `python <token-optimizer>/scripts/measure.py expand <id> | python -c "import json,sys; d=json.load(sys.stdin); print(d.get('Summary') or d.get('summary'))"`
  (the hook message names the exact command). Without it, the result arrives inline: look at the summary
  and the failed entries only.
- A test-only MonoBehaviour lives in its own file in the test assembly. Tests reach `internal` members
  through `InternalsVisibleTo` in the assembly's `AssemblyInfo.cs`.

## Scripted play-mode check

1. Open the scene, `editor_playmode_start`.
2. `script_eval`: trigger the action (call the manager, or `button.onClick.Invoke()` for the real UI path).
3. **Next** `script_eval`: query the state (scenes loaded, active scene, state enum, transforms).
   Coroutines and async loads need frames, so never assert in the same call that triggered them.
4. `console_get` `level: warn`, `since: <cursor>`, `since-session: <session>` for the new messages only.
5. `editor_playmode_stop`. Clean up temporary scenes / profile entries you created for the check.

## Building content through the editor

- Scene: `EditorSceneManager.NewScene(EmptyScene, Additive)`, build, `SaveScene(scene, path)`,
  `CloseScene(scene, true)`. The user's open scene stays untouched.
- Wire serialized private fields with `new SerializedObject(component).FindProperty("field")`, then
  `ApplyModifiedPropertiesWithoutUndo()`.
- Prefab variant: `PrefabUtility.InstantiatePrefab(basePrefab)`, change the instance,
  `PrefabUtility.SaveAsPrefabAsset(instance, path)` → asset type `Variant`; destroy the instance.
- Build profile scene list: `AssetDatabase.LoadAssetAtPath<BuildProfile>(path).scenes = ...`,
  `EditorUtility.SetDirty`, `AssetDatabase.SaveAssets()`.
- Package samples: `UnityEditor.PackageManager.UI.Sample.FindByPackage(id, version)` →
  `sample.Import(Sample.ImportOptions.HideImportWindow)`.
- TextMesh Pro Essential Resources: `TMPro.TMP_PackageResourceImporter.ImportResources(true, false, false)`.
  Check the project's `.gitignore`: the GitHub Unity template ignores `Assets/TextMesh*Pro/`.
- Editor-only objects in a scene: parent them under a GameObject tagged `EditorOnly`.
- Before opening another scene, check `scene.isDirty`; do not discard the user's unsaved work.

## Pitfalls seen in practice

- `SceneUtility.GetBuildIndexByScenePath` and `LoadSceneAsync` follow the **active** build profile's scene
  list in the editor. Wrong profile active = "scene not in build".
- `EditorSceneManager.playModeStartScene` persists: set it in `ExitingEditMode`, clear it in
  `EnteredEditMode`, or every later Play starts the wrong scene.
- Hand data from an editor tool to runtime code through `SessionState` (read under `#if UNITY_EDITOR`),
  and erase it after use.
- Unity callbacks (`OnEnable`, `Start`, `OnDestroy`) in a base class: `protected virtual`, subclasses call
  base. Private ones are skipped silently when a subclass declares the same method.
- Errors or warnings from package code (validators, importers, `Library/PackageCache/...` in the stack):
  check `unity-changelog` (or the package `CHANGELOG.md`) before working around them. Example seen: the
  OpenXR Android validation throws a NullReferenceException while the Standalone platform is active.
- Unity may rewrite serialized cache flags when saving an asset (e.g. `m_HasScriptingDefines` in a build
  profile). Check the diff before committing and explain unexpected lines.
- Imported samples can be large (XRI simulator hand recordings ≈ 860k lines of YAML). Mention the size
  before the commit; binaries should go through LFS (`git check-attr filter -- <file>`).
