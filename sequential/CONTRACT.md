# Sequential language-base contract

This folder is a **language-base**: generative sequences humans use to collaborate on what they want from LLMs. It is not an architecture diary of the codebase, and it is not executable code.

## Purpose

- Express intent as ordered generative sequences (like origami folding instructions).
- Keep **current** requirements at HEAD; use **git** for history.
- Prompt LLMs from threads and bundles; refine sequences when human requirements evolve.

## Non-goals

- Do not document everything that happens in the code.
- Do not rewrite sequences into “as implemented” postmortems.
- Do not use append-only “delta sequences” to describe changes to earlier sequences—edit the living sequence instead.

## Core constructs

| Construct | Where it lives | Notes |
|-----------|----------------|--------|
| Thread | `sequential/threads/{order:03d}-{id}.md` | Unit of work and collaboration. One open file ≈ “working on this.” Filename prefix sorts by fabric order; `id` is the stable slug. |
| Generative sequence | `##` block inside a thread | Stable `id` in `<!-- seq:id -->`. Numbered steps only. |
| Bundle | Optional `bundle:` field on a sequence | Shared id groups sequences that travel together as a prompt pack. Document order within the thread is the bundle order. |
| Taxonomy | `sequential/taxonomies.yml` + per-block fields | Vocabulary for `status`, `context`, etc. |

## Authoring unit: the thread

- Write in the **current thread file** (often Genesis first).
- Strand order = **document order** of sequence blocks. Reorder by cut/paste.
- Structure **unfolds**: when a thread grows too large, extract blocks into a new thread file and leave markdown links to `@thread:…` / `@seq:…` at the hinge.
- Bundles **emerge**: when sequences must stay together for prompting, give them the same optional `bundle:` id.

Do **not** default to one file per sequence. That destroys the shared “working on something” context.

### Thread filenames

Thread files use a zero-padded numeric prefix so IDE listings match fabric order:

```text
sequential/threads/{order:03d}-{id}.md
```

Examples: `000-genesis.md`, `003-operations.md`, `044-orphans.md`.

| Field | Role |
|-------|------|
| Filename prefix (`000`) | Sort key in the folder listing |
| Frontmatter `order:` | Integer mirroring the prefix (e.g. `0`, `3`, `44`) |
| Frontmatter `id:` | Stable slug identity (never includes the numeric prefix) |
| Frontmatter `parent:` | Parent thread’s **slug** `id`, not its filename |
| `@thread:` link label | Slug `id` |
| Link href | Prefixed filename, e.g. `./012-circular-repeater.md` |

**Canonical order** is Sequential’s fabric walk: depth-first pre-order from Genesis (siblings ordered by strand-anchor position), then the Orphans fabric. Re-assign order with `tmp/renumber_thread_files.rb` after inserting or moving threads mid-tree; that script renames files and rewrites `./NNN-slug.md` hrefs while leaving `@thread:` labels and `id`/`parent` unchanged.

## Sequence block shape

```markdown
<!-- seq:example-id -->
## Example title

bundle: optional-prompt-pack-id
intent: One clear sentence for what this sequence brings into being.
status: seed
status_date: 2026-07-29
context: [vision]

1. First atomic step.
2. Next step, building on the previous.
3. Related work continues in [@thread:other-thread](./012-other-thread.md).
```


Optional fields: `bundle` (when present, place it before `intent`), `status`, `status_date` (ISO `YYYY-MM-DD`, the date the current `status` was set), `context`, and during migration `legacy_public_id: …`.

When `status` changes, update `status_date` to that day.

### New sequence stub

When adding a sequence to the current thread, insert:

```markdown
<!-- seq:kebab-case-id -->
## Title

intent: 
status: seed
status_date: 

1. 
```

Mint `id` from the title (kebab-case). Keep it stable if the title later changes.

### Bundles

A bundle is not a separate block. It is an optional `bundle: <id>` metadata field on each member sequence.

- Sequences that share the same `bundle:` id form one prompt pack.
- **Order** = document order of those sequences in the thread (and across threads only if you deliberately keep the same id — prefer co-locating members).
- Omit `bundle:` when a sequence stands alone.

## Mentions

Write mentions as **markdown links** so the IDE can navigate them. Keep the `@kind:id` label as link text.

| Kind | Same thread | Other thread / file |
|------|-------------|---------------------|
| Sequence | `[@seq:id](#heading-slug)` | `[@seq:id](./NNN-thread-id.md#heading-slug)` |
| Thread | — | `[@thread:id](./NNN-id.md)` |

Heading slugs follow normal Markdown rules (usually the `##` title, lowercased, punctuation stripped). Prefer titles whose slug matches the stable `id` when practical.

- Thread fabric is **derived** from these links (and from `parent:` in thread frontmatter when present).
- Put thread branch links under the sequence in a **`### Linked Threads`** section (not as numbered steps):

```markdown
1. Last generative step.

### Linked Threads

- [@thread:child-thread](./012-child-thread.md)
```


- Optional migration-only notes may live under `sequential/changelog/`.

## Quality bar (generative)

Sequences should be **atomic, clear, continuous, dependent, limited in scope**, and yield a felt sense of **wholeness** when followed.

## When LLMs may edit `sequential/`

**Expected:** during an implementation session, if the human refines, changes, or clarifies requirements, update the relevant living sequence(s) in the same change set (or immediately after) so HEAD matches the ask.

**Forbidden:**

- Narrating what the code does now
- Bulk “sync docs to code”
- Inventing product intent without human direction
- Pure engineering work with no change to the ask (bugfix, rename, tests, performance) → leave `sequential/` alone

### End-of-session checklist (agents)

1. Did the human’s requirements evolve?
2. If yes — patch the smallest relevant sequence/thread blocks; preserve generative quality.
3. If no — do not touch `sequential/`.

## Taxonomies

See [`taxonomies.yml`](taxonomies.yml). Use the agreed keys/values in sequence metadata (`status`, `context`, …). Do not invent ad-hoc taxonomy labels without updating that file.

## Changelog (migration archaeology)

[`changelog/`](changelog/) holds **frozen** import notes (e.g. old Sequential ThreadNode edges). It is not the living language-base. After migration notes are captured, do not keep growing changelog as a substitute for editing living threads.

## Prompting workflow

1. Open the relevant thread (shared context).
2. Copy an ordered slice of sequences into the LLM prompt — often all sequences that share a `bundle:` id, in document order.
3. Implement.
4. If requirements evolved, patch `sequential/` accordingly; rely on git for history.
