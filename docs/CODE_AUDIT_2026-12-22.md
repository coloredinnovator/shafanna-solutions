# Code Audit — shafanna-solutions — 2026-12-22

**Auditor:** DSH proper-coder audit, Group E (branch `chore/audit-automation-2026-12-22`)
**Repository:** `coloredinnovator/shafanna-solutions` (public)
**Base:** `origin/main` at `422bca7` ("Merge pull request #3 from coloredinnovator/dsh/copy-refresh-2026-12-20")
**Scope:** read-only findings plus new automation files. No source/content rewrites, no deletions, no dependency additions, no secrets echoed, no force-push, no merge, no deployment.

## Verdict

The repository is a single-file static site (one `index.html`, inline CSS/JS,
eleven local assets) deployed by GitHub Pages. It has no test or lint tooling,
no validation workflow, and no `LICENSE`. The HTML is structurally sound and
all local references resolve, but the published copy and README still carry the
pre-refresh nonprofit/services framing that the 2026-12-20 build-out plan and
`docs/site-refreshed/` drafts mark as superseded. The Pages deploy path exists
and the site was live (HTTP 200) at audit time, but GitHub Actions minutes are
exhausted until 2027-01-01 so new pushes cannot deploy right now.

## Findings

| Area | Evidence (commands run on the audit worktree) | Status |
| --- | --- | --- |
| Stack | Static single-page site: one `index.html` (98,172 bytes, 738 start tags, inline CSS + JS), 11 files under `assets/` (WebP/JPG/SVG), Google Fonts stylesheet, GitHub Pages via `pages.yml`. No `package.json`, no build step, no test runner. | Static site |
| Structure | 19 tracked files: `index.html`, `assets/`, `docs/` (build-out plan, refreshed about, `docs/site-refreshed/` drafts), `README.md`, `.gitignore`, `.github/workflows/pages.yml`. | OK |
| README | Present (37 lines); structure map matches the repository. Claims "Live Site ... Deployed automatically via GitHub Pages on every push to `main`" and describes a "proposed, Black-founded nonprofit ... thirteen coordinated community services". The live URL returned HTTP 200 on 2026-12-22. | **Stale positioning** |
| LICENSE | No root `LICENSE`/`COPYING`; GitHub license metadata is `null`. | **Gap (WARN)** |
| Tests | None — no test tooling, no `tests/` directory. No baseline commands to run; automation now supplies structural/link/secret checks. | **Gap** |
| Linters | None configured (no package.json, no HTML validator config). | **Gap** |
| HTML validation (baseline) | Python stdlib `HTMLParser` + structural checks on `index.html`: doctype present, `lang="en"`, `charset="utf-8"`, viewport, non-empty `title` and meta description, exactly 1 `h1`, no duplicate `id`s, all 9 `<img>` elements have `alt` → **9/9 checks passed**. | OK |
| Links/assets (baseline) | 103 `href`s: 94 internal anchors, 7 external URLs, 10 local targets; 12 `srcset` entries; **0 broken** local references; all local targets resolve under `assets/` (the only paths the Pages artifact publishes). External URLs (Google Fonts, three `maroon-technologies.org` links) were not fetched. | OK |
| CI before | Only `.github/workflows/pages.yml` — builds `_site` from `index.html` + `assets/` + `.nojekyll` and deploys with `actions/deploy-pages@v4`. No validation/test workflow. Latest runs on `main`: `2026-12-21T02:19:28Z` success, `2026-12-20T14:54:35Z` success, `2026-11-11T21:23:29Z` success. | **Deploy only** |
| CI after | Added `.github/workflows/ci.yml` (offline site audit on push/PR/manual). `pages.yml` untouched. GitHub Actions minutes are exhausted until 2027-01-01: **`pages.yml` currently cannot deploy**, and the new `ci.yml` cannot run either. The live site continues to serve the last successful deployment. | Added (not runnable now) |
| Dependency pinning | No package dependencies to pin. External runtime deps: Google Fonts stylesheet and three `maroon-technologies.org` links (network at page load). | N/A (note) |
| Secret scan | 12 tracked text files scanned; **0 high-confidence findings**, **0 review-level matches** (no `sk-live-`, `AKIA`, private-key, `api_key`/`password` assignment patterns). | OK |
| Dead code / stubs | No `TODO`/`FIXME`/`placeholder`/`Lorem ipsum` in `index.html`, README, or docs. `docs/site-refreshed/INDEX_REFRESHED_2026-12-20.html` and `ABOUT_REFRESHED_2026-12-20.md` are unapplied drafts (owed content work, not dead code). | OK (drafts pending) |
| `.gitignore` | `.DS_Store`, `*.swp`, `*~`, `_site/`. No tracked files are ignored. | OK |
| Open PRs | 1 open: #1 `codex/seo-shafanna-metadata-20261116` ("Add search indexing metadata for Shafanna Solutions"), predates the 2026-12-20 copy refresh. | **Stale PR** |
| Copy governance | `docs/BUILDOUT_PLAN_2026-12-20.md` records stale claims to retire via reviewed new-copy PRs; PR #3 merged only draft files under `docs/site-refreshed/`. Current `index.html` still has 14 "nonprofit" mentions and the refreshed draft has 0; README retains the same framing. | **Owed content PR** |

## Automation added (new files only)

1. `.github/workflows/ci.yml` — runs `scripts/audit.sh` on push to `main`,
   pull requests, and manual dispatch. Python 3.12, read-only permissions, no
   secrets, no deployment. Existing `pages.yml` is unchanged.
2. `scripts/audit.sh` (executable) — offline local audit:
   - Python-stdlib `HTMLParser` structural validation of `index.html`:
     doctype, `lang`, charset, viewport, title, meta description, single `h1`,
     unique ids, `img` alt presence;
   - local link/asset/anchor check: `#anchor` targets must match an `id`,
     local `href`/`src`/`srcset` targets must exist and live under `assets/`
     (the Pages artifact only publishes `index.html` + `assets/`); external
     URLs are listed/counted but not fetched;
   - secret-pattern scan (`sk-live-`, `AKIA…`, private-key headers, and
     `api_key`/`password` assignment patterns) reporting file:line and pattern
     label only, never values;
   - README/LICENSE presence, tracked-but-ignored `.gitignore` check, Pages
     workflow presence, and a notice when `README.md`/`index.html` still carry
     pre-refresh nonprofit copy while the refreshed drafts exist.
   Exits non-zero on failures; missing `LICENSE` and stale-copy notices are
   WARNs (founder/legal and content-PR decisions, not auto-rewrites).
3. `docs/CODE_AUDIT_2026-12-22.md` — this note.

## Verbatim audit run (2026-12-22)

```
$ bash scripts/audit.sh
== Proper-coder audit: shafanna-solutions ==
[1/4] HTML structural validation (python stdlib HTMLParser)
  PASS  HTML structure — index.html — 9/9 structural checks passed (doctype, html-lang, charset, viewport, title, meta-description, single-h1, unique-ids, img-alt)
[2/4] Local links, assets, and anchors (external URLs not fetched)
  PASS  links/assets — 103 hrefs (94 anchors, 7 external, 10 local); 12 srcset entries; 0 broken local references; all local targets resolve under assets/
[3/4] Secret scan (file:line and pattern label only; values never printed)
  PASS  secret scan — secret scan: 12 tracked text files scanned; 0 high-confidence finding(s); 0 review-level match(es)
[4/4] README / LICENSE / .gitignore / Pages workflow
  PASS  README.md present (37 lines)
  WARN  LICENSE missing — choosing a license is a founder/legal decision (owed item; not a CI gate)
  PASS  .gitignore — no tracked files are ignored
  PASS  Pages workflow present (.github/workflows/pages.yml builds _site and deploys with deploy-pages)
  WARN  README.md/index.html still carry pre-refresh nonprofit/services copy while docs/site-refreshed/ holds 2026-12-20 refreshed drafts (owed content PR; not auto-rewritten)
== Summary ==
  FAIL: 0  WARN: 2
  RESULT: PASS (2 warning(s))
```

## Owed real work

- **Content refresh / reconcile positioning**: apply or retire the
  `docs/site-refreshed/` drafts through a reviewed content PR, and update
  `README.md` ("Live Site" / nonprofit framing) to match corrected truths.
  This audit intentionally did not rewrite page copy.
- **Add a license** (founder/legal decision).
- **Pages deployment availability**: `pages.yml` cannot deploy while GitHub
  Actions minutes are exhausted (until 2027-01-01). Verify the next push to
  `main` deploys once minutes return. Note that `pages.yml` also runs on
  `push` to `main` only, so it will deploy whatever is merged.
- **Close or rebase open PR #1** (SEO metadata) against the refreshed copy so
  metadata is not added on top of superseded framing.
- **HTML validation scope**: stdlib parsing validates structure, not full
  HTML5 conformance (tag nesting/ARIA); an external validator could be added
  later if desired. External URLs are not fetched (offline-by-design).
