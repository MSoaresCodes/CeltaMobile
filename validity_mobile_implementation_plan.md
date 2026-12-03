# CeltaMobile Validity implementation plan

Build the enterprise-scoped Validity module under `lib/features/validity/`. Deliver each phase with its tests in the same change. Mirror implementation paths under `test/`, use entity factories and mocktail with explicit arguments, and run the focused tests before moving on.

## 1. Domain entities

- Define Equatable entities for a validity record, its compact product, search criteria and insert/update rows. Preserve separate identifiers for the validity record, enterprise, product and packing. Carry expiry date, decimal quantity, observations, update timestamp and audit user. The nested product supplies the display name and packing description.
- Model expiry as a calendar date. Insert accepts today or later and positive quantities. Update can correct an existing expired record. Group deletion takes an enterprise and packing.
- **Tests alongside entities:** add factories and equality/validation tests covering fractional quantities, yesterday versus today, and two packings of one product.

## 2. Data models and JSON

- Add BSF-prefixed entity/model pairs following the project conventions, with barrel exports and untyped Map decoding. Map the camel-case Validity contract. Encode expiry as `yyyy-MM-dd` without UTC conversion. Handle omitted observations and parse the audit timestamp separately.
- Search carries enterpriseCode, optional productPackingCodes, initialValidityDate and finalValidityDate. Insert and update carry enterpriseCode and rows. Insert rows identify product and packing. Update rows identify the existing record by code.
- **Tests alongside models:** check literal API-shaped fixtures in both directions, including nested product details, omitted optional fields, fractional quantities and a same-day search.

## 3. ECommerce datasource

- Add `IEcValidityDatasource` and `EcValidityDatasource`. Follow the SaleRequest datasource's injected HttpClient, EcRequestParams, working URL and authentication headers. Register the datasource with Riverpod.
- POST to `/api/Validity/Search`, `InsertProduct` and `Update` under the same prefix. Decode their JSON arrays. For `DeleteProduct`, POST with enterpriseCode and productPackingCode in the query string and accept HTTP 204 without decoding a response body. GET endpoints return examples only.
- **Tests alongside datasource:** cover every method's exact URL, headers, verb and payload, empty search arrays, successful writes, empty delete responses and API errors.

## 4. Repository

- Add `IEcValidityRepository` and its injected implementation following SaleRequest. Wire the provider. Expose domain inputs and results and use the existing session/enterprise request-parameter flow. Keep the route enterprise explicit through all four operations.
- **Tests alongside repository:** cover all four methods, model/entity conversion, preserved enterprise scope and error propagation.

## 5. Riverpod controllers

- Scope search state to the route enterprise. Track submitted filters and loading, empty, data and error states. Prevent stale responses after filters or enterprise change. The API returns a complete array.
- Add mutation handling for batch insert/update and group deletion. Preserve drafts on failure, prevent duplicate submissions, and refresh the current search after success. Keep API permission errors visible.
- **Tests alongside controllers:** override repositories and session providers. Cover each public action, filter changes, enterprise switching, mutation failures, duplicate submissions and refresh with the original filters.

## 6. Route and permission guard

- Add a named enterprise-scoped route under `lib/routing/routes/validity/` and register it in `routes.dart` and `app_router.dart`. Validate the enterprise path parameter against the current session's accessible enterprises.
- Register Validity in the existing BSF routine/resource mappings. Confirm the routine mapping used by the permission service. The API requires module access **1353** and browse **1354** for the initial list. Reuse `canAccessResourceStateControllerProvider` at the route boundary before mounting the page or starting Search. Apply the same guard to any child entry points.
- Preserve the home module enablement flow in `try_access_module_controller.dart`. Its tap handler alone cannot protect deep links or browser reloads. Pending access shows loading. Denied or failed checks keep protected data unloaded and show the existing localized feedback. Apply this rule in debug builds too.
- **Tests alongside routing:** exercise named navigation and direct URLs with allowed, denied, pending and failed permissions, an invalid enterprise and a session change. Assert that denied or pending access makes zero Validity requests.

## 7. Home module and UI

- Add `Modules.validity` and update the home registration used by `modules_widget.dart`, including `buttons_by_module_items.dart`, name, icon, localization, stock group and existing favorites/enablement mappings. Preserve existing persisted module identifiers. Open the guarded route for the selected enterprise.
- Show the product name, packing description, expiry, quantity and observations. Support packing and inclusive date filters, reset, retry and empty states. Reuse the project's product/packing selector for insertion and shared widgets for forms and feedback.
- Expose insert, update and delete according to BSF permissions **1355**, **1357** and **1358**. Insert can add multiple rows. Update edits a specific validity code. Before deletion, identify the product and packing and explicitly confirm removal of **all expiry dates for that packing in this enterprise**.
- **Tests alongside widgets:** cover home navigation/favorites, list states, product and packing selection, action permissions, form validation, editable fields, batch submission and cancel/confirm group deletion. Finish with the affected mobile tests and static analysis.
