# Review checklist

Go through the sections that match the files in the diff. Each line gives a search or a question, and the rule that explains it. Open the rule only if the line matches.

Rule IDs: `F` is `frontend-page-weight`, `B` is `backend-efficiency`, `H` is `hosting-and-infrastructure`, `E` is `editor-content-guidance`.

## Razor views, layouts, partials (`.cshtml`)

| Look for | Rule |
|---|---|
| `<img` with `.Url()` on a media item, no `GetCropUrl` | F1 |
| `GetCropUrl` without a crop alias or `width` | F1 |
| JPEG or PNG output when WebP would work | F2 |
| `<img>` or `<iframe>` below the first screen without `loading="lazy"` | F3 |
| `fonts.googleapis.com`, `fonts.gstatic.com`, other web font hosts | F4 |
| `<script src="http`, `<iframe src="http`, `<link href="http` (other hosts) | F5 |
| New analytics, chat, map, social or tag manager script | F5, and ask (see the core rules) |
| `autoplay` on `<video>` or in an embed URL | F9 |
| `.Descendants(`, `.DescendantsOrSelf(`, repeated `.Root()` | B4 |
| `@inject I*Service` (content, media or member service) | B5 |

## CSS and JavaScript

| Look for | Rule |
|---|---|
| New `@font-face` with a format other than `woff2`, or many weights | F4 |
| New library or framework in `package.json` for a small feature | Core rules (ask), F5 |
| Large inline `<style>` blocks added to a layout | F6, "Not rules" in `frontend-page-weight` |
| New image sprite, or a build step that combines files only to save requests | "Not rules" in `frontend-page-weight` |
| Missing `prefers-color-scheme`, desktop-first media queries in new CSS | F10 |

## C# (controllers, services, composers, jobs)

| Look for | Rule |
|---|---|
| `.Result`, `.Wait(`, `.GetAwaiter().GetResult()` | B11 |
| Work in `UmbracoApplicationStartingNotification` handlers or constructors | B7 |
| `IContentService.Save` or `SaveAndPublish` in a request path or frequent job | B6 |
| New `IRecurringBackgroundJob`, `RecurringBackgroundJobBase`, `Timer` or `Task.Delay` loop: check period and server roles | B8 |
| New static file or response settings: check `Cache-Control` | F7 |
| New query in a loop (N+1) or a query that loads all content | B4 |
| New NuGet package in `.csproj` | Core rules (ask), B12 |

## Delivery API clients

| Look for | Rule |
|---|---|
| `expand=properties[$all]` or `expand=all` | B3 |
| List calls without `fields` or with a large `take` | B3 |
| Delivery API enabled and output cache not discussed | B2 |

## Configuration (`appsettings*.json`, `.csproj`, pipeline and infrastructure files)

| Look for | Rule |
|---|---|
| `"Debug": true` under `Hosting` in a production file | H2 |
| `Runtime:Mode` not `Production` in the production file (and prerequisites met) | H1 |
| `Serilog` `Debug` or `Verbose` level in a production file | B10 |
| `ContentVersionCleanupPolicy` with `EnableCleanup: false` | E4 |
| Large `Imaging:Resize` limits, or no `HMACSecretKey` | H8 |
| Fixed large instance sizes, no autoscale, always-on non-production environments | H4, H5 |
| Account keys or connection strings with keys committed | H7 |
| Cache seeding counts raised without a measurement | B9 |

## Content types and settings (uSync files, Document Type changes)

| Look for | Rule |
|---|---|
| New image or video property with no editor guidance | E1, E3 |
| Image Cropper crops that no template uses | E2 |
| New form fields that are not needed | E6 |

## Measurement

If the change affects a page that visitors load, ask for or take a page weight number (see the core rules, "Checks"). Without it, mark size claims `needs measurement`.
