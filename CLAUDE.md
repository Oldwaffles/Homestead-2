# Homestead

Arma 3 mod. Start with `README.md` (folders, build, tests, lessons learned), `PLAN.md` (what each stage holds, new ideas go there) and `PLAYTEST.md` (what the user found).

## Working together

- **New session for each stage.** At the end of a stage, bring `README.md` and `PLAYTEST.md` up to date and suggest a fresh session: long chats use up Matt's weekly limit.
- **Preview first for anything judged by eye or ear** (animations, models, sounds). Show two or three rough versions, or ask for a clip of what Matt has in mind, and finish the one Matt picks.
- **Agree on "done" first.** Before building a stage, write a short list of what it must do and get Matt's yes. Playtest notes come back in one batch.
- **Short test reports.** Run every test as usual, but print only the failures, errors and a count of passes. Read the full log only for something that failed.

## Checking code

After changing a script or `config.cpp`, run `powershell -ExecutionPolicy Bypass -File tools/check.ps1` (HEMTT, a few seconds). It decides whether code is valid, not the local model. Run it on anything the local model drafted too. It can't find logic faults: the tests do that.

## Change history

The folder is a Git repository on this PC only: no remote, never push it anywhere. Commit after each working step (checked and tested), with a message that says what changed for the player. Private keys, `build/`, HEMTT and Material Maker are left out by `.gitignore`. If `git` isn't found, refresh PATH from the user's environment variables.

## Local offloading

Do this automatically, without asking each time. PowerShell 7 (`pwsh`) is not installed here, so use:

    powershell -ExecutionPolicy Bypass -File tools/ask-local.ps1 -Prompt "..." [-FilePath one/file]

- **Offload routine boilerplate** to the local `qwen3:14b`: `config.cpp` / `CfgVehicles` / `CfgWeapons` entries, stringtables, formatting of those. Pass only the one relevant file, never a folder.
- **Review** what comes back briefly, then apply it cleanly. It never edits files itself. Its syntax findings are only hints: in the first test it called a working file (`fn_boxes.sqf`) broken, so check each one before changing code.
- **Two strikes:** if it gets an Arma 3 quirk wrong twice, or times out, stop offloading that task and do it directly.
- **Not SQF:** tested 31 Dec 2026 on the same jobs, `qwen3:14b` and `gpt-oss:20b` each got config entries and stringtables right 4 times of 4, but only 1 of their 8 SQF drafts compiled, and that one did not work. Qwen stays because it loads in 32 s; `gpt-oss:20b` takes 104 s, longer than `ask-local.ps1` waits.
- **Never offload:** multi-file refactors, RPT crash debugging, locality issues, `model.cfg` skeletons.
- **Free the graphics card first:** whenever the user mentions playtesting, launching Arma 3 or opening Blender, and before our own hidden test games or `build.ps1 -Models`, run `tools/ask-local.ps1 -Unload`.
- Exit code 1 means no usable answer. If Ollama isn't running, do the task directly.
