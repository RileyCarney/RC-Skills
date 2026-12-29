---
name: ri-app-tutorial
description: >-
  Creates, updates, and validates interactive Professor Ri tutorials
  (`apps/<slug>/tutorial.json`) for apps in this repository. Use when adding
  a new app tutorial, editing existing tutorial steps or selectors, or
  updating `apps/system/mascot/ri-tutorial.js` and its test coverage.
---

# Professor Ri App Tutorials

Each app under `apps/<slug>/` provides an interactive Professor Ri walking
tutorial loaded from `apps/<slug>/tutorial.json` by
`apps/system/mascot/ri-tutorial.js` (`parseTutorialJson`) and verified by
`apps/test/ri-mascot.test.js`.

- **Never** create legacy `tutorialimplementationplan.md` files (tests assert
  none exist).
- **Omit** unused fields: `title`, `mascotNote`, `index` (derived 1-based at
  runtime from array order), and markdown checklists.

## Required Schema (`apps/<slug>/tutorial.json`)

Write UTF-8 JSON with 2-space indentation and a trailing newline:

```json
{
  "appSummary": "Concise overview of the app (>= 20 chars).",
  "pieces": [
    {
      "name": "Short Piece Title",
      "summary": "What this piece does and which files implement it (>= 15 chars).",
      "blackboardText": "Plain-text Professor Ri explanation (>= 15 chars).",
      "blackboardDiagram": "[Input] -> [Module] -> [Output]",
      "companyExamples": [
        { "company": "Company A", "detail": "Real-world architecture parallel." },
        { "company": "Company B", "detail": "Real-world architecture parallel." }
      ],
      "selector": "#primary-id, #fallback-id",
      "anchor": { "x": 25, "y": 52 },
      "tourSpot": "Short badge label"
    }
  ]
}
```

### Field Constraints

- `appSummary`: string, length >= 20.
- `pieces`: array, length >= 4 (typically 4–5 core pieces).
- Per piece:
  - `name`: non-empty string.
  - `summary`: string, length >= 15.
  - `blackboardText`: string, length >= 15 (plain text; no markdown needed).
  - `blackboardDiagram`: ASCII diagram string, length >= 5 (use `\n` for multi-line diagrams).
  - `companyExamples`: array, length >= 2, each `{ "company": string, "detail": string }`.
  - `selector`: non-empty comma-separated selector list (rules below).
  - `anchor`: `{ "x": number, "y": number }`, both within `0..100` (percent fallback when target DOM element is unavailable; clamped at runtime).
  - `tourSpot`: non-empty short label shown in the bubble badge.

### Selector Constraints (Enforced by `ri-mascot.test.js`)

- Comma-separated tokens; **every** token must match either:
  - `#id` (`/^#([a-zA-Z0-9_-]+)$/`), or
  - `tag.class` (`/^([a-z0-9]+)\.([a-zA-Z0-9_-]+)$/`).
- At least one `#id` token must appear in the piece's `selector` and match an
  `id="..."` attribute in `apps/<slug>/index.html`.
- Every token must match an element in `apps/<slug>/index.html`.
- At least one matched element in `selector` must **not** have the `hidden`
  attribute in initial HTML.

## Workflow

1. **Inspect the app**: Read `apps/<slug>/index.html` and the app's main JS
   modules. Pick 4–5 distinct user-facing pieces and note visible element IDs
   (avoid elements marked `hidden` unless paired with a visible fallback ID).
2. **Author `apps/<slug>/tutorial.json`**: Populate all required fields using
   only plain text (no markdown syntax like `**bold**` or backticks). Use
   spread-out `anchor` coordinates so Ri walks smoothly between areas when
   falling back.
3. **Register new apps in tests** (only when adding a new `<slug>`): Add the
   slug to the `apps` arrays in all 3 all-apps tutorial tests in
   `apps/test/ri-mascot.test.js`:
   - `all 23 apps have a valid tutorial.json for Professor Ri and no legacy markdown plan`
   - `all 23 tutorial.json files have valid targets and real DOM selectors`
   - `all 23 tutorial plans have at least one non-hidden selector element per piece`
4. **If modifying `apps/system/mascot/ri-tutorial.js`**:
   - Never use `.innerHTML` (enforced by test); use DOM APIs and `textContent`.
   - Bump the cache-buster query string on `system/mascot/ri-tutorial.js?v=N`
     in `apps/index.html`.

## Verification

1. Quick single-app check (replace `<slug>`):

   ```powershell
   node -e "
   const fs = require('node:fs');
   const Ri = require('./apps/system/mascot/ri-tutorial.js');
   const slug = '<slug>';
   const p = Ri.parseTutorialJson(fs.readFileSync('apps/' + slug + '/tutorial.json', 'utf8'));
   const html = fs.readFileSync('apps/' + slug + '/index.html', 'utf8');
   console.log('appSummary:', p.appSummary.length, 'pieces:', p.pieces.length);
   for (const x of p.pieces) {
     const ids = [...x.selector.matchAll(/#([a-zA-Z0-9_-]+)/g)].map(m => m[1]);
     console.log(x.index, x.name, 'examples:', x.companyExamples.length, 'idsOk:', ids.some(id => html.includes('id=\"' + id + '\"')));
   }
   "
   ```

2. Run the mascot test suite (must pass with 0 failures):

   ```powershell
   node --test apps/test/ri-mascot.test.js
   ```
