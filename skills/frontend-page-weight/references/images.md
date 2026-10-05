# Image examples (rules F1, F2, F3)

Applies to Umbraco 13 and later. The `GetCropUrl` calls below follow the [Rendering media](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/templating-and-rendering/design/rendering-media) and [Image Cropper](https://docs.umbraco.com/umbraco-cms/model-your-content/property-editors/built-in-umbraco-property-editors/image-cropper) docs. Check the overloads in the project's Umbraco version before you copy them.

## Bad: the original upload

```cshtml
@* A 4000 px wide photo is sent to every visitor, also on a phone. *@
<img src="@Model.HeroImage.Url()" alt="@Model.HeroImage.Name" />
```

## Good: a crop or a maximum width

```cshtml
@* Uses the crop "hero" that is set on the Image Cropper data type. *@
<img src="@Model.HeroImage.GetCropUrl("hero")" alt="@Model.HeroImage.Name" />

@* No crop needed. Scale down to at most 800 px wide and keep the shape. *@
<img src="@mediaItem.GetCropUrl(width: 800)" alt="@mediaItem.Name" />
```

## Good: WebP

`furtherOptions` passes extra ImageSharp.Web commands. `format` changes the file type.

```cshtml
<img src="@Model.HeroImage.GetCropUrl("hero", furtherOptions: "&format=webp")" alt="@Model.HeroImage.Name" />
```

## Good: several widths with a fallback

Use this when a content image fills different widths on different screens. Use a real `alt` text from the content, not the file name, when the editor provides one.

```cshtml
@{
    var small = Model.HeroImage.GetCropUrl(width: 400, furtherOptions: "&format=webp");
    var large = Model.HeroImage.GetCropUrl(width: 800, furtherOptions: "&format=webp");
    var fallback = Model.HeroImage.GetCropUrl(width: 800);
}
<picture>
    <source type="image/webp" srcset="@small 400w, @large 800w" sizes="(min-width: 800px) 800px, 100vw" />
    <img src="@fallback" alt="@Model.HeroImage.Name" width="800" loading="lazy" />
</picture>
```

- Remove `loading="lazy"` if this is the main image at the top of the page.
- Set `width` and `height` so the layout does not jump while the image loads.

## Crops on the data type

Set the crops on the Image Cropper data type to the sizes the design uses. Then editors pick a known size and the template asks for it by alias. Do not leave one very large default crop.

## Quality

`GetCropUrl` has a `quality` parameter. Lower it only after you compare the result by eye. Report the size before and after.

## Check

1. Open the page with the cache disabled.
2. In the Network tab, filter by `Img`.
3. Each image is close to its displayed size, and the type is `image/webp` when you asked for it.
