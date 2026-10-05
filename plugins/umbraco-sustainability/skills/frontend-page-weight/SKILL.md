---
name: frontend-page-weight
description: Reduce page weight on Umbraco websites. Covers resizing and converting images with GetCropUrl, lazy loading, web fonts, third-party scripts, minify and compression, browser caching headers, and the page weight budget (1 MB maximum, 500 kB target). Use when asked to make a page lighter or faster, reduce page weight or data transfer, optimise images, fonts, CSS or JavaScript, improve Core Web Vitals, or when adding an image, script, font, video or embed to a Razor template or layout.
license: MIT
compatibility: Umbraco 13 and later unless a rule says otherwise. Checks need a browser or Lighthouse, and a running site.
---

# Frontend page weight

Page weight is the data sent over HTTP to load a page. More data means more energy. Measure first, then change.

**Budget: under 1 MB per page. Aim for 500 kB.** Source: [Page weight budget](https://docs.umbraco.com/sustainability-best-practices/frontend/page-weight-budgets).

Code examples are in [references/images.md](references/images.md) and [references/caching-and-assets.md](references/caching-and-assets.md).

## Rules

### F1. Serve images at the size they are shown

- **Do:** Render media through `GetCropUrl` with a crop alias or a `width`. Do not render the original upload with `.Url()` in an `<img>`.
- **Why:** Umbraco makes a smaller file on demand and caches it. The original is often much larger than the screen needs.
- **Check:** Search `.cshtml` files for `<img` tags that use `.Url()` on a media item. Each one needs a reason. In the browser, each image should be close to its displayed size.
- **Docs:** [Rendering media](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/templating-and-rendering/design/rendering-media), [Image Cropper](https://docs.umbraco.com/umbraco-cms/model-your-content/property-editors/built-in-umbraco-property-editors/image-cropper)

### F2. Use a modern image format

- **Do:** Add `furtherOptions: "&format=webp"` to `GetCropUrl`. Use `<picture>` with a fallback when you need AVIF or older browsers.
- **Why:** WebP and AVIF give smaller files than JPEG and PNG at the same quality.
- **Check:** In the Network tab, the image `Content-Type` is `image/webp` (or `image/avif`).
- **Docs:** [Image optimization](https://docs.umbraco.com/sustainability-best-practices/frontend/image-optimisation)
- **Note:** `format` is an ImageSharp.Web command, so it works for the formats ImageSharp is set up for. Do not use `format=avif` unless you have confirmed support in the project. AVIF through a CDN or a community package needs a question first (see "Always" in the core rules).

### F3. Lazy load images, iframes and video that are below the fold

- **Do:** Add `loading="lazy"` to `<img>` and `<iframe>` below the first screen. Do not add it to the main image at the top of the page. For video, load the player only when the visitor clicks play.
- **Why:** Files that the visitor never scrolls to are never sent.
- **Check:** Search templates for `<img` and `<iframe` without `loading`. Decide by position on the page. This is a judgement call.
- **Docs:** [Lazyload resources](https://docs.umbraco.com/sustainability-best-practices/frontend/lazy-load-resources)

### F4. Use system fonts. If you need a web font, keep it small

- **Do:** Use the system font stack by default. If a custom font is needed, use WOFF2, include only the character sets you need, and host it yourself.
- **Why:** Each custom font is an extra download that blocks text from showing. A font from another host adds a third-party request.
- **Check:** Search for `fonts.googleapis.com`, `fonts.gstatic.com` and `@font-face` rules that list a format other than `woff2`.
- **Docs:** [Asset optimization](https://docs.umbraco.com/sustainability-best-practices/frontend/assets-optimisation)

### F5. Ask before adding a third-party script or embed

- **Do:** Before adding analytics, chat, maps, tag managers, social widgets or similar, ask the user. State what it is for and what it costs in requests and size. Prefer loading it on user action.
- **Why:** Third parties add requests you do not control, and may share visitor data.
- **Check:** Search `.cshtml`, layout and `.js` files for `<script src="http`, `<iframe src="http` and `<link href="http`. In the Network tab, count requests to other hosts.
- **Docs:** [Limit use of 3rd parties](https://docs.umbraco.com/sustainability-best-practices/frontend/limit-use-of-3rd-parties)

### F6. Minify and compress assets in production

- **Do:** Build CSS and JavaScript for production so they are minified. Turn on Gzip or Brotli on the server or CDN. Do not compress files that are already compressed (images, WOFF2).
- **Why:** Smaller files send fewer bytes.
- **Check:** `curl -sI -H "Accept-Encoding: br, gzip" <asset-url>` shows `content-encoding: br` or `gzip` for text files.
- **Docs:** [Asset optimization](https://docs.umbraco.com/sustainability-best-practices/frontend/assets-optimisation)

### F7. Let the browser cache files that do not change

- **Do:** Send a long `Cache-Control` max-age for static files whose file name or URL changes when the content changes (for example a version in the name or query string). For images made by Umbraco, the `Umbraco:CMS:Imaging:Cache:BrowserMaxAge` setting controls the header (default 7 days).
- **Why:** A cached file is not downloaded again.
- **Check:** `curl -sI <asset-url>` shows `cache-control` with `max-age`. Do not set a long max-age on a file with a fixed URL that changes. Visitors would keep the old file.
- **Docs:** [Response caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/caching/response-caching), [Imaging settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/imagingsettings)

### F8. Use SVG for icons and simple drawings

- **Do:** Use optimised SVG for icons and illustrations. Inline small SVGs in the HTML. Test a complex SVG against WebP, because it can be larger.
- **Why:** SVG is small and scales without extra files.
- **Check:** Compare file sizes. Icons that are PNG or JPEG files are candidates.
- **Docs:** [Image optimization](https://docs.umbraco.com/sustainability-best-practices/frontend/image-optimisation)

### F9. Do not autoplay video

- **Do:** Do not set `autoplay` on `<video>`. Use `preload="none"` or `preload="metadata"` where it fits.
- **Why:** Video is the heaviest asset on most pages. Visitors should choose to load it.
- **Check:** Search templates for `autoplay` and `<video`.
- **Docs:** [Content types](https://docs.umbraco.com/sustainability-best-practices/editor/content-types)

### F10. Support dark mode and design mobile first

- **Do:** Write the small-screen layout first and add rules for larger screens. Support `prefers-color-scheme`. Remove stock images that add no meaning.
- **Why:** Less to load on small screens, and a dark theme can lower screen energy use.
- **Check:** Search CSS for `prefers-color-scheme`. Check that `min-width` media queries are used more than `max-width`. This is a judgement call.
- **Docs:** [Mobile first](https://docs.umbraco.com/sustainability-best-practices/frontend/mobile-first)

## Not rules (old advice)

Do not recommend these. They are out of date or only help in some cases.

- **Image sprites and combining many files into one to save requests.** HTTP/2 and HTTP/3 send many small files over one connection. Keep files separate unless a measurement shows a gain. `VERIFY:` an official source for this is still to be added.
- **Inline critical CSS.** Use it only if Lighthouse reports render-blocking CSS and the inlined part is small (about 14 KB compressed or less). Inlined CSS cannot be cached. See [Extract critical CSS](https://web.dev/articles/extract-critical-css).
- **First Input Delay (FID).** It is no longer a Core Web Vital. Interaction to Next Paint (INP) replaced it on 12 March 2024. A good INP is 200 ms or less. See [INP](https://web.dev/articles/inp).

## Measuring

1. Load the page with the cache disabled. Read the total transferred size in the Network tab.
2. Or run Lighthouse and read `total-byte-weight`. Compare it with the 1 MB budget, not with the Lighthouse pass mark.
3. Report the number before and after your change.
