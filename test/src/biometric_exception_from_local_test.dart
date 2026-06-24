import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_biometric_kit/flutter_biometric_kit.dart';

void main() {
  group('BiometricException.fromLocalAuthException', () {
    test('should convert noBiometricHardware correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.noBiometricHardware,
        description: 'No biometric hardware available',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.noBiometricHardware);
      expect(exception.message,
          'noBiometricHardware: No biometric hardware available');
      expect(
          exception.userMessage, 'Perangkat tidak memiliki sensor biometrik.');
    });

    test('should convert noBiometricsEnrolled correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.noBiometricsEnrolled,
        description: 'No biometrics enrolled',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.notEnrolled);
      expect(exception.message, 'biometricNotEnrolled: No biometrics enrolled');
      expect(exception.userMessage, contains('Belum ada sidik jari'));
    });

    test('should convert temporaryLockout correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.temporaryLockout,
        description: 'Too many attempts',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.temporaryLockout);
      expect(exception.message, 'temporaryLockout: Too many attempts');
      expect(exception.userMessage,
          'Terlalu banyak percobaan gagal. Tunggu lalu coba lagi.');
    });

    test('should convert biometricLockout correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.biometricLockout,
        description: 'Biometric is locked',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.biometricLockout);
      expect(exception.message, 'biometricLockout: Biometric is locked');
      expect(exception.userMessage, contains('Buka kunci perangkat'));
    });

    test('should convert userCanceled correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.userCanceled,
        description: 'User pressed cancel',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.userCanceled);
      expect(exception.message, 'userCanceled: User pressed cancel');
      expect(exception.userMessage, 'Autentikasi dibatalkan.');
    });

    test('should convert systemCanceled correctly', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.systemCanceled,
        description: 'System cancelled',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.systemCanceled);
      expect(exception.message, 'systemCanceled: System cancelled');
      expect(exception.userMessage, 'Autentikasi dibatalkan oleh sistem.');
    });

    test('should convert unknown code to unknown error', () {
      // Use unknownError which is not explicitly mapped
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.unknownError,
        description: 'Custom error description',
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.unknown);
      expect(exception.message,
          'unknown [LocalAuthExceptionCode.unknownError]: Custom error description');
      expect(exception.userMessage,
          'Terjadi kesalahan tidak terduga. Silakan coba lagi.');
    });

    test('should handle null description gracefully', () {
      final localAuthException = LocalAuthException(
        code: LocalAuthExceptionCode.noBiometricHardware,
        description: null,
      );

      final exception =
          BiometricException.fromLocalAuthException(localAuthException);

      expect(exception.code, BiometricErrorCode.noBiometricHardware);
      expect(exception.message, 'noBiometricHardware: -');
      expect(exception.userMessage,
          'Perangkat tidak memiliki sensor biometrik.');
    });
  });

  group('BiometricException edge cases', () {
    test('notEnrolled should be retryable via isRetryable', () {
      final exception = BiometricException(
        code: BiometricErrorCode.notEnrolled,
        message: 'Not enrolled',
        userMessage: 'Please enroll biometrics.',
      );

      // notEnrolled is NOT retryable, but requires settings
      expect(exception.isRetryable, false);
      expect(exception.requiresSettings, true);
    });

    test('temporaryLockout should not be retryable', () {
      final exception = BiometricException(
        code: BiometricErrorCode.temporaryLockout,
        message: 'Temporary lockout',
        userMessage: 'Please wait.',
      );

      expect(exception.isRetryable, false);
      expect(exception.requiresFallback, false);
    });
  });
}
