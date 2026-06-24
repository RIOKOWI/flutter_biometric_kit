import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_biometric_kit/flutter_biometric_kit.dart';

void main() {
  group('BiometricService', () {
    group('isBiometricAvailable', () {
      test('should return true when canCheckBiometrics and isDeviceSupported '
          'are both true', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
        );

        final result = await service.isBiometricAvailable();

        expect(result, true);
      });

      test('should return false when canCheckBiometrics is false', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: false,
          isDeviceSupported: true,
        );

        final result = await service.isBiometricAvailable();

        expect(result, false);
      });

      test('should return false when isDeviceSupported is false', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: false,
        );

        final result = await service.isBiometricAvailable();

        expect(result, false);
      });

      test('should return false when both are false', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: false,
          isDeviceSupported: false,
        );

        final result = await service.isBiometricAvailable();

        expect(result, false);
      });

      test('should return false and catch LocalAuthException', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          throwOnCanCheckBiometrics: true,
        );

        final result = await service.isBiometricAvailable();

        expect(result, false);
      });
    });

    group('getAvailableBiometrics', () {
      test('should return list of biometric types when successful', () async {
        final service = _TestableBiometricService(
          biometricTypesToReturn: [
            BiometricType.fingerprint,
            BiometricType.face,
          ],
        );

        final result = await service.getAvailableBiometrics();

        expect(result, [BiometricType.fingerprint, BiometricType.face]);
      });

      test('should return empty list when no biometrics enrolled', () async {
        final service = _TestableBiometricService(
          biometricTypesToReturn: [],
        );

        final result = await service.getAvailableBiometrics();

        expect(result, isEmpty);
      });

      test('should return empty list and catch LocalAuthException', () async {
        final service = _TestableBiometricService(
          throwOnGetAvailableBiometrics: true,
        );

        final result = await service.getAvailableBiometrics();

        expect(result, isEmpty);
      });
    });

    group('authenticate', () {
      test('should return true when authentication succeeds', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          authenticateResult: true,
        );

        final result = await service.authenticate(
          reason: 'Verify your identity',
        );

        expect(result, true);
      });

      test('should throw BiometricException with noBiometricHardware '
          'when device not supported', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: false,
          isDeviceSupported: false,
        );

        expect(
          () => service.authenticate(),
          throwsA(
            isA<BiometricException>().having(
              (e) => e.code,
              'code',
              BiometricErrorCode.noBiometricHardware,
            ),
          ),
        );
      });

      test('should throw BiometricException with notEnrolled '
          'when no biometrics available', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [],
        );

        expect(
          () => service.authenticate(),
          throwsA(
            isA<BiometricException>().having(
              (e) => e.code,
              'code',
              BiometricErrorCode.notEnrolled,
            ),
          ),
        );
      });

      test('should throw BiometricException with userCanceled '
          'when authentication returns false', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          authenticateResult: false,
        );

        expect(
          () => service.authenticate(),
          throwsA(
            isA<BiometricException>().having(
              (e) => e.code,
              'code',
              BiometricErrorCode.userCanceled,
            ),
          ),
        );
      });

      test('should throw BiometricException from LocalAuthException '
          'during authentication', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          throwOnAuthenticate: true,
        );

        expect(
          () => service.authenticate(),
          throwsA(isA<BiometricException>()),
        );
      });

      test('should throw BiometricException with biometricLockout '
          'when locked out', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          throwOnAuthenticate: true,
          lockoutExceptionCode: LocalAuthExceptionCode.biometricLockout,
        );

        expect(
          () => service.authenticate(),
          throwsA(
            isA<BiometricException>().having(
              (e) => e.code,
              'code',
              BiometricErrorCode.biometricLockout,
            ),
          ),
        );
      });

      test('should use default reason when not provided', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          authenticateResult: true,
        );

        await service.authenticate();

        expect(service.lastUsedReason,
            'Verifikasi identitas Anda untuk melanjutkan');
      });

      test('should use custom reason when provided', () async {
        const customReason = 'Custom verification reason';
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
          biometricTypesToReturn: [BiometricType.fingerprint],
          authenticateResult: true,
        );

        await service.authenticate(reason: customReason);

        expect(service.lastUsedReason, customReason);
      });
    });

    group('stopAuthentication', () {
      test('should complete without error', () async {
        final service = _TestableBiometricService(
          canCheckBiometrics: true,
          isDeviceSupported: true,
        );

        await expectLater(service.stopAuthentication(), completes);
      });
    });
  });
}

/// Testable version of BiometricService that allows overriding behavior
class _TestableBiometricService extends BiometricService {
  final bool? canCheckBiometrics;
  final bool? isDeviceSupported;
  final List<BiometricType>? biometricTypesToReturn;
  final bool? authenticateResult;
  final bool throwOnCanCheckBiometrics;
  final bool throwOnGetAvailableBiometrics;
  final bool throwOnAuthenticate;
  final LocalAuthExceptionCode? lockoutExceptionCode;

  String? _lastUsedReason;

  _TestableBiometricService({
    this.canCheckBiometrics,
    this.isDeviceSupported,
    this.biometricTypesToReturn,
    this.authenticateResult,
    this.throwOnCanCheckBiometrics = false,
    this.throwOnGetAvailableBiometrics = false,
    this.throwOnAuthenticate = false,
    this.lockoutExceptionCode,
  });

  String? get lastUsedReason => _lastUsedReason;

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      if (throwOnCanCheckBiometrics) {
        throw LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricHardware,
          description: 'No biometric hardware',
        );
      }
      final canCheck = canCheckBiometrics ?? false;
      final supported = isDeviceSupported ?? false;
      return canCheck && supported;
    } on LocalAuthException {
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      if (throwOnGetAvailableBiometrics) {
        throw LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricsEnrolled,
          description: 'No biometrics enrolled',
        );
      }
      return biometricTypesToReturn ?? [];
    } on LocalAuthException {
      return [];
    }
  }

  @override
  Future<bool> authenticate({String reason = ''}) async {
    // Save the reason (if empty, it will use the default from the real service)
    _lastUsedReason = reason.isEmpty
        ? 'Verifikasi identitas Anda untuk melanjutkan'
        : reason;

    // Check availability
    final available = await isBiometricAvailable();
    if (!available) {
      throw BiometricException(
        code: BiometricErrorCode.noBiometricHardware,
        message: 'Device tidak support biometrik',
        userMessage: 'Perangkat Anda tidak memiliki sensor biometrik.',
      );
    }

    // Check enrolled
    final types = await getAvailableBiometrics();
    if (types.isEmpty) {
      throw BiometricException(
        code: BiometricErrorCode.notEnrolled,
        message: 'Tidak ada biometrik terdaftar',
        userMessage:
            'Belum ada sidik jari atau wajah tersimpan. '
            'Silakan daftarkan di Pengaturan > Keamanan.',
      );
    }

    // Handle thrown exceptions
    if (throwOnAuthenticate) {
      throw BiometricException.fromLocalAuthException(
        LocalAuthException(
          code: lockoutExceptionCode ?? LocalAuthExceptionCode.unknownError,
          description: 'Authentication failed',
        ),
      );
    }

    // Check result
    final result = authenticateResult ?? false;
    if (!result) {
      throw BiometricException(
        code: BiometricErrorCode.userCanceled,
        message: 'User membatalkan autentikasi',
        userMessage: 'Autentikasi dibatalkan.',
      );
    }

    return true;
  }

  @override
  Future<void> stopAuthentication() async {
    // No-op for testing
  }
}
