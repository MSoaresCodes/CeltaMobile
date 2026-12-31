import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';

class ProductSearchState {
  final ProductSearchParams? criteria;
  final ProductPageEntity? page;
  final int? loadingPage;
  final int? failedPage;
  final Object? error;
  final Object detailsContext;

  ProductSearchState({
    this.criteria,
    this.page,
    this.loadingPage,
    this.failedPage,
    this.error,
    Object? detailsContext,
  }) : detailsContext = detailsContext ?? Object();

  List<ProductSummaryEntity> get products => page?.collection ?? const [];
  int get lastPage => page?.actualPage ?? 0;
  int get pageSize => page?.recordsByPage ?? 30;
  int? get totalRecords => page?.totalRecords;
  bool get hasMore => page?.hasMore ?? false;
  ProductSearchPermissionsEntity? get permissions => page?.permissions;
  bool get isLoading => loadingPage != null;
  bool get isRefreshing => loadingPage == 1 && page != null;
  Object? get incrementalError => page == null ? null : error;

  ProductSummaryEntity? get singleMatch {
    if (isLoading ||
        error != null ||
        hasMore ||
        products.length != 1 ||
        (totalRecords != null && totalRecords != 1)) {
      return null;
    }
    return products.single;
  }

  static bool accessDenied(Object error) {
    // HttpAdapter currently throws the factory references on 401 and 403.
    if (error == HttpError.unauthorized || error == HttpError.forbidden) {
      return true;
    }
    final failure = switch (error) {
      HttpError() => error.failure,
      BsError() => error.failure,
      _ => null,
    };
    return failure == CoreFailure.httpUnauthorized ||
        failure == CoreFailure.httpForbidden ||
        failure == CoreFailure.invalidSession;
  }
}
