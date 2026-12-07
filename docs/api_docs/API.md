# API Documentation

Example base URL: `http://localhost:5000`

Error responses use the body `{ "message": "string" }`. The HTTP status code tells the client what kind of error it is.

The API follows the system description in the report (sections 1.2 and 2). The constraints in section 3 are used only where they refer to things the description defines. See `CHANGES.md` for what changed and the open points.

## Data model used by the API

| Resource | Entities and attributes in the system description |
|---|---|
| auth, employees, managers | Account: unique employee ID, one-way password hash, full name (last name + first name). Staff: hire date. Manager: management level, and every function of a staff member. An employee can have several phone numbers |
| shifts | Shift ID, open time, close time, opening cash, status. Opened by one employee, optionally confirmed by a manager |
| menu-items | Item ID, name, list price, sale status, side-dish flag. Belongs to at least one group. A side dish is a regular item hidden from the main menu; a main item can have many side dishes attached, and a side dish can be attached to many items |
| menu-groups | Group ID, name |
| areas, tables | Area: ID, name, one manager, virtual flag, table count (derived). Table: ID, name, one area, service status (derived from orders and payments) |
| orders | Order ID, creation time, status, note, one employee, one shift, one or more tables. Item lines (quantity, unit price at order time); side dishes are ordinary item lines |
| invoices | One invoice per order: issue time, status, total (derived from quantity and unit price) |
| payments, payment-methods | Method: ID, name, online flag, read-only list. Payment: a log record that is read-only after creation, the receipt shown to the customer and the basis of revenue: ID, time, amount, status, method, optional note with transaction information. One method per invoice |
| reports | Revenue is calculated from the payments of the invoices of the orders, per shift and per day. No entity of its own |

## Auth

| Method | URL | Description | Doc |
|---|---|---|---|
| `POST` | `/api/auth/login` | Log in | [login.md](auth/login.md) |
| `GET` | `/api/auth/me` | Get the logged-in user | [get-current-user.md](auth/get-current-user.md) |
| `POST` | `/api/auth/logout` | Log out | [logout.md](auth/logout.md) |

## Menu Items

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/menu-items?search={search}&group_id={group_id}&status={status}&is_side_dish={is_side_dish}&sort={sort}` | List, search, filter and sort menu items | [get-menu-items.md](menu-items/get-menu-items.md) |
| `POST` | `/api/menu-items` | Add a menu item | [create-menu-item.md](menu-items/create-menu-item.md) |
| `PATCH` | `/api/menu-items/{id}` | Edit a menu item | [update-menu-item.md](menu-items/update-menu-item.md) |
| `DELETE` | `/api/menu-items/{id}` | Delete a menu item | [delete-menu-item.md](menu-items/delete-menu-item.md) |

## Menu Groups

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/menu-groups` | List menu groups | [get-menu-groups.md](menu-groups/get-menu-groups.md) |
| `POST` | `/api/menu-groups` | Add a menu group | [create-menu-group.md](menu-groups/create-menu-group.md) |
| `PATCH` | `/api/menu-groups/{id}` | Rename a menu group | [update-menu-group.md](menu-groups/update-menu-group.md) |
| `DELETE` | `/api/menu-groups/{id}` | Delete a menu group | [delete-menu-group.md](menu-groups/delete-menu-group.md) |

## Areas

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/areas?is_virtual={is_virtual}` | List areas | [get-areas.md](areas/get-areas.md) |
| `POST` | `/api/areas` | Add an area | [create-area.md](areas/create-area.md) |
| `PATCH` | `/api/areas/{id}` | Edit an area | [update-area.md](areas/update-area.md) |
| `DELETE` | `/api/areas/{id}` | Delete an area | [delete-area.md](areas/delete-area.md) |

## Tables

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/tables?area_id={area_id}` | List tables by area | [get-tables.md](tables/get-tables.md) |
| `POST` | `/api/tables` | Add a table | [create-table.md](tables/create-table.md) |
| `PATCH` | `/api/tables/{id}` | Edit a table | [update-table.md](tables/update-table.md) |
| `DELETE` | `/api/tables/{id}` | Delete a table | [delete-table.md](tables/delete-table.md) |

## Shifts

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/shifts?status={status}` | List shifts, filter by status | [get-shifts.md](shifts/get-shifts.md) |
| `POST` | `/api/shifts` | Open a shift | [open-shift.md](shifts/open-shift.md) |
| `GET` | `/api/shifts/{id}` | View a shift | [get-shift.md](shifts/get-shift.md) |
| `POST` | `/api/shifts/{id}/close` | Close a shift | [close-shift.md](shifts/close-shift.md) |
| `POST` | `/api/shifts/{id}/approve` | Manager approves a closed shift | [approve-shift.md](shifts/approve-shift.md) |

## Orders

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/orders?status={status}` | List orders | [get-orders.md](orders/get-orders.md) |
| `POST` | `/api/orders` | Create an order | [create-order.md](orders/create-order.md) |
| `PATCH` | `/api/orders/{id}` | Edit the note and quantities of an order being served | [update-order.md](orders/update-order.md) |

## Payment Methods

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/payment-methods` | List payment methods | [get-payment-methods.md](payment-methods/get-payment-methods.md) |

## Invoices

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/invoices?status={status}` | List invoices | [get-invoices.md](invoices/get-invoices.md) |
| `POST` | `/api/invoices` | Create an invoice for an order | [create-invoice.md](invoices/create-invoice.md) |
| `GET` | `/api/invoices/{order_id}` | View an invoice by order ID | [get-invoice.md](invoices/get-invoice.md) |
| `POST` | `/api/invoices/{order_id}/payments` | Pay an invoice | [pay-invoice.md](invoices/pay-invoice.md) |

## Payments

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/payments?from={from}&to={to}` | List payments (read-only log) | [get-payments.md](payments/get-payments.md) |
| `GET` | `/api/payments/{id}` | View a payment | [get-payment.md](payments/get-payment.md) |

## Employees

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/employees?search={search}&role={role}` | List, search and filter employees | [get-employees.md](employees/get-employees.md) |
| `GET` | `/api/employees/{id}` | View an employee | [get-employee.md](employees/get-employee.md) |
| `POST` | `/api/employees` | Add an employee | [create-employee.md](employees/create-employee.md) |
| `PATCH` | `/api/employees/{id}` | Update an employee | [update-employee.md](employees/update-employee.md) |
| `DELETE` | `/api/employees/{id}` | Delete an employee | [delete-employee.md](employees/delete-employee.md) |

## Managers

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/managers` | List managers to choose from | [get-managers.md](managers/get-managers.md) |

## Reports

| Method | URL | Description | Doc |
|---|---|---|---|
| `GET` | `/api/reports/shift-revenue?shift_id={shift_id}` | Revenue of a shift | [get-shift-revenue.md](reports/get-shift-revenue.md) |
| `GET` | `/api/reports/revenue?from={from}&to={to}` | Revenue by day | [get-revenue.md](reports/get-revenue.md) |

