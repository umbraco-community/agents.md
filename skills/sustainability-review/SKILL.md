---
name: sustainability-review
description: Review a diff, branch or pull request on an Umbraco project for sustainability problems and report findings. Checks added images, scripts, fonts, templates, Delivery API calls, content queries, caching, logging, runtime settings and content settings against the rules in the other sustainability skills and the W3C Web Sustainability Guidelines. Use when asked to review a PR or changes for sustainability, page weight, performance or carbon, to check a diff before merge, or to audit recent changes for waste.
license: MIT
compatibility: Umbraco 13 and later. Needs the diff (git or a pull request). Read-only. It does not change files.
---

# Sustainability review

Review only what the change adds or alters. Report findings. Do not fix them unless the user asks.

## Steps

1. Get the change. Use `git diff <base>...HEAD` or the pull request diff.
2. Read the Umbraco version from the `.csproj`. Skip rules that need a newer version.
3. Go through [references/checklist.md](references/checklist.md) for the file types in the diff. Each item points to a rule in another skill. Open that skill only for the items that match.
4. Keep only real findings. A finding must point to a line in the diff (or to a setting the diff should have changed).
5. Rank by impact (see below). Report at most 10.

## Impact order

1. Bytes sent to every visitor (images, fonts, scripts, third parties).
2. Work the server does on every request (queries, uncached pages and API calls).
3. Always-on cost (runtime and debug settings, log volume, scheduled jobs, environment size).
4. Content and editor settings.

## Output format

A list of findings only. Each finding has four parts:

- **File and line:** `path/to/file.cshtml:42`
- **Issue:** what is wrong, in one line.
- **Why it matters:** the effect, in one line. Give a number only if you measured it.
- **Fix:** the change, in one line. Name the rule (for example `frontend-page-weight` F1).

Example:

```
1. src/Views/Home.cshtml:18
   Issue: Hero image uses the original upload (`.Url()`).
   Why it matters: Sends the full-size file to every visitor.
   Fix: Use `GetCropUrl("hero", furtherOptions: "&format=webp")` (frontend-page-weight F1, F2).
```

If there are no findings, write one line: `No sustainability findings.` Do not praise the change. Do not add a summary.

## Rules for the review

- If a finding depends on a measurement you did not take (for example the page weight), say `needs measurement` in the Why line.
- Do not report a problem in code that the change did not touch. If it is serious, add one line after the list: `Outside this change: <file>: <issue>`.
- Do not report style or correctness problems. That is a normal code review.
- If a rule says to ask the user (a new dependency, a new third-party script, enabling output caching), report the addition as a finding. The reviewer decides.
- W3C guideline names for each rule are in [references/w3c-mapping.md](references/w3c-mapping.md). Use them only if the user asks which guideline applies.
