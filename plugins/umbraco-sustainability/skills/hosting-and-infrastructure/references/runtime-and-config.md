# Runtime and configuration examples (rules H1, H2, H8)

Applies to Umbraco 13 and later. Source: [Runtime modes](https://docs.umbraco.com/umbraco-cms/run-in-production/runtime-modes) and [Imaging settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/imagingsettings).

## Modes

`Umbraco:CMS:Runtime:Mode` has three values:

| Mode | Use | Note |
|---|---|---|
| `BackofficeDevelopment` | Default. Develop from the backoffice. | No prerequisites. |
| `Development` | Develop from an IDE or `dotnet watch`. | Turns off in-memory model generation. `ModelsMode` must not be `InMemoryAuto`. |
| `Production` | Live site. | Needs Release build, compiled views and the settings below. |

## Development settings

```json
{
  "Umbraco": {
    "CMS": {
      "Runtime": { "Mode": "Development" },
      "ModelsBuilder": { "ModelsMode": "SourceCodeAuto" }
    }
  }
}
```

To compile Razor views at build, remove these from the `.csproj`:

```xml
<RazorCompileOnBuild>false</RazorCompileOnBuild>
<RazorCompileOnPublish>false</RazorCompileOnPublish>
```

Keep `<CopyRazorGenerateFilesToPublishDirectory>true</CopyRazorGenerateFilesToPublishDirectory>`. The docs say the CMS needs it.

## Production settings (`appsettings.Production.json`)

```json
{
  "Umbraco": {
    "CMS": {
      "Runtime": { "Mode": "Production" },
      "Hosting": { "Debug": false },
      "Global": { "UseHttps": true },
      "ModelsBuilder": { "ModelsMode": "Nothing" },
      "WebRouting": { "UmbracoApplicationUrl": "https://www.example.com/" }
    }
  }
}
```

`UmbracoApplicationUrl` is the live address. Umbraco uses it in emails such as password resets. Replace the example value.

Publish with:

```bash
dotnet publish --configuration Release
```

## Bad

```json
{
  "Umbraco": {
    "CMS": {
      "Hosting": { "Debug": true }
    }
  }
}
```

in a production settings file.

## Imaging

```json
{
  "Umbraco": {
    "CMS": {
      "Imaging": {
        "Resize": { "MaxWidth": 2400, "MaxHeight": 2400 },
        "HMACSecretKey": "<set from a secret store, not from source control>"
      }
    }
  }
}
```

The `Resize` numbers here are an example. The default is 5000. Choose a limit from the widest image the design shows. The key should be random and about 64 bytes. Load it from a secret store.

## Checks

```bash
# Debug mode or wrong runtime mode in committed settings
grep -rn --include="appsettings*.json" -E '"Debug": *true|"Mode"' .

# HTTP version served
curl -s -o /dev/null -w '%{http_version}\n' https://<site>
```
