import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/presentation/controllers/controllers.dart';

class {{page.pascalCase()}}Page extends StatelessWidget {
  const {{page.pascalCase()}}Page({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: BaseAppBar(title: title),
      body: Consumer(
        builder: (context, ref, child) {
          final message = ref.watch(
            {{controller.camelCase()}}ControllerProvider.select((state) => state.message),
          );
          return BaseText(message);
        },
      ),
    );
  }
}
