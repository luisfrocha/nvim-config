---
name: radar-report
description: >
  Generate a self-contained HTML report of open radars — either for one Apple Radar component or
  for every radar assigned to you across all components. KPI tiles, classification tabs, grouped
  tables, sortable/filterable rows, expandable description threads, distribution charts. Use when
  the user asks for a radar report, an open-radars dashboard, a "report of open bugs" for a
  component, "all my open radars", or wants to refresh an existing one. Trigger on: "open radars
  report", "radar dashboard", "generate the radars report", "report for <component>", "my open
  radars", "all my radars", "what's on my plate in radar".
---

# Radar Open-Radars Report

Produces one HTML file in `~/Downloads`, self-contained (no external requests), light/dark,
printable.

## Two modes

| Mode | Scope | Groups are | Extra filter |
|---|---|---|---|
| component | one `Component \| Version` | classification | — |
| `--mine` | every open radar assigned to the account, all components | component | component select |

Tabs are always the classification families (Bugs / Features & Enhancements / Tasks / All), so in
`--mine` mode a component group spans families and tab filtering happens per row.

## Steps

### 1. Resolve the component (component mode only)

The component is a **name + version** pair, e.g. `WPC Analytics | iReporter` (id `1604118`).

```bash
radar component search "<name>"                     # may return nothing for the version name
radar show <a-known-radar-id> -o json               # more reliable: read .component off a radar
```

`radar component search` returned empty for "iReporter" because that is a *version*, not a
component name. Reading `.component` off any radar in the component is the dependable route.

### 2. Fetch the data

Save the raw output. The builder's `readRadarJson` removes the `<dataSource:radar>` wrapper and
its `<dataPolicy:radar>` notice, and throws on any shape it does not recognise.

```bash
FIELDS="id,title,state,substate,priority,classification,component,assignee,originator,createdAt,keywords,description"

# An array, so the component name stays one argument in both zsh and bash. A quoted string
# (SCOPE='-c "…"') does not: zsh passes it whole, bash splits it with the quotes left in.
# component mode:   SCOPE=(-c "WPC Analytics | iReporter")
# --mine mode:      SCOPE=(-a me)

radar search "${SCOPE[@]}" --open-only --no-limit --fields-requested "$FIELDS" -o json 2>/dev/null > /tmp/radars.json

# all-time IDs, counted for the lead tile's caption
radar search "${SCOPE[@]}" --no-limit --ids-only -o json 2>/dev/null > /tmp/alltime.json
```

`component` must be in `--fields-requested` explicitly — `--mine` groups by it.

**Don't strip the wrapper with `sed`.** The notice's own text contains `</dataPolicy:radar>` inline,
so a `/<dataPolicy:radar>/,/<\/dataPolicy:radar>/d` range ends on that line and leaves the tail of
the notice and both wrapper lines in the file. The CLI also returns a bare array, not
`{data: [...]}`, so the old `.data || []` read built a report with zero radars and no error.

**Field gotchas, all learned the hard way:**

- `priorityName` **breaks the query** — it returns non-JSON and the whole search yields nothing.
  Use numeric `priority` and map it yourself.
- An invalid field name returns **zero rows silently**, no error. If you get 0 rows, bisect the
  field list rather than assuming the filter was wrong.
- Valid fields are exactly what `radar show <id> -o json` returns: `assignee, classification,
  component, createdAt, description, id, keywords, originator, priority, state, substate, title`.
  There is no `modifiedAt`, `milestone` or `duplicateOfProblemID`.
- `description` is an **array** of `{addedAt, addedBy, addedByPerson, text}` thread entries, not
  a string. Entry 0 is the original description; the rest are later updates.
- `--open-only` is equivalent to `state != Closed` (verified against raw
  `POST /problems/find` — identical ID sets).

### 3. Build

```bash
node <skill-dir>/build-radar-report.mjs "<Component | Version>" [YYYY-MM-DD] [account-email]
node <skill-dir>/build-radar-report.mjs --mine                  [YYYY-MM-DD] [account-email]
```

Date defaults to today. Account is optional; in `--mine` it also fills the header's assignee chip.
Output is `~/Downloads/<slug>-open-radars-<date>.html`, where the slug is the component or `my`.

### 4. Report honestly

`radar search` returns **only radars the querying account can read**, and gives no total, so
restricted radars are absent rather than reported as withheld. The coverage note says
"readable by <account>" for this reason — do not present the count as absolute. Someone with
broader access will legitimately see more. Counts also drift hour to hour as radars are filed and
closed; do not try to reconcile against an older report.

## Radar data policy

Output is derived from `<dataSource:radar>` data. The generated file carries the tag and a
handling callout. Permitted: triage, understanding and resolving bugs, Radar automation.
**Prohibited: decisions about people** — the by-assignee chart is labelled as queue depth for
load balancing for exactly this reason. Restrict access to the file to at least the level
needed to read the source radars.

## Files

| File | Purpose |
|---|---|
| `build-radar-report.mjs` | the generator; all layout and chart logic |
| `report-base.css` | the house stylesheet, inlined verbatim into the output |

### About `report-base.css`

Not published in any marketplace and **not** in `~/Sites/data-consumption-platform` (that
checkout predates the tokens its header comment cites). This copy was extracted from the
`<style>` block of an existing report. Its own usage note says to inline the whole file in one
`<style>` block, which is what the generator does.

**Do not write CSS for anything the stylesheet already owns.** Getting this wrong cost four
review rounds. The full contract is in memory as
`report-base-css-template-contract`; the traps most likely to bite again:

- `.c-*` colours **chips**; `.s-*` draws the **row stripe**. They are not interchangeable.
- `.tile` wants `.lab`/`.val`/`.sub` — not `.num`. `.tile.hero .val` is the 46px lead number.
- `.icon-btn` expects two `<svg>` children classed `.moon`/`.sun`, not text glyphs.
- The disclosure is `<button class="tw"><span>▶</span></button>`; rotation is on `.tw span`.
- Group heading is `<div class="sec"><h2>Label<span class="n">N</span></h2>`; the gap comes from
  `.sec h2`'s flex `gap`, so there is **no whitespace** before the span.
- `.callout` accent colour applies to `<b>`, not `<strong>`.
- Crumb separator is `&nbsp;&middot;&nbsp;`.
- `.root` carries `zoom` at ≥1920/2400/3200px, so hardcoded font sizes fight it.

Before styling any element, grep `report-base.css` for the class first.

## Colour

Charts use one hue for magnitude, with `danger` reserved to mark P1 only — identity comes from
the axis label, never from colour. A 5-colour priority ramp was tried and **rejected** by the
`dataviz` skill's `validate_palette.js`: `#dc2626` vs `#b45309` scored ΔE 9.9 for normal vision
against a floor of 15. The shipped pairs pass every check in both modes:

| Mode | data hue | P1 | surface |
|---|---|---|---|
| light | `#1d4ed8` | `#dc2626` | `#fff` |
| dark | `#3b82f6` | `#ef4444` | `#1f2937` |

Re-run the validator if these ever change:

```bash
node <dataviz-skill>/scripts/validate_palette.js "#1d4ed8,#dc2626" --mode light
node <dataviz-skill>/scripts/validate_palette.js "#3b82f6,#ef4444" --mode dark --surface "#1f2937"
```

## Known gaps

- `rdar://` references inside description text are not linkified (only `http(s)://` are).
- Filter dropdowns carry counts on classifications only, matching the reference report.
