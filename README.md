# Flutter Biometric Kit

Library Flutter untuk autentikasi biometrik (fingerprint, Face ID) dengan penanganan error yang lengkap.

## Fitur

- Cek ketersediaan sensor biometrik
- Dapatkan daftar jenis biometrik yang tersedia
- Autentikasi biometrik dengan pesan kustom
- Penanganan error yang komprehensif dalam Bahasa Indonesia
- Support Android dan iOS

## Instalasi

Tambahkan ke `pubspec.yaml`:

```yaml
dependencies:
  flutter_biometric_kit: ^1.0.0
```

## Setup Android

Tambahkan permission di `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.USE_FINGERPRINT"/>
```

Tambahkan attribute di `<application>`:

```xml
<application
    android:allowBackup="false"
    ...>
```

## Setup iOS

Tambahkan di `ios/Runner/Info.plist`:

```xml
<key>NSFaceIDUsageDescription</key>
<string>Kami menggunakan Face ID untuk verifikasi identitas Anda</string>
```

## Usage

### Import

```dart
import 'package:flutter_biometric_kit/flutter_biometric_kit.dart';
```

### Inisialisasi

```dart
final biometricService = BiometricService();
```

### Cek Ketersediaan Biometrik

```dart
final bool isAvailable = await biometricService.isBiometricAvailable();
```

### Dapatkan Jenis Biometrik

```dart
final List<BiometricType> types = await biometricService.getAvailableBiometrics();

// types bisa berisi:
// - BiometricType.fingerprint (Android fingerprint / iOS Touch ID)
// - BiometricType.face (Android face / iOS Face ID)
// - BiometricType.weak (Android 2D face)
// - BiometricType.strong (Android fingerprint/iris)
```

### Autentikasi Biometrik

```dart
try {
  final bool result = await biometricService.authenticate(
    reason: 'Verifikasi identitas Anda untuk melanjutkan',
  );

  if (result) {
    // Autentikasi berhasil
  }
} on BiometricException catch (e) {
  // Tangani error berdasarkan kode
  switch (e.code) {
    case BiometricErrorCode.noBiometricHardware:
      // Device tidak support biometrik
      print(e.userMessage);
      break;
    case BiometricErrorCode.notEnrolled:
      // Belum ada biometrik terdaftar
      print(e.userMessage);
      break;
    case BiometricErrorCode.userCanceled:
      // User membatalkan
      print(e.userMessage);
      break;
    case BiometricErrorCode.biometricLockout:
      // Biometrik dikunci
      print(e.userMessage);
      break;
    default:
      // Error lainnya
      print(e.userMessage);
  }
}
```

### Helper Properties pada BiometricException

```dart
try {
  await biometricService.authenticate();
} on BiometricException catch (e) {
  // Cek apakah bisa retry
  if (e.isRetryable) {
    // Tampilkan tombol "Coba Lagi"
  }

  // Cek apakah perlu buka pengaturan
  if (e.requiresSettings) {
    // Tampilkan tombol "Buka Pengaturan"
  }

  // Cek apakah perlu fallback ke password
  if (e.requiresFallback) {
    // Tampilkan opsi password/PIN
  }
}
```

### Hentikan Autentikasi

```dart
await biometricService.stopAuthentication();
```

## Error Codes

| Code | Keterangan |
|------|------------|
| `noBiometricHardware` | Device tidak memiliki sensor biometrik |
| `notEnrolled` | Belum ada biometrik terdaftar |
| `temporaryLockout` | Terlalu banyak percobaan gagal (sementara) |
| `biometricLockout` | Biometrik dikunci (butuh PIN/password) |
| `userCanceled` | User membatalkan autentikasi |
| `systemCanceled` | Autentikasi dibatalkan oleh sistem |
| `unknown` | Error tidak diketahui |

## Contoh Lengkap

```dart
import 'package:flutter/material.dart';
import 'package:flutter_biometric_kit/flutter_biometric_kit.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _biometricService = BiometricService();
  bool _isLoading = false;

  Future<void> _authenticate() async {
    setState(() => _isLoading = true);

    try {
      final bool result = await _biometricService.authenticate(
        reason: 'Verifikasi identitas Anda untuk melanjutkan',
      );

      if (result) {
        _showSuccessDialog();
      }
    } on BiometricException catch (e) {
      _showErrorDialog(e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Berhasil'),
        content: Text('Autentikasi biometrik berhasil.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BiometricException e) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Gagal'),
        content: Text(e.userMessage),
        actions: [
          if (e.isRetryable)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _authenticate();
              },
              child: Text('Coba Lagi'),
            ),
          if (e.requiresSettings)
            TextButton(
              onPressed: () {
                // Buka settings
              },
              child: Text('Buka Pengaturan'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: _isLoading ? null : _authenticate,
          child: _isLoading
              ? CircularProgressIndicator()
              : Text('Verifikasi Biometrik'),
        ),
      ),
    );
  }
}
```

## Lisensi

MIT License
