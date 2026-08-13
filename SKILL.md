---
name: ghostty-codex-tabs
description: Launch one or more Codex agents in new Ghostty tabs on macOS and pass each agent a task prompt. Use when the user asks to start Codex in Ghostty, open agent sessions in Ghostty tabs/windows, run parallel Codex agents, delegate work to Codex via Ghostty, or asks what prompt to give an agent to launch background Codex sessions.
---

# Ghostty Codex Tabs

Use this skill to turn a human request like "запусти три Codex-агента в Ghostty" into visible Ghostty tabs running `codex exec`.

## Workflow

1. Clarify only if the task list is ambiguous. Otherwise infer sensible tab names and prompts.
2. Create one prompt file per Codex session, usually in `/tmp/ghostty-codex-prompts/`.
3. Run the bundled launcher:

```bash
~/.agents/skills/ghostty-codex-tabs/scripts/ghostty-codex-tabs \
  --cwd "$PWD" \
  --tab "Short task name" /tmp/ghostty-codex-prompts/task-1.md
```

Add `--search` when the Codex session must browse. Add more `--tab <title> <prompt-file>` pairs for parallel sessions.

4. Tell the user which tabs were launched and where live logs/final messages will be written. The script prints:
   - run scripts: `/tmp/ghostty-codex/*.sh`;
   - live JSONL logs from `codex exec --json | tee`: `/tmp/ghostty-codex/*.jsonl`;
   - final messages from `codex exec -o`: `/tmp/ghostty-codex/*.out`.
5. Monitor progress with `ps`, live JSONL logs, final `.out` files, and changed target files when asked. Do not assume completion just because the Ghostty tab exists.

## Prompt Shape

Each launched Codex agent should get a self-contained task prompt:

```text
Ты отдельная Codex-сессия в общей рабочей директории: /abs/path.
Ты не один в кодовой базе: не откатывай чужие изменения и редактируй только явно назначенные файлы.

Задача:
...

Контекст прочитать:
- ...

Что сделать:
- ...

Ограничения:
- ...

Финальный ответ:
- перечисли измененные файлы;
- дай 3-5 ключевых выводов;
- укажи, что не удалось проверить.
```

For code-change agents, assign a disjoint write scope. For read-only research, ask the agent to write a specific output file or final-message file.

## Examples

User request:

```text
Запусти в Ghostty три Codex-сессии: VK Video rules, competitive map, case inventory.
```

Agent action:

```bash
mkdir -p /tmp/ghostty-codex-prompts
$EDITOR /tmp/ghostty-codex-prompts/r004-vk.md
$EDITOR /tmp/ghostty-codex-prompts/r005-competitors.md
$EDITOR /tmp/ghostty-codex-prompts/r006-cases.md

~/.agents/skills/ghostty-codex-tabs/scripts/ghostty-codex-tabs --search \
  --cwd "$PWD" \
  --tab "R004 VK" /tmp/ghostty-codex-prompts/r004-vk.md \
  --tab "R005 competitors" /tmp/ghostty-codex-prompts/r005-competitors.md \
  --tab "R006 cases" /tmp/ghostty-codex-prompts/r006-cases.md
```

If the user asks "какой промпт дать?", answer with a natural-language instruction such as:

```text
Запусти через $ghostty-codex-tabs новую вкладку Ghostty с Codex. Дай ей отдельный prompt-файл, назови вкладку "R004 VK", включи web search и попроси агента сделать research/vk-video-platform-notes.md. Следи по output-файлу в /tmp/ghostty-codex.
```

## Notes

- Requires Ghostty 1.3+ on macOS with AppleScript enabled.
- macOS may ask for Automation permission for the controlling terminal/app.
- The launcher uses `codex -a never --sandbox danger-full-access exec --json`; prompts must explicitly bound write scope.
- For live progress, inspect `/tmp/ghostty-codex/<timestamp>-<tab>.jsonl` with `tail -f`, `jq`, or `rg`.
- `tgcli` commands should still be run sequentially by the main agent unless the user explicitly accepts lock risk.
