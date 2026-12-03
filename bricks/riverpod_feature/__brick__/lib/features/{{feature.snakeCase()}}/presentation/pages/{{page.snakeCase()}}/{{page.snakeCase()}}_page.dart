import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/presentation/controllers/controllers.dart';

class {{page.pascalCase()}}Page extends StatelessWidget {
  const {{page.pascalCase()}}Page({
    super.key,
    required this.title,
    required this.endpoint,
  });

  final String title;
  final Uri endpoint;

  @override
  Widget build(BuildContext context) {
    final provider = {{controller.camelCase()}}ControllerProvider(endpoint);

    return BaseScaffold(
      appBar: BaseAppBar(title: title),
      body: Consumer(
        builder: (context, ref, child) {
          return AsyncValueWidget(
            value: ref.watch(provider),
            tryAgain: () => ref.invalidate(provider),
            data: (item) => Text(item.name),
          );
        },
      ),
    );
  }
}
