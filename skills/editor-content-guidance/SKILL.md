---
name: editor-content-guidance
description: Help Umbraco developers and editors keep content light and current. Covers Document Type and Image Cropper design, text before images and video, content version cleanup settings, finding unused media and outdated pages, inactive members, and forms and sign-ups that collect data. Use when asked to design or change Document Types, Media Types or Data Types that hold images, video or other media, write editor guidance or property descriptions, add or change a form, newsletter sign-up or other data collection, set up content version cleanup, audit or clean up content, media or members, or reduce the size of the database or media library.
license: MIT
compatibility: Umbraco 13 and later. Content version cleanup settings exist in all supported versions. Audits need access to the content, analytics or the backoffice. The agent only reports. People decide what to delete.
---

# Editor content guidance

Editors choose most of what a page weighs. Developers set up the tools that guide them. **Never delete content, media or members. Report candidates and ask.**

Details and settings are in [references/housekeeping.md](references/housekeeping.md).

## Rules

### E1. Design Document Types so that text comes first

- **Do:** When you add a property, ask if text can do the job. Make image and video properties optional. Add a property description that tells editors the maximum useful image size and that video must not autoplay.
- **Why:** Text uses the least bandwidth and energy. Images and video use the most.
- **Check:** Read the Document Type definitions. Image and video properties have guidance text. No video property defaults to autoplay. This is a judgement call.
- **Docs:** [Content types](https://docs.umbraco.com/sustainability-best-practices/editor/content-types)

### E2. Set Image Cropper crops to the sizes the design uses

- **Do:** On the Image Cropper data type, define crops that match the layout (for example hero, card, thumbnail). Render with the crop alias.
- **Why:** Editors pick a known size. The site sends that size, not the original upload.
- **Check:** Each crop is used in a template through `GetCropUrl("<alias>")`. Remove crops that no template uses.
- **Docs:** [Image Cropper](https://docs.umbraco.com/umbraco-cms/model-your-content/property-editors/built-in-umbraco-property-editors/image-cropper). See also `frontend-page-weight` rule F1.

### E3. Tell editors to optimise images before upload

- **Do:** In the Media Type or property description, tell editors to resize to the largest size needed and to use WebP or SVG where possible.
- **Why:** A smaller upload also uses less storage and less compute when Umbraco processes it.
- **Check:** Read the guidance text. Look at the largest files in the media library (see the housekeeping reference).
- **Docs:** [Image optimization](https://docs.umbraco.com/sustainability-best-practices/frontend/image-optimisation)

### E4. Keep content version cleanup on

- **Do:** Leave `Umbraco:CMS:Content:ContentVersionCleanupPolicy:EnableCleanup` at `true`. Keep the defaults (keep all versions for 7 days, keep the last version per day up to 90 days) unless the user has a written reason. Use "Prevent cleanup" on single versions that must stay. Use the Document Type override when one type needs different rules.
- **Why:** Each save and publish stores database rows for the version and for each property and language. Old versions add up and slow the backoffice.
- **Check:** Read the `ContentVersionCleanupPolicy` section in `appsettings*.json`. `EnableCleanup` is not `false`. Numbers are not much larger than the defaults.
- **Docs:** [Content version cleanup](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/content-version-cleanup)
- **Note:** Cleanup deletes rows. It does not shrink database files or rebuild indexes. For upgraded sites with a lot of history, tell the user that the database team may need to do this.

### E5. Report unused and outdated content

- **Do:** On request, list candidates: pages and media with low or no traffic, old campaign pages, duplicate files. Use the ROTN test: Redundant, Outdated, Trivial, Not necessary. Give each candidate a reason. Do not delete anything. Suggest a regular audit.
- **Why:** A smaller site is lighter to store, back up, index and serve.
- **Check:** Use traffic data from the analytics tool the user has, and the media library. If you have no traffic data, say so and do not guess.
- **Docs:** [Content optimization](https://docs.umbraco.com/sustainability-best-practices/editor/content-optimisation), [Housekeeping](https://docs.umbraco.com/sustainability-best-practices/editor/housekeeping)

### E6. Collect only the data you need

- **Do:** When you build or change a form, ask for only the fields that are needed. List members and mailing list contacts that have not logged in or engaged for a long time (the docs use 365 days for users). Do not remove them. Ask.
- **Why:** Less data means less storage and less to protect. Removing old data also helps email delivery.
- **Check:** Compare each form field with how the data is used. For members, check the last login date in the backoffice.
- **Docs:** [Data management](https://docs.umbraco.com/sustainability-best-practices/editor/data-management)

### E7. Prefer custom illustrations to stock photos, and keep user journeys short

- **Do:** When the user asks for imagery, suggest a custom illustration or SVG before a stock photo. When you add a flow (a form, a checkout, a search), count the steps and remove the ones that add nothing.
- **Why:** Illustrations are often lighter. Fewer steps use less energy and are easier for visitors.
- **Check:** Judgement call. State the number of steps and the size of the images before and after.
- **Docs:** [Design choices](https://docs.umbraco.com/sustainability-best-practices/editor/design-choices)

## Not supported by a source

The Umbraco docs have no sustainability page about the recycle bin. The only recycle bin setting in the docs, `EnableMediaRecycleBinProtection`, is about security. Do not state that emptying the recycle bin saves energy unless you have a source.
