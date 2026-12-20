# Buildout Plan — Shafanna Solutions (Maroon B1) — 2026-12-20

Prepared by the DSH build team under Maroon governance. This document records the plan only; it does not change any existing file.

## Repo purpose (one line)

Public website repository for Shafanna Solutions (Maroon register venture B1, Emmanuel Washington's family-named business): governed data and AI platforms, correctness over speed.

## Current state

- Branch `main` at `de82cee` ("Shafanna Solutions public website (Pages workflow, WebP assets, Open Graph)"); one unmerged remote branch, `origin/codex/seo-shafanna-metadata-20261116`.
- Contents: `README.md`, `index.html` (single-page site), `assets/` (WebP imagery, favicon, OG card), `.github/workflows/pages.yml` (GitHub Pages deployment).
- The existing site describes a proposed Black-founded nonprofit with thirteen community services, leadership profiles that assign money-handling roles, a giving/donations section, and a claimed live Pages URL.
- Working tree was clean at the start of this work; originals are untouched by this change.

## Stale claims found (paths only; originals NOT edited)

- `README.md` — nonprofit/services framing; "Live Site" deployment claim.
- `index.html` — nonprofit framing in meta/OG/Twitter descriptions (lines 11, 16, 23) and hero eyebrow (line 1666); entity titles before formation ("Founder & CEO", "Second in Command under the CEO"); money-handling / card-and-spend doctrine claims ("Attorney & Money Handler", "Timothy handles all Shafanna Solutions money", "All Shafanna Solutions funds are handled separately by its attorney"); giving/donations mechanics section; footer money-handling link and status meta.
- `assets/` — community-services imagery (hero, food, kitchen, workshop) that visually supports the stale framing; refreshed in the copy-refresh step.

## 8-step build-out sequence (aligned to corrected truths)

1. Copy refresh — replace nonprofit/services copy with the approved org-card tone: governed data and AI platforms, correctness over speed.
2. Services list — publish the governed data and AI platform services list, every item marked planned, with nothing claimed as live.
3. Entity-formation task list (January 2027) — secure a Detroit location first, then formation steps (articles, board, EIN, banking); no formation action before a location is found.
4. Quote-gathering list — compile quote requests for legal, insurance, hosting, and tooling; gathering only, no spend and no commitments.
5. Contact-page rules — define professional contact norms without creating any contact address; no address, phone, or email is published.
6. Governance guardrails — correctness over speed; Tim Wiggins is outside counsel only (not a partner); no card/spend doctrine; originals are never overwritten.
7. Stale-claim removal — retire each stale claim listed above through reviewed new-copy PRs only, preserving the originals.
8. Ship and verify — open a PR per change, obtain Maroon-governed review, and verify correctness before any merge; no merge happens in this task.

## This change

Adds `docs/BUILDOUT_PLAN_2026-12-20.md` (this file) and `docs/ABOUT_REFRESHED_2026-12-20.md` (refreshed professional copy for B1). No originals were modified. No merge, no outreach, no spend, no secrets.
