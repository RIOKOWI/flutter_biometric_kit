import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_biometric_kit/flutter_biometric_kit.dart';

void main() {
  group('BiometricException', () {
    group('constructor', () {
      test('should create exception with all required fields', () {
        final exception = BiometricException(
          code: BiometricErrorCode.noBiometricHardware,
          message: 'Device tidak support biometrik',
          userMessage: 'Perangkat Anda tidak memiliki sensor biometrik.',
        );

        expect(exception.code, BiometricErrorCode.noBiometricHardware);
        expect(exception.message, 'Device tidak support biometrik');
        expect(exception.userMessage,
            'Perangkat Anda tidak memiliki sensor biometrik.');
      });
    });

    group('isRetryable', () {
      test('should return true for userCanceled', () {
        final exception = BiometricException(
          code: BiometricErrorCode.userCanceled,
          message: 'User membatalkan',
          userMessage: 'Autentikasi dibatalkan.',
        );

        expect(exception.isRetryable, true);
      });

      test('should return true for systemCanceled', () {
        final exception = BiometricException(
          code: BiometricErrorCode.systemCanceled,
          message: 'Sistem membatalkan',
          userMessage: 'Autentikasi dibatalkan oleh sistem.',
        );

        expect(exception.isRetryable, true);
      });

      test('should return true for unknown', () {
        final exception = BiometricException(
          code: BiometricErrorCode.unknown,
          message: 'Error tidak diketahui',
          userMessage: 'Terjadi kesalahan.',
        );

        expect(exception.isRetryable, true);
      });

      test('should return false for noBiometricHardware', () {
        final exception = BiometricException(
          code: BiometricErrorCode.noBiometricHardware,
          message: 'No hardware',
          userMessage: 'No hardware.',
        );

        expect(exception.isRetryable, false);
      });

      test('should return false for notEnrolled', () {
        final exception = BiometricException(
          code: BiometricErrorCode.notEnrolled,
          message: 'Not enrolled',
          userMessage: 'Not enrolled.',
        );

        expect(exception.isRetryable, false);
      });

      test('should return false for temporaryLockout', () {
        final exception = BiometricException(
          code: BiometricErrorCode.temporaryLockout,
          message: 'Temporary lockout',
          userMessage: 'Terlalu banyak percobaan.',
        );

        expect(exception.isRetryable, false);
      });

      test('should return false for biometricLockout', () {
        final exception = BiometricException(
          code: BiometricErrorCode.biometricLockout,
          message: 'Biometric lockout',
          userMessage: 'Biometrik dikunci.',
        );

        expect(exception.isRetryable, false);
      });
    });

    group('requiresSettings', () {
      test('should return true for notEnrolled', () {
        final exception = BiometricException(
          code: BiometricErrorCode.notEnrolled,
          message: 'Not enrolled',
          userMessage: 'Belum ada biometrik tersimpan.',
        );

        expect(exception.requiresSettings, true);
      });

      test('should return false for other error codes', () {
        for (final code in BiometricErrorCode.values) {
          if (code == BiometricErrorCode.notEnrolled) continue;

          final exception = BiometricException(
            code: code,
            message: 'Test message',
            userMessage: 'Test user message.',
          );

          expect(exception.requiresSettings, false,
              reason: 'requiresSettings should be false for $code');
        }
      });
    });

    group('requiresFallback', () {
      test('should return true for noBiometricHardware', () {
        final exception = BiometricException(
          code: BiometricErrorCode.noBiometricHardware,
          message: 'No hardware',
          userMessage: 'No hardware.',
        );

        expect(exception.requiresFallback, true);
      });

      test('should return true for biometricLockout', () {
        final exception = BiometricException(
          code: BiometricErrorCode.biometricLockout,
          message: 'Biometric lockout',
          userMessage: 'Biometrik dikunci.',
        );

        expect(exception.requiresFallback, true);
      });

      test('should return false for other error codes', () {
        for (final code in BiometricErrorCode.values) {
          if (code == BiometricErrorCode.noBiometricHardware ||
              code == BiometricErrorCode.biometricLockout) continue;

          final exception = BiometricException(
            code: code,
            message: 'Test message',
            userMessage: 'Test user message.',
          );

          expect(exception.requiresFallback, false,
              reason: 'requiresFallback should be false for $code');
        }
      });
    });

    group('toString', () {
      test('should return formatted string with code and message', () {
        final exception = BiometricException(
          code: BiometricErrorCode.userCanceled,
          message: 'User cancelled authentication',
          userMessage: 'Autentikasi dibatalkan.',
        );

        expect(
            exception.toString(),
            'BiometricException(BiometricErrorCode.userCanceled): '
                'User cancelled authentication');
      });
    });

    group('BiometricErrorCode enum', () {
      test('should contain all expected error codes', () {
        final expectedCodes = [
          BiometricErrorCode.noBiometricHardware,
          BiometricErrorCode.notEnrolled,
          BiometricErrorCode.temporaryLockout,
          BiometricErrorCode.biometricLockout,
          BiometricErrorCode.userCanceled,
          BiometricErrorCode.systemCanceled,
          BiometricErrorCode.unknown,
        ];

        expect(BiometricErrorCode.values, expectedCodes);
      });
    });
  });
}
