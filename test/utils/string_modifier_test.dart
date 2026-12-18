import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringModifier - toBrazilianNumber', () {
    test(
      'should respect decimalHouses when showDecimalUntilLastNumber is true (User Reported Bug)',
      () {
        expect("0.100000000000009".toBrl(3, true), "0,1");
        expect("0,100000000000009".toBrl(3, true), "0,1");
      },
    );

    test('should handle standard English inputs correctly', () {
      expect("1234.567".toBrl(), "1.234,57");
      expect("1000".toBrl(2, true), "1.000");
      expect("1000.5".toBrl(2, true), "1.000,5");
      expect("1000.5".toBrl(), "1.000,50");
    });

    test('should handle standard Portuguese inputs correctly', () {
      expect("1234,567".toBrl(), "1.234,57");
      expect("1000,5".toBrl(2, true), "1.000,5");
    });
    test(
      'Should convert the value 0.395 to 0,39 when 2 decimals are requested',
      () {
        expect("0.395".toBrl(), "0,39");
      },
    );

    test('should handle large numbers correctly', () {
      expect("1000000.123".toBrl(), "1.000.000,12");
    });

    test('should handle edge cases and invalid inputs correctly', () {
      expect("invalid".toBrl(), "invalid");
      expect("1.234.567,89".toBrl(), "1.234.567,89");
    });
  });

  group('StringModifier - formatBreakLines', () {
    test(
      'should replace literal backslash-r-backslash-n and backslash-n with actual newlines',
      () {
        expect(r"Hello\r\nWorld".formatBreakLines(), "Hello\nWorld");
        expect(r"Hello\nWorld".formatBreakLines(), "Hello\nWorld");
      },
    );

    test(
      'should replace actual carriage return and newline characters with a standard newline',
      () {
        expect("Hello\r\nWorld".formatBreakLines(), "Hello\nWorld");
        expect("Hello\rWorld".formatBreakLines(), "Hello\nWorld");
      },
    );

    test('should handle a mix of literal and actual line break sequences', () {
      const input = "First line\\r\\nSecond line\nThird line\\nFourth line";
      expect(
        input.formatBreakLines(),
        "First line\nSecond line\nThird line\nFourth line",
      );
    });

    test('should leave string without line breaks unchanged', () {
      expect("Hello World".formatBreakLines(), "Hello World");
    });
  });

  test(
    'parse accepts cents and basis points without floating point rounding',
    () {
      expect('0'.toHundredths(), 0);
      expect('2,5'.toHundredths(), 250);
      expect(' 41.90 '.toHundredths(), 4190);
      expect('0,01'.toHundredths(), 1);
    },
  );

  test('parse rejects malformed amounts and unsupported precision', () {
    for (final input in [
      '',
      '-1',
      '1.234',
      '1,001',
      '1,2.3',
      '1e2',
      'NaN',
      '999999999999999999999999',
    ]) {
      expect(input.toHundredths(), isNull, reason: input);
    }
  });

  test('format retains two decimals and round trips integer amounts', () {
    expect(1.formatHundredths(), '0.01');
    expect(100.formatHundredths(), '1.00');
    for (final value in [0, 10, 101, 4190, 99999999]) {
      expect(value.formatHundredths().toHundredths(), value);
    }
  });
}
