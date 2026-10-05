---
name: sustainability-core-rules
description: Core sustainability rules for AI agents working on Umbraco websites. Covers measuring before optimising, the page weight budget (1 MB maximum, 500 kB target), asking before adding dependencies or third-party scripts, whether to flag or fix a problem, and which sustainability skill to load for a task. Use at the start of work that adds or changes Umbraco templates, front-end assets, content queries, caching, configuration, hosting or content types, and when asked about sustainability, carbon, energy use or page weight.
license: MIT
compatibility: Umbraco 13 and later. The body of this skill is generated from the plugin's AGENTS.md. Do not edit it by hand.
---

# Umbraco sustainability rules

Rules for AI coding agents that work on Umbraco projects. The goal is to send less data and use less compute. Detailed rules are in the skills listed below. Load a skill only when its task applies.

## Before you start

- Read the Umbraco version from the project file (the `Umbraco.Cms` package version in the `.csproj`). Use docs and APIs for that version.
- Some features need a minimum version. Each skill says which. Do not suggest a feature the project's version does not have.

## Always

- **Measure before you optimise.** Say what you measured and how. If you cannot measure, say so. Do not guess at numbers.
- **Do not add a dependency or a third-party script, font or embed without asking.** This includes NuGet packages, npm packages and CDN links.
- Use built-in Umbraco features before custom code. Examples: image processing with `GetCropUrl`, output caching, Delivery API `expand` and `fields`, content version cleanup.
- **Page weight budget: keep each page under 1 MB transferred. Aim for 500 kB.** Page weight is the data sent over HTTP to load the page. Source: [Page weight budget](https://docs.umbraco.com/sustainability-best-practices/frontend/page-weight-budgets).
- Do not delete content, media or members. Report them and ask.
- Do not turn on a setting that changes behaviour for visitors or editors (for example output caching) without asking. Explain the trade-off in one line.

## When you find a problem

- Flag it in one line: **what** is wrong, **why** it matters, **fix**.
- Fix it only if the change is small and inside the task you were given. Otherwise ask first.
- Do not fix problems you did not look for in code you were not asked to change. Mention them once.

## Checks

Use a check to support a claim about page weight or carbon. Do not claim a result without a check.

<!-- PLACEHOLDER: replace this block when the command-line checker exists (see README, "Package follow-up"). -->
- Page weight and carbon rating: `TODO: <checker command> <url>` (not available yet).

Until then, for page weight:

- Browser developer tools, Network tab, cache disabled. Read the transferred size.
- Or run Lighthouse and read the `total-byte-weight` audit. Compare the number with the budget above. Do not use the Lighthouse pass or fail mark, because its limit is different.

Each skill lists the checks for its own rules (a search in the code, a setting, or a response header).

## Skills

- `sustainability-review`: review a diff or pull request for sustainability problems and report findings.
- `frontend-page-weight`: images, fonts, scripts, third-party code, caching headers and the page weight budget.
- `backend-efficiency`: output caching, content queries, Delivery API responses, background jobs, logging volume and upgrades.
- `hosting-and-infrastructure`: runtime mode, debug mode, hosting, media storage, CDN, HTTP version and idle environments.
- `editor-content-guidance`: content types, media, content version cleanup and removing unused content.

## Style

- Keep replies short. Mark important points in **bold**.
- Code comments explain why, not what.
- Do not flatter or congratulate.
