---
name: memory-lancedb-pro-installer
description: Install, repair, migrate, and verify the memory-lancedb-pro OpenClaw plugin on a new machine. Use when a user wants to install memory-lancedb-pro, reuse the setup on another computer, fix embedding model errors, fix vector-dimension mismatches, or turn a half-working LanceDB Pro memory setup into a stable write+recall workflow.
---

# memory-lancedb-pro-installer

Use this skill when the user wants a repeatable setup for `memory-lancedb-pro` across machines, or when an existing install is present but not actually working.

Keep the workflow practical:
- verify current state first
- fix the smallest real blocker
- validate write + recall at the end
- preserve backups before destructive repair steps

## When this skill applies

Trigger on requests like:
- "install memory-lancedb-pro"
- "set up this memory plugin on another computer"
- "why is memory-lancedb-pro not storing anything"
- "memory-lancedb-pro can store but not recall"
- "404 model nomic-embed-text not found"
- "vector dimension mismatch"
- "make this memory plugin reusable on my other Mac"

## Core outcome

The setup is only considered complete when all of these are true:
1. plugin is registered
2. memory storage works
3. memory recall works
4. a repair/backup note exists if any destructive reset was needed

## Workflow

### 1) Verify current state

Run these first:

```bash
openclaw config get plugins.load.paths
openclaw config get plugins.slots.memory
openclaw config get plugins.entries.memory-lancedb-pro
openclaw status
openclaw memory-pro stats
```

Check for:
- plugin path exists
- `plugins.slots.memory` points to `memory-lancedb-pro`
- plugin entry is enabled
- memory is listed in status

If the plugin is not present at all, follow the install steps in `references/install-and-config.md`.

### 2) Check the actual runtime blocker

Use logs, not guesses:

```bash
openclaw logs --plain --limit 200
```

Common blockers:
- missing embedding model
- disabled auto-capture / auto-recall
- vector dimension mismatch from an old table schema
- retrieval thresholds too aggressive for short Chinese memories

Read `references/troubleshooting.md` and follow the matching branch.

### 3) Fix config safely

Typical working config uses:
- Ollama-compatible embedding endpoint
- `nomic-embed-text`
- auto-capture on
- auto-recall on
- management tools on

Use the example in `references/install-and-config.md`.

If changing config directly in `~/.openclaw/openclaw.json`:
- back up first if making broad changes
- restart gateway after changes

```bash
openclaw gateway restart
```

### 4) Repair embedding model issues

If logs show:
- `404 model "nomic-embed-text" not found`

Then install the model:

```bash
ollama list
ollama pull nomic-embed-text
```

Re-test after the pull completes.

### 5) Repair broken / mismatched database schema

If logs show either:
- `Vector dimension mismatch`
- `No vector column found to match with the query vector dimension`

then the current LanceDB table/schema is not compatible with the configured embedding dimensions.

Before resetting anything:
- back up the current DB directory
- keep timestamped backup names

See `references/schema-repair.md`.

### 6) Validate with a real memory

Do not stop at `status`.
Use a real test such as:
- `老板不吃榴莲。`

Validate both write and recall:

```bash
# store
memory_store(category="preference", importance=0.9, text="老板不吃榴莲。")

# list / stats
memory_list(category="preference", limit=20)
memory_stats()

# recall
memory_recall(category="preference", limit=5, query="不吃榴莲")
memory_recall(category="preference", limit=5, query="老板不吃什么")
```

Success means the memory is stored and both recall queries return it.

### 7) Clean noisy memories if needed

During repair, the plugin may capture raw chat traces like:
- "记住我不吃榴莲"
- assistant acknowledgements
- sender metadata fragments

If so, keep the normalized preference memory and forget the noisy `other` records.

Use:
- `memory_list(category="other")`
- `memory_forget(memoryId=...)`

## Files to read when needed

- Installation and known-good config: `references/install-and-config.md`
- Troubleshooting matrix: `references/troubleshooting.md`
- Schema reset / backup procedure: `references/schema-repair.md`
- Validation checklist: `references/validation.md`

## Bundled automation

- `scripts/install.sh` — conservative bootstrap script for a fresh machine. It:
  - wires `plugins.load.paths`
  - sets `plugins.slots.memory`
  - writes the known-good plugin config
  - pulls `nomic-embed-text` with Ollama
  - restarts the OpenClaw gateway

Use it when the user wants the fastest path on another machine and the plugin directory already exists at `~/.openclaw/workspace/plugins/memory-lancedb-pro`.

## Important guardrails

- Prefer the smallest repair that restores correctness.
- Back up LanceDB directories before resets.
- Do not claim success until recall works, not just storage.
- If GitHub upload is requested, package the skill directory cleanly and push only the skill files.
