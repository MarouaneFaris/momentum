# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root — the domain terms, shared by both apps. Definitions only, no implementation details.
- **`CONTEXT-MAP.md`** at the repo root — points to one `CONTEXT.md` per app, holding technical notes (routes, structure, testing, domain rules). Read each one relevant to the topic.
- **`docs/adr/`** — read ADRs that touch the area you're about to work in (system-wide decisions).

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates `GLOSSARY.md` and ADRs lazily when terms or decisions actually get resolved.

## File structure

One glossary for the whole repo, plus one technical notes file per app:

```
/
├── GLOSSARY.md        ← domain terms, shared (created when the first term is settled)
├── CONTEXT-MAP.md
├── docs/adr/          ← system-wide decisions
├── docker/            ← infrastructure (FrankenPHP, MariaDB, Redis)
├── frontend/
│   └── CONTEXT.md     ← React 19 / TypeScript frontend
└── api/
    └── CONTEXT.md     ← Symfony 8 / PHP API
```

When working in `frontend/`, read `frontend/CONTEXT.md`.
When working in `api/`, read `api/CONTEXT.md`.
When working across both (auth flow, API contracts), read both.

Don't create a `GLOSSARY.md` per app or a `GLOSSARY-MAP.md`: words like "workspace" and "invitation" mean the same in both.

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`, or as used in the relevant `CONTEXT.md` if the glossary doesn't have it yet. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal — either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (event-sourced orders) — but worth reopening because…_
