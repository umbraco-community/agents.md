---
name: backend-efficiency
description: Reduce server work in Umbraco backend code and configuration. Covers website and Delivery API output caching, Delivery API expand and fields, slow content queries in Razor views and controllers, background jobs, cache seeding, Serilog log volume, blocking async calls, and Umbraco upgrades and patches. Use when asked to speed up or reduce server load for an Umbraco site, review controllers, views, composers or appsettings.json, fix slow pages or Delivery API responses, change logging, write a background job, or plan an upgrade.
license: MIT
compatibility: Umbraco 13 and later unless a rule says otherwise. Checks use the project's source code and appsettings files.
---

# Backend efficiency

Work that the server does not do uses no energy. Remove work first. Cache second. Measure both.

Examples are in [references/](references/). Read the one that matches your task.

## Rules

### B1. Propose website output caching for public pages (Umbraco 17 and later)

- **Do:** If most pages are public and not personalised, propose `Umbraco:CMS:Website:OutputCache:Enabled: true`. Ask before you turn it on (see the core rules). Default `ContentDuration` is 10 seconds. Do not use it for pages that depend on the logged-in member.
- **Why:** The server stores the finished HTML. It does not run Razor again for each request.
- **Check:** The setting exists in `appsettings*.json`. On a cached response the `Age` header is present. To see why a page was or was not cached, set the log level for `Umbraco.Cms.Web.Website.Caching` to `Debug` for a short time.
- **Docs:** [Website output caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/caching/website-output-caching)
- **Warning:** Output caching must not hide a slow page. Find and fix the cause first (B4).
- **Version:** The Umbraco 13 to 16 docs have no website output caching page. `VERIFY:` the first Umbraco 17 minor version that includes it.

### B2. Propose output caching for the Delivery API

- **Do:** If the Delivery API is on and the output is not personalised, propose `Umbraco:CMS:DeliveryApi:OutputCache:Enabled: true` with `ContentDuration` and `MediaDuration` that fit how often editors publish. Ask first.
- **Why:** A cached response is served without running the API again. This can reduce the number of servers needed.
- **Check:** The setting exists in `appsettings*.json`. Responses show an `Age` header on repeat requests.
- **Docs:** [Delivery API output caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/headless-and-apis/content-delivery-api/output-caching)
- **Version:** In Umbraco 13 to 16 the cache does not clear when content changes. It clears only when it expires. Editors then wait up to the duration to see a change. From Umbraco 17 the docs describe automatic eviction on publish.

### B3. Ask the Delivery API for only the data the client uses

- **Do:** Expand only the properties the client shows: `expand=properties[author]`. Limit the output with `fields=properties[excerpt,tags]`. Do not use `expand=properties[$all]` unless the client needs all of it.
- **Why:** By default nothing is expanded and every property is returned. A broad query sends and builds data that nobody reads.
- **Check:** Search client and test code for `expand=` and `$all`. Every Delivery API call for lists should have `fields` or a small `take`.
- **Docs:** [Property expansion and limiting](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/headless-and-apis/content-delivery-api/property-expansion-and-limiting)
- **Example:** [references/delivery-api.md](references/delivery-api.md)

### B4. Keep content queries small

- **Do:** In views and controllers, do not walk the whole tree. Use `Children()` instead of `Descendants()` or `DescendantsOrSelf()` on large trees. Call `Root()` once and keep the result in a variable. Keep IDs of fixed content (for example menu items) and fetch with `Umbraco.Content(id)`.
- **Why:** Each traversal reads many nodes. On a tree with thousands of nodes this is slow on every request.
- **Check:** Search `.cshtml` and `.cs` files for `.Descendants(`, `.DescendantsOrSelf(`, `.Root()` used more than once in a view, and `.AncestorOrSelf(` inside loops.
- **Docs:** [Common pitfalls](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/application-code/common-pitfalls)
- **Example:** [references/queries.md](references/queries.md)

### B5. Read content from the cache in views. Do not write to the database from views

- **Do:** In views, use `UmbracoHelper`, `ITagQuery` and `IMemberManager`. Do not inject `IContentService`, `IMediaService` or other services that read from the database.
- **Why:** The services layer goes to the database. The published content cache does not.
- **Check:** Search `.cshtml` for `@inject IContentService`, `IMediaService`, `IMemberService`.
- **Docs:** [Common pitfalls](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/application-code/common-pitfalls)

### B6. Do not store changing data as Umbraco content

- **Do:** Store hit counters, form submissions at volume, session or log data in a custom table or another service. Do not store it in content nodes.
- **Why:** Each save makes versions and database rows, and refreshes caches.
- **Check:** Search for code that calls `IContentService.Save` or `SaveAndPublish` from a request path or a frequent job.
- **Docs:** [Common pitfalls](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/application-code/common-pitfalls)

### B7. Do no heavy work at startup or in constructors. Load lazily

- **Do:** Move work out of `UmbracoApplicationStartingNotification` handlers and constructors, or make it lazy (`Lazy<T>` or `LazyInitializer`).
- **Why:** Startup work runs on every restart and slows every deployment and scale-out.
- **Check:** Search for notification handlers for `UmbracoApplicationStartingNotification` and read what they do. Look for queries and HTTP calls in constructors.
- **Docs:** [Common pitfalls](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/application-code/common-pitfalls)

### B8. Run heavy background work only as often as needed, off-peak, on one server

- **Do:** Use the scheduling API of the project's Umbraco version. Choose a `Period` that matches how often the data really changes. Limit `ServerRoles` so the job does not run on every server. Prefer quiet hours for large batches.
- **Why:** Fewer runs use less energy. Quiet hours are often lower in grid carbon intensity.
- **Check:** Search for classes that implement `IRecurringBackgroundJob` or inherit `RecurringBackgroundJobBase` (newer versions only), and for custom `Timer`, `PeriodicTimer` or `Task.Delay` loops. Read the period and server roles.
- **Docs:** [Scheduling](https://docs.umbraco.com/umbraco-cms/extend-your-project/server-side-extensions/scheduling), [Background tasks](https://docs.umbraco.com/sustainability-best-practices/backend/background-tasks)

### B9. Seed the cache only for pages that are hit first (Umbraco 16 and later)

- **Do:** If the first request after a restart is slow for known pages such as the home page, seed those content types. Use `Umbraco:CMS:Cache:ContentTypeKeys` or `DocumentBreadthFirstSeedCount` (default 100). Do not raise the counts "to be safe".
- **Why:** Seeding runs at startup. More keys cost more startup time and memory.
- **Check:** `Umbraco:CMS:Cache` settings in `appsettings*.json`. This is a judgement call. Measure the first request before and after.
- **Docs:** [Cache seeding](https://docs.umbraco.com/umbraco-cms/extend-your-project/server-side-extensions/cache/cache-seeding)

### B10. Keep production log volume low

- **Do:** In production keep `Serilog:MinimumLevel:Default` at `Information` or higher. Keep `Microsoft` and `System` overrides at `Warning`. Do not commit `Debug` or `Verbose` overrides to production settings. Keep log retention limited.
- **Why:** More log lines mean more CPU, disk and storage.
- **Check:** Search `appsettings.json` and `appsettings.Production.json` for `"Debug"` and `"Verbose"`. Check `RetainedFileCountLimit` if the `UmbracoFile` sink is configured.
- **Docs:** [Serilog settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/serilog)
- **Example:** [references/logging.md](references/logging.md)

### B11. Do not block on async code

- **Do:** Use `await`. Do not call `.Result`, `.Wait()` or `.GetAwaiter().GetResult()` on tasks.
- **Why:** A blocked thread waits and does no work, and it can exhaust the thread pool under load.
- **Check:** Search `.cs` and `.cshtml` for `.Result`, `.Wait(` and `.GetAwaiter().GetResult()`.
- **Docs:** [Async](https://docs.umbraco.com/sustainability-best-practices/backend/async)

### B12. Stay on a supported version and apply patches

- **Do:** Flag a project that is on an old Umbraco version or is missing patches. Do not upgrade without asking. An upgrade is a separate task and often a separate ticket.
- **Why:** New versions include performance work. Patches fix defects and security problems.
- **Check:** `dotnet list package --outdated` and look at `Umbraco.Cms`. Compare with the [upgrade path page](https://docs.umbraco.com/umbraco-cms/get-started/upgrading-and-migrating/find-your-upgrade-path).
- **Docs:** [Upgrades and patches](https://docs.umbraco.com/sustainability-best-practices/backend/upgrades-and-patches), [Upgrade your project](https://docs.umbraco.com/umbraco-cms/get-started/upgrading-and-migrating/upgrade-details)

## Not Umbraco rules (do not apply them as rules)

The sustainability docs also discuss JAMstack, microservices versus monoliths, serverless, SQL joins and the circuit-breaker pattern. These are design choices, not checks. Mention them only if the user asks about architecture.
