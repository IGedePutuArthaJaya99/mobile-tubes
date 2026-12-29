import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobile_my_peken/app/app_scope.dart';
import 'package:mobile_my_peken/core/utils/auth_errors.dart';
import 'package:mobile_my_peken/features/auth/models/user_account.dart';
import 'package:mobile_my_peken/features/auth/screens/auth_screen.dart';

void main() {
  group('UserAccount', () {
    test('toMap tidak pernah menulis password plaintext', () {
      final account = UserAccount(
        id: 'uid-1',
        username: 'Budi_Santoso',
        email: 'budi@mail.com',
        phone: '081234567890',
        provider: 'password',
      );
      final map = account.toMap();
      expect(map.containsKey('password'), isFalse);
      expect(map['usernameLower'], 'budi_santoso');
      expect(map['email'], 'budi@mail.com');
      expect(map['provider'], 'password');
    });

    test('fromMap membaca profil Google & status suspend', () {
      final account = UserAccount.fromMap(
        {
          'username': 'made',
          'email': 'made@mail.com',
          'photoUrl': 'https://example.com/photo.jpg',
          'provider': 'google',
          'isSeller': true,
          'status': 'suspended',
          'suspendReason': 'Pelanggaran',
        },
        id: 'uid-2',
      );
      expect(account.id, 'uid-2');
      expect(account.isGoogleAccount, isTrue);
      expect(account.photoUrl, 'https://example.com/photo.jpg');
      expect(account.isSeller, isTrue);
      expect(account.isSuspended, isTrue);
      expect(account.suspendReason, 'Pelanggaran');
    });
  });

  group('authErrorMessage', () {
    test('memetakan error Firebase Auth ke pesan Indonesia', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'wrong-password')),
        'Email atau password salah.',
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'email-already-in-use')),
        contains('Email sudah terdaftar'),
      );
      expect(
        authErrorMessage(
          FirebaseAuthException(code: 'account-exists-with-different-credential'),
        ),
        contains('tautkan Google'),
      );
    });

    test('memetakan error konfigurasi Google Sign-In', () {
      expect(
        authErrorMessage(
          const GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError),
        ),
        contains('SHA-1'),
      );
    });

    test('memetakan error Firestore permission-denied', () {
      expect(
        authErrorMessage(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied')),
        'Akses database ditolak. Hubungi Admin MyPeken.',
      );
    });
  });

  group('AuthScreen', () {
    testWidgets('menampilkan form Email/Password & tombol Google lalu bisa toggle daftar',
        (tester) async {
      final controllers = AppControllers();
      addTearDown(controllers.dispose);
      await tester.pumpWidget(
        AppScope(
          controllers: controllers,
          child: const MaterialApp(home: AuthScreen()),
        ),
      );

      expect(find.text('Masuk ke MyPeken'), findsOneWidget);
      expect(find.text('Email *'), findsOneWidget);
      expect(find.text('Password *'), findsOneWidget);
      expect(find.text('Lanjutkan dengan Google'), findsOneWidget);
      expect(find.text('Username *'), findsNothing);

      await tester.tap(find.text('Daftar'));
      await tester.pump();

      expect(find.text('Daftar Sekarang'), findsOneWidget);
      expect(find.text('Username *'), findsOneWidget);
      expect(find.text('Nomor Telepon *'), findsOneWidget);
      expect(find.text('Email *'), findsOneWidget);
    });

    testWidgets('validasi email dan password sebelum submit', (tester) async {
      final controllers = AppControllers();
      addTearDown(controllers.dispose);
      await tester.pumpWidget(
        AppScope(
          controllers: controllers,
          child: const MaterialApp(home: AuthScreen()),
        ),
      );

      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.at(0), 'bukan-email');
      await tester.tap(find.text('Masuk').last);
      await tester.pump();

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(find.text('Belum diisi.'), findsOneWidget);
    });
  });
}
