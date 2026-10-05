---
name: hosting-and-infrastructure
description: Make Umbraco hosting and infrastructure more efficient. Covers Production runtime mode, debug compilation mode, hosting provider and region choice, right-sizing and autoscaling, switching off idle dev and staging environments, CDN and HTTP/2, Azure Blob Storage for media and the image cache, imaging limits and HMAC key, and blocking bad bots. Use when asked about Umbraco deployment, appsettings.Production.json, runtime mode, health checks, hosting choice, App Service or AKS sizing, CDN, media storage, infrastructure as code, or reducing hosting cost or carbon.
license: MIT
compatibility: Umbraco 13 and later unless a rule says otherwise. Many rules are configuration checks. Hosting rules are judgement calls that need the user's input.
---

# Hosting and infrastructure

Most of these changes affect how the site starts or what it costs. **Ask before you change them.** Explain the effect in one line.

Settings examples are in [references/runtime-and-config.md](references/runtime-and-config.md).

## Rules

### H1. Use Production runtime mode in production

- **Do:** Set `Umbraco:CMS:Runtime:Mode` to `Production` in `appsettings.Production.json`. Prepare the project first: publish in Release, compile Razor views at build, `ModelsMode` set to `Nothing`, `Global:UseHttps` on, and `WebRouting:UmbracoApplicationUrl` set to the live URL. Work in `Development` mode while you build.
- **Why:** It turns off runtime view compilation and in-memory model generation, which are only needed during development.
- **Check:** Read the setting in the production appsettings. Run `dotnet publish --configuration Release` and start the site with the production settings. If a prerequisite is missing, startup fails with a `BootFailedException`. That is a useful signal.
- **Docs:** [Runtime modes](https://docs.umbraco.com/umbraco-cms/run-in-production/runtime-modes)
- **Warning:** With Production mode, editors cannot edit templates or generate models on the live site. Tell the user before you change it. Do not change the mode when the build setup does not meet the prerequisites.

### H2. Turn debug mode off in production

- **Do:** Set `Umbraco:CMS:Hosting:Debug` to `false` in the production settings. Run the **Debug compilation mode** health check (Settings, Health Check) in the backoffice.
- **Why:** The Umbraco docs say debug mode can slow a site a lot and use more memory.
- **Check:** Search `appsettings*.json` for `"Debug": true` under `Hosting`. The health check shows green.
- **Docs:** [Debug compilation mode health check](https://docs.umbraco.com/umbraco-cms/run-in-production/infrastructure-and-ops/health-check/guides/debugcompilationmode)

### H3. Choose a hosting provider that uses renewable energy

- **Do:** When the user chooses or changes a host or region, suggest providers that publish renewable energy information. Use the Green Web Foundation directory. Prefer managed platform services (PaaS or SaaS) over servers that you patch yourself. Avoid on-premises hosting unless it is required.
- **Why:** The energy source and the use of shared hardware decide most of the footprint.
- **Check:** Look up the provider and region in the [Green Web Foundation directory](https://www.thegreenwebfoundation.org/tools/directory/). This is a judgement call. Do not claim a provider is green without a source.
- **Docs:** [Hosting](https://docs.umbraco.com/sustainability-best-practices/infrastructure/hosting)

### H4. Do not over-provision. Scale on demand

- **Do:** In infrastructure code (Bicep, Terraform, Helm, pipeline files), do not set fixed large sizes or many instances without a measured reason. Suggest autoscaling and ask for the metrics that support the size.
- **Why:** An idle server uses energy and does no work.
- **Check:** Read CPU and memory metrics for the app (for example in Azure Monitor). If the average use is low, flag it. Report the numbers.
- **Docs:** [Hosting](https://docs.umbraco.com/sustainability-best-practices/infrastructure/hosting)

### H5. Switch off dev and test environments when nobody uses them

- **Do:** For dev, test and staging, suggest a schedule that stops or scales down the environment at night and at weekends. Keep environments in infrastructure as code so you can create them again.
- **Why:** Resources that run with no users are waste.
- **Check:** Search infrastructure files for schedules or autoscale rules on non-production environments.
- **Docs:** [Hosting](https://docs.umbraco.com/sustainability-best-practices/infrastructure/hosting)

### H6. Serve over HTTP/2 or HTTP/3 and use a CDN for static files and media

- **Do:** Check that the host or CDN serves HTTP/2 or later. Suggest a CDN for static files and media. Do not put pages that change per user in a CDN without a plan for cache rules.
- **Why:** HTTP/2 sends data more efficiently. A CDN serves files from a nearby location.
- **Check:** `curl -s -o /dev/null -w '%{http_version}\n' https://<site>` prints `2` or `3`.
- **Docs:** [Architecture](https://docs.umbraco.com/sustainability-best-practices/infrastructure/architecture)

### H7. For large media libraries, propose Azure Blob Storage for media and the image cache

- **Do:** If the site is on Azure and the media library is large, or deployments are slow because of media, propose `Umbraco.StorageProviders.AzureBlob` and `Umbraco.StorageProviders.AzureBlob.ImageSharp`. Ask first, because it adds packages and an Azure resource. Keep the connection string out of source control (use Key Vault, user secrets or environment variables).
- **Why:** Media no longer travels with each deployment, and the image cache lives outside the app.
- **Check:** Look for the two packages and the `Umbraco:Storage:AzureBlob:Media` section. Do not commit account keys.
- **Docs:** [Azure Blob Storage for media and the ImageSharp cache](https://docs.umbraco.com/umbraco-cms/extend-your-project/server-side-extensions/filesystemproviders/azure-blob-storage)

### H8. Limit image processing work

- **Do:** Keep the `Umbraco:CMS:Imaging:Resize` limits (`MaxWidth` and `MaxHeight`, default 5000) at or below what the design needs. Set `Umbraco:CMS:Imaging:HMACSecretKey` so that only URLs made by your site are processed. Run the health check that checks the key.
- **Why:** Without a signed URL, anyone can ask the server to resize images many times. That wastes CPU. Smaller limits cap the work for one request.
- **Check:** Read the `Imaging` section. The HMAC health check passes.
- **Docs:** [Imaging settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/imagingsettings)
- **Version:** Projects created on Umbraco 17.2 or earlier do not get a key automatically. `VERIFY:` the first version that has the health check.
- **Warning:** The key is a secret. Do not print it, and do not commit it. Use the same key in all environments.

### H9. Block bad bots and put DDoS protection in front

- **Do:** Provide a `robots.txt` for the paths bots should not crawl. Look at access logs for unknown bots with high traffic, and suggest blocking them. Suggest DDoS protection at the edge (for example Cloudflare, Akamai or Azure DDoS Protection).
- **Why:** Bot traffic uses bandwidth and compute that serve nobody.
- **Check:** `robots.txt` exists and is served. Log or CDN reports show bot traffic share. This is a judgement call.
- **Docs:** [Security and bots](https://docs.umbraco.com/sustainability-best-practices/infrastructure/security-and-bots)

## Cache store for several servers

By default the output cache (website and Delivery API, Umbraco 17 and later) is in memory on each server. Eviction messages keep the servers consistent. Docs say to start with this. Consider a shared Redis store only when there are many servers (four or more), large cached pages, frequent scale-out, or a need to keep the cache across deployments. Redis adds a network call per request and an extra service to run. See [Website output caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/caching/website-output-caching).

## Not Umbraco rules (do not apply them as rules)

The sustainability docs recommend serverless functions and microservices for some cases. Do not suggest changing the architecture of an Umbraco site for this reason alone. Mention it only if the user asks.
