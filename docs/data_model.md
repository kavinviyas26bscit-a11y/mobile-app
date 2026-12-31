# Dativa offline data model

The domain models in `lib/domain/models` are immutable records with local string IDs. Their `toJson` and `fromJson` methods make them suitable for a small local database or JSON-backed store without requiring a server.

## Records

| Record | Purpose | Main fields |
| --- | --- | --- |
| `CalendarPlan` | A named community effort that can group scheduled items | `id`, `title`, `description`, `startDate`, optional `endDate`, `createdAt`, optional `updatedAt` |
| `DatedActivity` | A dated task or community update | `id`, optional `planId`, `title`, `description`, `date`, `type`, optional `isCompleted`, timestamps |
| `Milestone` | A dated goal or achievement, optionally part of a plan | `id`, optional `planId`, `title`, `description`, `date`, `isCompleted`, timestamps |

`DatedActivity.isCompleted` is set for tasks and left null for updates. Milestones have their own completion flag. `planId` is a nullable string reference, so standalone activities and milestones are supported.

The dashboard and browsing screens use `CommunityActivity`, a compact projection created from a `DatedActivity` or `Milestone`. This keeps presentation code independent from how records are stored.

## Offline storage shape

`DativaRepository` stores plans, dated activities, and milestones as separate JSON collections in `shared_preferences`, each keyed by its own versioned preference key. Query activities and milestones by `date`, and use `planId` to show all items belonging to a plan. Dates serialize as ISO-8601 strings and round-trip through `DateTime.parse`.

IDs are generated locally by `DativaStore`. Schema migrations are not implemented yet; the versioned keys leave room for a future migration when the record shape changes.
