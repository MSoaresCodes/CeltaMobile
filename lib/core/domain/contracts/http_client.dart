import 'package:celta_inventario/core/domain/contracts/contracts.dart';

abstract class HttpClient {
  Future<dynamic> request({
    required String url,
    required String method,
    dynamic body,
    Map? headers,
    bool? addDefaultHeaders,
    bool? decodeBody,
    CancelToken? cancelToken,
  });

  /// Returns the HTTP status and raw body, including for non-2xx responses.
  /// A null result means the cancellation token was cancelled. Cancellation
  /// does not guarantee that the server stopped processing the request.
  Future<HttpStatusResponse?> requestWithStatus({
    required String url,
    required String method,
    dynamic body,
    Map? headers,
    bool? addDefaultHeaders,
    CancelToken? cancelToken,
  });
}
