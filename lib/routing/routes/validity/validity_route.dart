import 'package:celta_inventario/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

RouteBase validityRoute({Widget Function(BuildContext, int)? pageBuilder}) =>
    GoRoute(
      path: ':enterpriseCode/validity',
      name: Routes.validity.name,
      builder: (context, state) {
        final code = int.tryParse(state.pathParameters['enterpriseCode']!);
        if (code == null || code <= 0) return const NotFoundPage();
        return (pageBuilder ?? _buildPlaceholder)(context, code);
      },
    );

Widget _buildPlaceholder(BuildContext context, int enterpriseCode) =>
    Scaffold(appBar: AppBar()); //TODO change to the correct page in the future
