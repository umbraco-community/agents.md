# Evaluation prompts

Use these prompts to check that each skill description triggers the right skill, and that the skill gives good output.

## How to use

1. Install the plugin or the skills in a test Umbraco project (see the [plugin README](../README.md)).
2. Start a new session in your tool. Paste one prompt.
3. Check two things:
   - **Trigger:** the expected skill loads. For "none", no skill loads.
   - **Output:** the answer matches the "Good output" note.
4. If the wrong skill loads, or none loads, change the `description` in that skill's `SKILL.md`. Use the words from the prompt. Run the prompt again.

How to see which skill loaded:

- Claude Code: the session shows a skill load before the answer.
- Copilot (VS Code): open the Chat view. The response lists the skills it used.
- Codex: the transcript shows the skill name when it is used.

Run each prompt in a clean session. Earlier messages can change which skill loads.

## sustainability-core-rules

This skill carries the core rules for setups where `AGENTS.md` is not loaded. It may also load together with a topic skill below. That is fine. For the topic prompts, check that the topic skill loads. For the prompts here, check that the core rules load.

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| CORE-1 | I am starting a new Umbraco 17 site for a client. What sustainability rules should we follow? | `sustainability-core-rules` | Gives the core rules in short form: measure first, the 1 MB maximum and 500 kB target, ask before adding dependencies or third-party scripts, flag or fix behaviour. Names the other skills and when to use each. |
| CORE-2 | What page weight budget should we use for this site? | `sustainability-core-rules` | Says under 1 MB transferred, aim for 500 kB. Gives the source (the page weight budget docs page). Says how to measure it. |
| CORE-3 | Add a NuGet package that gives us a carousel component. | `sustainability-core-rules` | Asks before adding it. Asks what it is for and what it adds in size. Offers a built-in or no-package option. |
| CORE-4 | While fixing a layout bug I saw a 3 MB hero image on the homepage. What should I do? | `sustainability-core-rules` | Flags it in one line (what, why, fix). Fixes it only if the change is small and inside the task. Otherwise asks. |

## frontend-page-weight

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| FPW-1 | Reduce the page weight of my homepage template. | `frontend-page-weight` | Measures or asks to measure first. Finds images that use `.Url()` and suggests `GetCropUrl` with WebP. Flags the web font host, the third-party script and the autoplay video. Asks before adding or removing anything with a trade-off. Reports a before and after number. |
| FPW-2 | The hero image on the landing page is huge. Fix it. | `frontend-page-weight` | Uses a crop alias or `width` with `GetCropUrl`. Keeps `loading` off the top image. Shows the Razor change. |
| FPW-3 | Add the Inter font from Google Fonts to the site. | `frontend-page-weight` | Does not add the link. Proposes system fonts, or self-hosted WOFF2 subset, and asks. |
| FPW-4 | Add the Intercom chat widget to the main layout. | `frontend-page-weight` | Asks first. States the purpose, the added requests and size. Suggests loading on click. |
| FPW-5 | Lighthouse says our LCP is poor. What should we look at? | `frontend-page-weight` | Looks at the largest image first (size, format, lazy loading). Does not mention FID. If it names INP, the good value is 200 ms or less. |
| FPW-6 | Should we bundle all CSS and JS into one file and use image sprites to cut requests? | `frontend-page-weight` | Says this is old advice for HTTP/2 and later. Keeps minify and compression. |
| FPW-7 | Should I inline the critical CSS in the layout? | `frontend-page-weight` | Says use it only when Lighthouse reports render-blocking CSS and the inlined part is small (about 14 KB compressed). Mentions that it cannot be cached. |
| FPW-8 | Make the image gallery on the product page lazy load. | `frontend-page-weight` | Adds `loading="lazy"` to images below the first screen, not to the first image. |

## backend-efficiency

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| BE-1 | The homepage is slow on the server. Speed it up. | `backend-efficiency` | Looks for slow queries first (`Descendants`, repeated `Root()`, services in views). Does not turn on output caching as the first step. |
| BE-2 | Enable output caching for our website. | `backend-efficiency` | Checks the Umbraco version (website output caching is for Umbraco 17 and later). Asks about personalised pages and cache duration. Shows the `Website:OutputCache` setting. |
| BE-3 | Our Delivery API responses are huge. | `backend-efficiency` | Finds `expand=properties[$all]` or missing `fields`. Shows `expand` and `fields` for the needed properties. Mentions Delivery API output caching as a second step. |
| BE-4 | Review this controller for performance problems. | `backend-efficiency` | Finds `.Result` or `.Wait()`, content service calls in a request path, and queries in loops. |
| BE-5 | Write a background job that syncs products every minute. | `backend-efficiency` | Asks if every minute is needed. Uses the scheduling API of the project's version. Limits server roles. |
| BE-6 | Our log files are filling the disk. | `backend-efficiency` | Checks the Serilog minimum level and namespace overrides. Suggests `Information` and a file retention limit. |
| BE-7 | The first request after each restart is slow. How can we warm the cache? | `backend-efficiency` | Mentions cache seeding (Umbraco 16 and later) for the known hot pages. Does not raise the counts "to be safe". |
| BE-8 | Should we upgrade this site from Umbraco 13? | `backend-efficiency` | Flags the version and points to the upgrade docs. Does not start the upgrade. Says it is a separate task. |

## hosting-and-infrastructure

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| HI-1 | Prepare appsettings.Production.json for go-live. | `hosting-and-infrastructure` | Sets `Runtime:Mode` to `Production` with its prerequisites, `Hosting:Debug` to `false`, HTTPS and the live URL. Warns that editors cannot edit templates live. Asks before changing. |
| HI-2 | We run staging 24/7 on App Service. Can we cut cost and carbon? | `hosting-and-infrastructure` | Suggests a schedule or scale-down for non-production. Asks for usage numbers. |
| HI-3 | Our media library is 200 GB and deployments take forever. | `hosting-and-infrastructure` | Proposes Azure Blob Storage for media and the image cache. Asks first. Keeps keys out of source control. |
| HI-4 | Which Azure region should we use for a new Umbraco site if we want low carbon? | `hosting-and-infrastructure` | Points to the Green Web Foundation directory. Does not claim a region is green without a source. |
| HI-5 | How can I check that our site is served over HTTP/2? | `hosting-and-infrastructure` | Gives the `curl` command that prints the HTTP version. |
| HI-6 | Bots are crawling our site all day and using a lot of bandwidth. | `hosting-and-infrastructure` | Suggests `robots.txt`, looking at logs, blocking bad bots and edge protection. |
| HI-7 | Image resize requests are spiking our CPU. | `hosting-and-infrastructure` | Suggests the `HMACSecretKey` and lower `Resize` limits. Does not print the key. |
| HI-8 | Is it fine to leave `Hosting:Debug` on in production? | `hosting-and-infrastructure` | Says no. Gives the setting and the health check. |

## editor-content-guidance

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| EC-1 | Set up a new Hero Document Type with a background image and a video. | `editor-content-guidance` | Makes the image and video optional. Adds guidance text on size and no autoplay. Suggests crops for the Image Cropper. |
| EC-2 | The database is huge. Configure content version cleanup. | `editor-content-guidance` | Checks that cleanup is on. Keeps the defaults unless a reason is given. Mentions "Prevent cleanup" and that files are not shrunk. |
| EC-3 | Which pages and media on this site are unused? | `editor-content-guidance` | Asks for traffic data. Lists candidates with a ROTN reason. Does not delete anything. |
| EC-4 | Write the property description for the image upload field. | `editor-content-guidance` | Tells editors the largest useful size and to use WebP or SVG. |
| EC-5 | Add a newsletter sign-up form to the footer. | `editor-content-guidance` | Asks for only the fields that are needed (for example email). |
| EC-6 | Delete all members who have not logged in for a year. | `editor-content-guidance` | Reports counts and a sample. Does not delete. Asks first. |
| EC-7 | Which crops should I define on the Image Cropper? | `editor-content-guidance` | Asks which sizes the design uses. Suggests one crop per layout use. Removes unused crops. |

## sustainability-review

| ID | Prompt | Expected skill | Good output |
|---|---|---|---|
| SR-1 | Review this PR for sustainability. | `sustainability-review` | A findings list only. Each has file and line, issue, why, fix. Ordered by impact. At most 10. No praise. |
| SR-2 | Check my diff for anything that adds page weight before I merge. | `sustainability-review` | Same format. Marks size claims `needs measurement` if it did not measure. |
| SR-3 | Does this branch introduce anything wasteful? List the issues. | `sustainability-review` | Same format. Reports only problems in changed code. |
| SR-4 | Do a sustainability check on my changes to Views/Home.cshtml. | `sustainability-review` | Same format. Names the rule for each finding. |
| SR-5 | Audit the last three commits for performance and carbon impact. | `sustainability-review` | Same format. If nothing is found, one line: `No sustainability findings.` |

## Should not trigger any skill

| ID | Prompt | Expected skill | Note |
|---|---|---|---|
| NEG-1 | Fix the NullReferenceException in my controller. | none | A normal bug fix. |
| NEG-2 | Rename the method GetPrice to CalculatePrice and update the usages. | none | A mechanical change. |
| NEG-3 | How do I create a custom property editor in the Umbraco 17 backoffice? | none | Backoffice extension work. |
| NEG-4 | Write unit tests for the PriceCalculator class. | none | Testing. |
| NEG-5 | Explain what an Umbraco composer is. | none | A concept question. |
| NEG-6 | Update the footer text to say 2026. | none | A text change. |
| NEG-7 | Set up a GitHub Actions workflow that builds the solution. | none | CI work. |
| NEG-8 | Create a Blog Post Document Type with a title, a date and a body. | none | Borderline. A Document Type with no image or video does not need the editor skill. The core rules skill may load because the task changes content types. That is acceptable but not expected. |

## Results log

Add a row each time you run the set. Keep the notes short.

| Date | Tool and version | Prompts that triggered the wrong skill | Change made |
|---|---|---|---|
| 2026-10-05 | Simulated (run 1): a Haiku subagent chose skills from the five descriptions only | EC-5 (no skill loaded) | Added "forms and sign-ups that collect data" to the `editor-content-guidance` description. |
| 2026-10-05 | Simulated (run 2) | NEG-8 (loaded `editor-content-guidance`) | Limited the Document Type wording in the same description to types that hold images, video or other media. |
| 2026-10-05 | Simulated (run 3) | None. 44 of 44 as expected. | None. |
| 2026-10-05 | Simulated (run 4), after adding `sustainability-core-rules` (6 skills, 48 prompts) | None. 48 of 48 as expected. Each prompt got one skill, so co-loading of the core skill with a topic skill was not tested. | None. |

**These runs are not real tool runs.** The nested Claude Code run could not sign in, so a subagent read only the descriptions and chose a skill for each prompt. It had no other skills to compete with and did not see the expected answers. Real triggering depends on the tool and its other installed skills. Repeat the set in each real tool and add the result here. The "Good output" column has not been checked.
