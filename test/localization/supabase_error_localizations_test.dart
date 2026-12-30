import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/localization/localization.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));
  final en = lookupAppLocalizations(const Locale('en'));
  for (final translations in [pt, en]) {
    test(
      'Supabase codes preserve localized messages in ${translations.localeName}',
      () {
        String parse(String code, String message, {String? details}) =>
            parseErrorMessage(
              SupabaseServiceException(
                code: code,
                message: message,
                details: details,
              ),
              translations: translations,
            );
        expect(
          parse('23505', 'conflict', details: 'existing id'),
          translations.duplicateDataDetails('existing id'),
        );
        expect(
          parse('invalid_credentials', 'access denied'),
          translations.invalidLoginCredentialsCheckYourEmailAndPassword,
        );
        expect(
          parse('request_timeout', 'expired'),
          translations.requestTimedOutPleaseTryAgain,
        );
        expect(
          parse('authentication_error', 'Invalid login credentials'),
          translations.invalidLoginCredentialsCheckYourEmailAndPassword,
        );
        expect(
          parse('database_error', 'duplicate key value', details: 'sku'),
          translations.duplicateDataDetails('sku'),
        );
        expect(parse('storage_error', 'missing file'), 'missing file');
      },
    );
  }
}
