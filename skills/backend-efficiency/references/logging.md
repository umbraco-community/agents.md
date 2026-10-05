# Logging examples (rule B10)

Source: [Serilog settings](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/serilog). Applies to Umbraco 13 and later.

## Default (new projects)

```json
{
  "Serilog": {
    "MinimumLevel": {
      "Default": "Information",
      "Override": {
        "Microsoft": "Warning",
        "Microsoft.Hosting.Lifetime": "Information",
        "System": "Warning"
      }
    }
  }
}
```

Levels from most to least detail: `Verbose`, `Debug`, `Information`, `Warning`, `Error`, `Fatal`.

## Bad in production

```json
{
  "Serilog": {
    "MinimumLevel": {
      "Default": "Debug",
      "Override": {
        "Examine.Lucene.Providers.LuceneIndex": "Debug",
        "MyNamespace": "Verbose"
      }
    }
  }
}
```

Use this in `appsettings.Development.json` for a short time, or change it temporarily on a server while you diagnose a problem. Do not leave it in production settings.

## Limit the Umbraco log file

You can set limits on the Umbraco file sink. These values are the docs sample. Pick limits that fit the project.

```json
{
  "Serilog": {
    "WriteTo": [
      {
        "Name": "UmbracoFile",
        "Args": {
          "Enabled": "True",
          "RestrictedToMinimumLevel": "Warning",
          "RollingInterval": "Day",
          "RetainedFileCountLimit": 31
        }
      }
    ]
  }
}
```

`RestrictedToMinimumLevel: Warning` on this sink writes only warnings and above to the file, while other sinks keep their own level.

## Short-lived debug for a feature

Turn on debug for one namespace only, for example output caching:

```json
{
  "Serilog": {
    "MinimumLevel": {
      "Override": {
        "Umbraco.Cms.Web.Website.Caching": "Debug"
      }
    }
  }
}
```

Remove it when you have the answer.

## Check

Search `appsettings*.json` for `"Debug"` and `"Verbose"`. Read the settings for the production environment first.
