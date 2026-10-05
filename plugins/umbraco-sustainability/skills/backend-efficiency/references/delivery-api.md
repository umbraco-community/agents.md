# Delivery API examples (rules B2 and B3)

Source: [Property expansion and limiting](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/headless-and-apis/content-delivery-api/property-expansion-and-limiting). Applies to Umbraco 13 and later.

Two defaults to remember:

1. Expandable properties are **not** expanded. You must ask for them.
2. All properties are returned. You can limit them.

Expansion and limiting work for pickers (content, media, multinode tree) and block-based editors (Block List, Block Grid, Rich Text with blocks).

## Bad: expand everything

```http
GET /umbraco/delivery/api/v2/content/item/my-post/?expand=properties[$all]
```

Every expandable property is built and sent, with all of its nested properties.

## Good: expand and limit what the page shows

A blog post card shows the excerpt, tags and the alt text of the cover image:

```http
GET /umbraco/delivery/api/v2/content/item/my-post/
    ?fields=properties[excerpt,tags,coverImage[properties[altText]]]
    &expand=properties[coverImage]
```

## List calls

For lists, ask for the fields a card needs. Use a small `take` that matches the page size. Do not fetch a full list and cut it in the client.

## Output caching

Settings for B2 (from the [Output caching](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/headless-and-apis/content-delivery-api/output-caching) page):

```json
{
  "Umbraco": {
    "CMS": {
      "DeliveryApi": {
        "Enabled": true,
        "OutputCache": {
          "Enabled": true,
          "ContentDuration": "00:15:00",
          "MediaDuration": "01:00:00"
        }
      }
    }
  }
}
```

The values here come from the docs sample. Pick durations that match how often editors publish. Defaults are 10 seconds for both.

Do not use output caching when the API output is personalised, when editors need changes live at once (Umbraco 13 to 16), or when a property value converter returns a value that must change on every request.

Preview requests are never cached. The cache is in memory on each server by default. Use a shared store (Redis) only for large clusters. See [hosting-and-infrastructure](../../hosting-and-infrastructure/SKILL.md).

## Check

- Search the frontend code for `expand=` and `$all`.
- Make the same request twice. The second response should have an `Age` header when output caching is on.
- Compare the response size before and after you add `fields`.
