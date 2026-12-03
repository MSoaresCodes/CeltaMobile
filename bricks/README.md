# CeltaMobile Mason bricks

In VS Code, run **Generate Riverpod Feature** from Run and Debug. Enter a
feature name such as `stock_audit` in the terminal. The launcher uses the same
name for the page and controller and generates under `lib/features/stock_audit`.
You can also run `dart tool/generate_feature.dart` from the app root.

Run these commands from the app root with Mason CLI installed.

```sh
mason get
mason make riverpod_feature --feature stock_audit --page stock_audit --controller stock_audit --on-conflict skip
mason make riverpod_page --feature stock_audit --page audit_details --controller audit_details --on-conflict skip
```

Use a new feature name for `riverpod_feature`. It generates an Equatable entity,
a model with JSON and entity conversions, an HTTP datasource, a repository,
Riverpod providers, and a page. The page takes a title and an endpoint, and the
sample model expects a JSON object with a string `name`. Adapt the request and
fields to your API contract.

Use a new page and controller name within an existing feature for
`riverpod_page`. Export its controller from the feature's
`presentation/controllers/controllers.dart` and its page barrel from
`presentation/pages/pages.dart`. Create either barrel if the feature does not
already have one.

Keep the app's Riverpod code generation watcher running to create the
`.g.dart` files. To make a generated page navigable, add its route and enum
entry under `lib/routing` and register the route in the app router.
