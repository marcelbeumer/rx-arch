# AGENTS.md

Write bash like Go: explicit over clever.

- No magic: no name-based discovery, no namerefs, no dynamic dispatch. Wire
  things up with a visible `case`.
- Don't assume things share structure; each part defines its own behavior.
  Shared helpers are opt-in building blocks.
- Docs describe behavior, not implementation.
- Small functions, comments say why.
