import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/payment_receipt.dart';

void main() {
  group('PaymentReceipt filename validation', () {
    test('rejects names without an extension separator', () {
      for (final fileName in ['png', '.png']) {
        expect(
          PaymentReceipt.validationError(
            fileName: fileName,
            mimeType: 'image/png',
            sizeBytes: 100,
          ),
          isNotNull,
          reason: '$fileName does not have a filename and extension',
        );
      }
    });

    test('accepts an allowed lower-case PNG filename', () {
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.png',
          mimeType: 'image/png',
          sizeBytes: 100,
        ),
        isNull,
      );
    });

    test('accepts an allowed upper-case PNG extension', () {
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.PNG',
          mimeType: 'image/png',
          sizeBytes: 100,
        ),
        isNull,
      );
    });
  });
}
