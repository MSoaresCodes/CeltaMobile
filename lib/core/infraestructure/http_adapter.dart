import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart';

class HttpAdapter implements HttpClient {
  final Client client;

  HttpAdapter(this.client);

  @override
  Future<dynamic> request({
    required String url,
    required String method,
    dynamic body,
    Map? headers,
    bool? addDefaultHeaders = true,
    bool? decodeBody = true,
    CancelToken? cancelToken,
  }) async {
    final response = await _send(
      url: url,
      method: method,
      body: body,
      headers: headers,
      addDefaultHeaders: addDefaultHeaders,
      cancelToken: cancelToken,
    );
    if (response == null || cancelToken?.isCancelled == true) return null;
    return _handleResponse(response, decodeBody);
  }

  @override
  Future<HttpStatusResponse?> requestWithStatus({
    required String url,
    required String method,
    dynamic body,
    Map? headers,
    bool? addDefaultHeaders = true,
    CancelToken? cancelToken,
  }) async {
    final response = await _send(
      url: url,
      method: method,
      body: body,
      headers: headers,
      addDefaultHeaders: addDefaultHeaders,
      cancelToken: cancelToken,
    );
    if (response == null || cancelToken?.isCancelled == true) return null;
    return HttpStatusResponse(
      statusCode: response.statusCode,
      body: response.body,
    );
  }

  Future<Response?> _send({
    required String url,
    required String method,
    required dynamic body,
    required Map? headers,
    required bool? addDefaultHeaders,
    required CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) return null;
    if (!const {'post', 'get', 'delete', 'put'}.contains(method)) {
      throw ArgumentError.value(method, 'method', 'Unsupported HTTP method');
    }

    final defaultHeaders = headers?.cast<String, String>() ?? {};
    if (addDefaultHeaders == true) {
      defaultHeaders.addAll({
        'content-type': 'application/json',
        'accept': 'application/json',
      });
    }

    final jsonBody = body != null ? jsonEncode(body) : null;
    try {
      String appliedUrl = url;

      const useLocalApi = bool.fromEnvironment('USE_LOCAL_API');
      const localApiHost = String.fromEnvironment('LOCAL_API_HOST');
      if (kDebugMode && useLocalApi && localApiHost.isNotEmpty) {
        appliedUrl = url.replaceFirstMapped(
          RegExp(r'(https?://)[^/]+/api'),
          (match) => '${match[1]}$localApiHost',
        );
      }

      final Future<Response> futureResponse;
      if (method == 'post') {
        futureResponse = client.post(
          Uri.parse(appliedUrl),
          headers: defaultHeaders,
          body: jsonBody,
        );
      } else if (method == 'get') {
        futureResponse = client.get(
          Uri.parse(appliedUrl),
          headers: defaultHeaders,
        );
      } else if (method == 'delete') {
        futureResponse = client.delete(
          Uri.parse(appliedUrl),
          headers: defaultHeaders,
        );
      } else {
        futureResponse = client.put(
          Uri.parse(appliedUrl),
          headers: defaultHeaders,
          body: jsonBody,
        );
      }

      final response = await futureResponse.timeout(const Duration(minutes: 5));
      return cancelToken?.isCancelled == true ? null : response;
    } catch (error) {
      if (cancelToken?.isCancelled == true) return null;
      debugPrint(error.runtimeType.toString());
      throw HttpError.serverError;
    }
  }

  dynamic _handleResponse(Response response, bool? decodeBody) {
    switch (response.statusCode) {
      case 200:
        if (decodeBody != true) return response.body;
        if (response.body.isEmpty) return null;

        return jsonDecode(response.body);
      case 204:
        return null;
      case 400:
        throw response.body.isNotEmpty
            ? ApiError(response.body)
            : HttpError.badRequest;
      case 401:
        throw HttpError.unauthorized;
      case 403:
        throw HttpError.forbidden;
      case 404:
        throw HttpError.notFound;
      default:
        throw HttpError.serverError;
    }
  }
}
