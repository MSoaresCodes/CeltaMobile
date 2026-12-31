import 'dart:convert';

import 'package:equatable/equatable.dart';

class EcRequestParams extends Equatable {
  final String workingUrl;
  final String user;
  final String accessKey;
  final String? crossIdentity;
  final int actualPage;
  final int recordsByPage;

  const EcRequestParams({
    required this.workingUrl,
    required this.user,
    required this.accessKey,
    this.crossIdentity,
    int? actualPage,
    int? recordsByPage,
  }) : actualPage = actualPage ?? 1,
       recordsByPage = recordsByPage ?? 50;

  @override
  List<Object?> get props => [
    workingUrl,
    user,
    accessKey,
    crossIdentity,
    actualPage,
    recordsByPage,
  ];

  EcRequestParams forPage(int page) => EcRequestParams(
    workingUrl: workingUrl,
    user: user,
    accessKey: accessKey,
    crossIdentity: crossIdentity,
    actualPage: page,
    recordsByPage: recordsByPage,
  );

  Map<String, dynamic> toMap() {
    return {'ActualPage': actualPage, 'RecordsByPage': recordsByPage};
  }

  Map<String, String> toHeaders() {
    return {
      'user': user,
      'accessKey': accessKey,
      // ERP's encrypted XML can contain non-ASCII delimiters and line breaks.
      if (crossIdentity?.isNotEmpty ?? false)
        'crossIdentity': base64Encode(utf8.encode(crossIdentity!)),
    };
  }

  @override
  bool get stringify => false;
}
