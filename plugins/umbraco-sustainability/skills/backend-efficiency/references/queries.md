# Query examples (rules B4, B5, B6, B7)

Source: [Common pitfalls](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/application-code/common-pitfalls). Applies to Umbraco 13 and later.

## Bad: walk the whole tree for a menu

If the site has 10,000 nodes, this reads all of them to find a few at level 2.

```cshtml
<ul>
    <li><a href="@Model.Root().Url()">@Model.Root().Name</a></li>
    @foreach (var node in Model.Root().DescendantsOrSelf().Where(x => x.Level == 2))
    {
        <li><a href="@node.Url()">@node.Name</a></li>
    }
</ul>
```

## Good: ask for children, and call Root() once

```cshtml
@{
    var root = Model.Root();
}
<ul>
    <li><a href="@root.Url()">@root.Name</a></li>
    @foreach (var node in root.Children())
    {
        <li><a href="@node.Url()">@node.Name</a></li>
    }
</ul>
```

`Descendants` is fine when you know the number of nodes is small.

## Fixed content: keep the IDs

If you always show the same four items, keep their IDs (in a setting or a property on the root node) and fetch them with `Umbraco.Content(id)`. This is faster than finding them by walking the tree.

## Bad: services in a view

```cshtml
@inject IContentService ContentService
@{
    var item = ContentService.GetById(Model.Id); @* goes to the database *@
}
```

Use the published content that the page already has (`Model`, `Umbraco.Content(...)`).

## Bad: changing data stored as content

```csharp
// Every page view saves a content version.
var content = _contentService.GetById(id);
content.SetValue("views", content.GetValue<int>("views") + 1);
_contentService.Save(content);
```

Count views in analytics or in a custom table. Do not use content nodes for it.

## Startup work

Bad:

```csharp
public class WarmUp : INotificationHandler<UmbracoApplicationStartingNotification>
{
    public void Handle(UmbracoApplicationStartingNotification notification)
        => LoadAllProductsFromExternalApi(); // runs on every restart
}
```

Better: load on first use.

```csharp
private readonly Lazy<IReadOnlyList<Product>> _products = new(LoadProducts);
```

## Check

Search the project for:

- `.Descendants(` and `.DescendantsOrSelf(` in `.cshtml` and `.cs`
- `@inject I*Service` in `.cshtml`
- `.Save(` or `SaveAndPublish(` in code that runs per request
- `UmbracoApplicationStartingNotification`
