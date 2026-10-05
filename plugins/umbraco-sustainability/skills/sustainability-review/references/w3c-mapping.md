# W3C Web Sustainability Guidelines mapping

The [Web Sustainability Guidelines (WSG)](https://w3c.github.io/sustainableweb-wsg/) are a general standard. This table shows which Umbraco rule in this repo matches which guideline. Guideline names are copied from the WSG page. Tools and reporting advice is on the [STAR page](https://w3c.github.io/sustainableweb-ig/docs/star.html).

| WSG guideline | Section | Rules here |
|---|---|---|
| Optimize media to reduce resource use | User Experience Design | F1, F2, F3, F8, F9, E1, E2, E3 |
| Use optimized web typography | User Experience Design | F4 |
| Design efficient and streamlined user journeys | User Experience Design | E7 |
| Audit and test for bugs or issues requiring resolution | User Experience Design | Measurement steps in the core rules |
| Set goals based on performance and energy impact | Web Development | Page weight budget in the core rules |
| Minify and remove unused code | Web Development | F6 |
| Modularize bandwidth-heavy components | Web Development | F6 note: avoid over-splitting. See "Not rules" in `frontend-page-weight` |
| Treat third parties the same as first parties | Web Development | F5 |
| Defer the loading of non-critical resources | Web Development | F3 |
| Use media queries that support sustainability goals | Web Development | F10 |
| Use dependencies sparingly and maintain them | Web Development | core rules (ask before adding), B12 |
| Use the latest stable language version | Web Development | B12 |
| Reduce the number and complexity of database queries | Web Development | B4, B5, B6 |
| Use sustainable hosting | Hosting, Infrastructure, and Systems | H3 |
| Optimize caching and support offline access | Hosting, Infrastructure, and Systems | F7, B1, B2, B9 |
| Reduce data transfer with compression | Hosting, Infrastructure, and Systems | F6 |
| Use Content Delivery Networks (CDNs) when beneficial | Hosting, Infrastructure, and Systems | H6 |
| Ensure infrastructure fits project requirements | Hosting, Infrastructure, and Systems | H1, H2, H4, H5 |
| Define the frequency of data refreshes | Hosting, Infrastructure, and Systems | B1, B2 (cache durations), B8 (job periods) |
| Store data according to the needs of your users | Hosting, Infrastructure, and Systems | E4, E5, E6, B10 |

## Not covered here

The WSG also has a Business Strategy and Product Management section (strategy, advocates, training, impact calculation). These are for people, not for code agents. This repo does not cover them.
