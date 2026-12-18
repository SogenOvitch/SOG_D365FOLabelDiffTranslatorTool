# LabelDiffTool

A Windows desktop tool for comparing **D365 F&O label files** side by side, spotting the labels
missing from each side, and filling the gaps with free machine translation.

## Demo

![alt text](screenshots/step1.png)
![alt text](screenshots/step2.png)
![alt text](screenshots/step3.png)

## Features

- **Open any number of files** (`*.label.txt`). A file is identified by its full path, so the same
  file can't be opened twice.
- Pick a **Source** and **Target** from dropdowns to diff any pair side by side; a **⇄** button
  swaps them, and clicking a file in the list sets it as the target.
- Compare by label id (ids compared ignoring case, as Visual Studio does) and **highlight labels
  missing** from either side. Filter with **Gaps only** and/or **Needs saving only**.
- Language per file, with a manual override: the `<Language>` of the label file's descriptor when the
  file sits in a model (`…\AxLabelFile\LabelResources\<lang>\`), else auto-detected from the file
  name (`Foo.fr-FR.label.txt` → `fr-FR`).
- Translate using a **free** engine (GTranslate — Google/Bing/Yandex/Microsoft web endpoints, no API
  key). Four scopes:
  - selected label(s) → the side that lacks each,
  - selected label(s) → every other open file,
  - whole file → the target,
  - whole file → every other open file.

  Select multiple rows with **Ctrl/Shift-click** (like File Explorer) to translate them in one go.
- **Edit any translation inline** — double-click a Source/Target cell (or press F2) to fix its text.
  A hand-edit is treated as reviewed (no longer flagged machine-translated) and marks the file
  unsaved. **Clearing a cell to empty removes that label**, so it reads as *missing* again and can be
  re-translated — handy for redoing a bad translation from scratch.
- **Reload** a file from disk, **Save** per file or **Save all** — always confirming each path.
- **Unsaved-changes protection**: reloading, closing a file, or quitting the app prompts to
  save / discard / cancel when there are pending translations. The status bar shows which files
  still need saving.
- A built-in **dark theme**.

### Copy rule (important)

When a label is copied from one file into another, the **label id is preserved exactly**, only the
**text is translated**, and the **description (` ;` line) is carried over verbatim** — it is never
translated. Machine-translated labels are flagged until saved.

Files are always **saved exactly as Visual Studio's label editor saves them**: sorted by label id,
ignoring case (the same order shown in the grid, so filled-in labels are never just appended at the
end), UTF-8 with BOM, CRLF, each description on a ` ;Description` line. Lines that hold no label —
a comment above the first label, a blank line — are not kept; Visual Studio drops them too. Reading
is as tolerant as Visual Studio's: with or without BOM, descriptions starting with `;` or `#`.

The label file format, ids and languages come from the
[`D365KnowledgeBase.Labels`](https://www.nuget.org/packages/D365KnowledgeBase.Labels) NuGet package.

## Structure

```
LabelDiffTool/
├─ src/
│  ├─ LabelDiffTool.Core/     File model, comparison, translation (no UI; N-file capable)
│  └─ LabelDiffTool.App/      WPF UI (MVVM); dark theme, settings and window placement from WpfKit
├─ tests/
│  └─ LabelDiffTool.Tests/    xUnit tests (parser, comparer, writer, batcher, translation service)
└─ samples/                   Example EN/FR label files
```

Both the comparison core and the UI are **N-file capable**.

## Translation batching

"Translate all missing" would otherwise fire one request per label and hit the free endpoint's rate
limits. Instead `TranslationBatcher`:

1. Packs labels into chunks whose joined length stays **≤ 3000 characters**.
2. Sends each chunk as **one** newline-joined request.
3. **Verifies** the response has the same number of lines; if not, it safely **falls back** to
   translating that chunk one label at a time — so a mangled delimiter can never write a translation
   onto the wrong label id.

Requests run with bounded concurrency and per-request retry/back-off.

## Build & run

```powershell
dotnet build
dotnet run --project src/LabelDiffTool.App
dotnet test
```

Requires the **.NET 8 SDK** with the Windows desktop workload (WPF).

`.\publish.ps1` builds `publish\single\LabelDiffTool.App.exe`: one self-contained file (win-x64) that runs without .NET
installed, plus the same as a zipped folder for machines that block programs unpacking to `%TEMP%`.

The dark theme comes from the [WpfKit](https://www.nuget.org/packages/WpfKit) package, shared with the author's other
WPF tools. The window opens where it was closed, at the same size, maximized or not (kept in
`%APPDATA%\LabelDiffTool\settings.json`; a monitor that is gone opens it centred).

## Swapping the translation engine

`ITranslationService` is the seam. `App.xaml.cs` wires up `GTranslateService`; replace it with a
LibreTranslate-backed implementation (self-hosted, more robust) without touching the UI or the
comparison logic.

## License

Released under the [MIT License](LICENSE).
