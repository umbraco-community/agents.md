# Housekeeping details (rules E4, E5, E6)

Applies to Umbraco 13 and later.

## Content version cleanup settings (E4)

From [Content version cleanup](https://docs.umbraco.com/umbraco-cms/develop-with-umbraco/configuration/content-version-cleanup):

```json
{
  "Umbraco": {
    "CMS": {
      "Content": {
        "ContentVersionCleanupPolicy": {
          "EnableCleanup": true,
          "KeepLatestVersionPerDayForDays": 90,
          "KeepAllVersionsNewerThanDays": 7
        }
      }
    }
  }
}
```

What the default policy does:

- Keeps every version from the last 7 days.
- After 7 days, keeps only the last version saved on each day.
- Deletes all versions older than 90 days.
- Never deletes the published version.
- Never deletes a version marked "Prevent cleanup".

The History section (audit log) is not cleared.

Bad:

```json
"ContentVersionCleanupPolicy": { "EnableCleanup": false }
```

Do not set this without a written reason (for example a legal need to keep all versions). If one Document Type needs it, use the per-Document Type override in the backoffice instead of turning cleanup off for all.

## Finding large media (E3, E5)

The agent does not need the backoffice for a first look. If the media folder is on disk:

```bash
# The 20 largest files in the media folder (GNU find, for example in Git Bash or Linux)
find wwwroot/media -type f -printf '%s %p\n' | sort -rn | head -20
```

If the media is in Azure Blob Storage, list blobs by size with the tool the user has (portal, Storage Explorer, or `az storage blob list`). Report file name, size and where it is used if you can find it. Do not delete.

## Audit routine (E5)

Give the user a list in this form:

| Item | Type | Last edited | Traffic (period) | ROTN reason | Suggested action |
|---|---|---|---|---|---|

- ROTN: Redundant, Outdated, Trivial, Not necessary.
- Traffic comes from the user's analytics. If there is none, leave the column empty and say so.
- Suggested action is "review" or "unpublish" or "delete". The editor decides.

## Members and mailing lists (E6)

The docs suggest removing users who have not logged in for 365 days and pruning mailing lists by engagement. Report counts and a sample. Check the privacy policy for the site. Removing members changes data that people own, so always ask first.
