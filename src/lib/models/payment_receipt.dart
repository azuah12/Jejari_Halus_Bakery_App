class PaymentReceipt {
  const PaymentReceipt({
    required this.path,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
  });

  static const int maxSizeBytes = 5000000;

  final String path;
  final String fileName;
  final String? mimeType;
  final int sizeBytes;

  String get fileType => fileName.split('.').last.toLowerCase();

  bool get isLocallyValid =>
      validationError(
        fileName: fileName,
        mimeType: mimeType,
        sizeBytes: sizeBytes,
      ) ==
      null;

  static String? validationError({
    required String fileName,
    required int sizeBytes,
    String? mimeType,
  }) {
    final extensionSeparator = fileName.lastIndexOf('.');
    if (extensionSeparator <= 0 || extensionSeparator == fileName.length - 1) {
      return 'Only JPG and PNG images are allowed.';
    }

    final extension = fileName.substring(extensionSeparator + 1).toLowerCase();
    if (!const {'jpg', 'jpeg', 'png'}.contains(extension)) {
      return 'Only JPG and PNG images are allowed.';
    }

    final normalizedMimeType = mimeType?.split(';').first.trim().toLowerCase();
    final expectedMimeType = extension == 'png' ? 'image/png' : 'image/jpeg';
    if (normalizedMimeType != null && normalizedMimeType != expectedMimeType) {
      return 'Only JPG and PNG images are allowed.';
    }

    if (sizeBytes <= 0) return 'The selected receipt is empty.';
    if (sizeBytes > maxSizeBytes) {
      return 'File size must not exceed 5 MB.';
    }
    return null;
  }
}
