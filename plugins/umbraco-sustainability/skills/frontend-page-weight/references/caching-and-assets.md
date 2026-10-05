# Caching, fonts and third parties (rules F4 to F7)

## Static file cache headers (F7)

The [Response caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/caching/response-caching) page has a full sample. It sets `Cache-Control: public, max-age=<365 days>` for chosen file extensions and skips the backoffice path. In short:

```csharp
public class ConfigureStaticFileOptions : IConfigureOptions<StaticFileOptions>
{
    public void Configure(StaticFileOptions options)
        => options.OnPrepareResponse = ctx =>
        {
            // Skip backoffice files. Cache only file types whose URL changes when the file changes.
        };
}

builder.Services.AddTransient<IConfigureOptions<StaticFileOptions>, ConfigureStaticFileOptions>();
```

Copy the full sample from the docs, not this outline.

Rules for a long max-age:

- Use it only for files with a versioned name or query string. Without that, visitors keep an old file after you change it.
- Do not apply it to HTML pages. For server-side page caching see the `backend-efficiency` skill.

## Imaging cache headers (F7)

```json
{
  "Umbraco": {
    "CMS": {
      "Imaging": {
        "Cache": {
          "BrowserMaxAge": "7.00:00:00"
        }
      }
    }
  }
}
```

`BrowserMaxAge` is the time a browser keeps a processed image. The default is 7 days. After you change cache settings, clear the media cache. See [Imaging settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/imagingsettings).

## Fonts (F4)

Bad: a font from another host, with many weights.

```html
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@100;200;300;400;500;600;700;800;900" rel="stylesheet" />
```

Good: system fonts.

```css
body {
    font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
}
```

If a brand font is required: self-host one or two WOFF2 files, subset them, and ask the user before you add them.

## Third parties (F5)

Before adding one, write down:

1. What it does for the visitor.
2. How many requests and how many kB it adds (measure with the Network tab).
3. Whether it can load only after a click.

Then ask the user. Do not add it first.

## Check for compression (F6)

```bash
curl -sI -H "Accept-Encoding: br, gzip" https://example.com/css/site.css | grep -i content-encoding
```

A text file with no `content-encoding` header is not compressed.
