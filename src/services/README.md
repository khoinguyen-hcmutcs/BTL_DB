# Services_changes

`get_services()` exposes the service objects used by the API controllers.

| Service | Methods | Purpose |
|---|---|---|
| `areas` | `list`, `create`, `update`, `delete` | Manage areas and validate their manager |
| `tables` | `list`, `create`, `update`, `delete` | Manage tables by area |
| `menu_groups` | `list`, `create`, `update`, `delete` | Manage menu groups |
| `menu_items` | `list`, `create`, `update`, `delete` | Manage menu items, groups, and side-dish links |

Write operations require a manager. The repository layer handles MySQL queries and the documented reference checks, including preventing deletion of resources still in use.
