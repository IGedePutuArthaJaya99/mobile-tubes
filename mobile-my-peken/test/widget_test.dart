import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_my_peken/app/app_scope.dart';
import 'package:mobile_my_peken/app/my_peken_app.dart';
import 'package:mobile_my_peken/core/utils/formatters.dart';
import 'package:mobile_my_peken/core/utils/image_picker_helper.dart';
import 'package:mobile_my_peken/features/buyer/cart/models/cart_item.dart';
import 'package:mobile_my_peken/features/buyer/cart/state/cart_state.dart';
import 'package:mobile_my_peken/features/products/models/product_model.dart';
import 'package:mobile_my_peken/features/products/state/product_state.dart';
import 'package:mobile_my_peken/features/seller/kyc/models/kyc_submission.dart';
import 'package:mobile_my_peken/features/seller/kyc/screens/kyc_verification_screen.dart';
import 'package:mobile_my_peken/features/seller/kyc/state/kyc_state.dart';
import 'package:mobile_my_peken/features/wallet/state/wallet_state.dart';

void main() {
  group('Formatters & Validators', () {
    test('formatRupiah formats Indonesian currency cleanly', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(75000), 'Rp75.000');
      expect(formatRupiah(1250000, prefix: '+ '), '+ Rp1.250.000');
    });

    test('validates Indonesian phone & email', () {
      expect(isValidIndoPhone('081234567890'), isTrue);
      expect(isValidIndoPhone('12345'), isFalse);
      expect(isValidEmail('made@mail.com'), isTrue);
      expect(isValidEmail('invalid-email'), isFalse);
    });
  });

  group('Modular States', () {
    test('CartState enforces single-seller cart rule', () {
      final cart = CartState();
      const first = CartItem(
        key: '1-reg',
        productId: '1',
        title: 'Kopi Kintamani',
        thumbnail: 'assets/images/products/1g.png',
        unitPrice: 75000,
        qty: 2,
        storeName: 'Toko A',
      );
      const otherStore = CartItem(
        key: '3-std',
        productId: '3',
        title: 'Lulur Boreh',
        thumbnail: 'assets/images/products/3b.png',
        unitPrice: 45000,
        qty: 1,
        storeName: 'Toko B',
      );

      expect(cart.add(first), isTrue);
      expect(cart.totalPrice, 150000);
      expect(cart.add(otherStore), isFalse);
      expect(cart.add(otherStore, replaceStore: true), isTrue);
      expect(cart.items.length, 1);
      expect(cart.totalPrice, 45000);
    });

    test('WalletState validates buyer & seller withdrawals and expenses', () {
      final wallet = WalletState();
      final initialBuyer = wallet.buyerBalance;
      final failShortRek = wallet.withdrawBuyer(
        amount: 50000,
        bankName: 'Bank BCA',
        accountNumber: '12345',
      );
      expect(failShortRek, isNotNull);
      expect(wallet.buyerBalance, initialBuyer);
      expect(wallet.buyerWithdrawals.first.status, 'gagal');

      final okBuyer = wallet.withdrawBuyer(
        amount: 50000,
        bankName: 'Bank BCA',
        accountNumber: '1234567890',
      );
      expect(okBuyer, isNull);
      expect(wallet.buyerBalance, initialBuyer - 50000);

      final initialSeller = wallet.sellerBalance;
      expect(
        wallet.withdrawSeller(amount: 10000, bankName: 'BCA', accountNumber: '12345678'),
        isNotNull,
      );
      expect(
        wallet.withdrawSeller(amount: 100000, bankName: 'BCA', accountNumber: '12345678'),
        isNull,
      );
      expect(wallet.sellerBalance, initialSeller - 100000);

      wallet.addExpense(date: '2026-12-10', note: 'Beli lakban', amount: 50000);
      expect(wallet.sellerBalance, initialSeller - 150000);
    });

    test('ProductState supports CRUD, hide toggle, and uploaded image bytes', () {
      final state = ProductState();
      final before = state.items.length;
      final bytes = Uint8List.fromList([1, 2, 3]);
      state.add(
        Product(
          id: 'p-test',
          title: 'Pie Susu Bali',
          description: 'Oleh-oleh khas Bali',
          category: 'groceries',
          price: 35000,
          thumbnailBytes: bytes,
        ),
      );
      expect(state.items.length, before + 1);
      expect(state.findById('p-test')?.thumbnailBytes, bytes);

      state.toggleHidden('p-test');
      expect(state.findById('p-test')?.isHidden, isTrue);

      state.delete('p-test');
      expect(state.findById('p-test'), isNull);
    });

    test('KycState transitions pending -> approved -> draft -> reset', () {
      final kyc = KycState();
      final dummyImg = PickedImageData(
        bytes: Uint8List.fromList([0, 1, 2]),
        fileName: 'ktp.png',
      );
      kyc.submit(
        KycSubmission(
          namaToko: 'Warung Bali',
          nomorTelepon: '081234567890',
          deskripsiToko: 'Menjual aneka produk pasar segar Bali',
          nik: '5171011234567890',
          bank: 'Bank BPD Bali',
          nomorRekening: '1234567890',
          namaPemilik: 'Made Putra',
          kabupaten: 'Denpasar',
          alamatLengkap: 'Jl. Teuku Umar No. 10 Denpasar',
          logoImage: dummyImg,
          ktpImage: dummyImg,
          selfieImage: dummyImg,
        ),
      );
      expect(kyc.submission?.status, KycStatus.pending);
      expect(kyc.storeName, 'Warung Bali');

      kyc.approveSimulation();
      expect(kyc.submission?.status, KycStatus.approved);

      kyc.reopenForm();
      expect(kyc.submission?.status, KycStatus.draft);
      expect(kyc.submission?.ktpImage?.fileName, 'ktp.png');

      kyc.reset();
      expect(kyc.submission, isNull);
    });
  });

  group('UI Widget & Layout Audit', () {
    testWidgets('Renders all Buyer & Seller tabs cleanly on mobile viewport', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyPekenApp());
      expect(find.text('MyPeken'), findsOneWidget);
      expect(find.text('Kopi Arabika Kintamani 250g'), findsOneWidget);

      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();
      expect(find.text('Saldo Kamu'), findsOneWidget);

      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Buka Toko Gratis (KYC)'), findsOneWidget);

      await tester.tap(find.text('Buka Toko Gratis (KYC)'));
      await tester.pumpAndSettle();
      expect(find.text('Unggah Logo Toko'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beralih ke Dashboard Penjual'));
      await tester.pumpAndSettle();
      expect(find.text('Penting Hari Ini'), findsOneWidget);

      await tester.tap(find.text('Etalase'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Produk'), findsOneWidget);

      await tester.tap(find.text('Tambah Produk'));
      await tester.pumpAndSettle();
      expect(find.text('Unggah Foto Produk (Opsional)'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dompet'));
      await tester.pumpAndSettle();
      expect(find.text('Saldo Toko Kamu'), findsOneWidget);

      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(find.text('Sakamoto-san'), findsOneWidget);
    });

    testWidgets('KycVerificationScreen shows Pending Admin then Approved state', (tester) async {
      final controllers = AppControllers();
      controllers.kyc.submit(
        const KycSubmission(
          namaToko: 'Kopi Kintamani Jaya',
          nomorTelepon: '081234567890',
          deskripsiToko: 'Roastery kopi lokal Kintamani',
          nik: '5171011234567890',
          bank: 'Bank BPD Bali',
          nomorRekening: '1234567890',
          namaPemilik: 'Putu Gede',
          kabupaten: 'Badung',
          alamatLengkap: 'Jl. Sunset Road No. 88 Badung',
        ),
      );
      addTearDown(controllers.dispose);

      await tester.pumpWidget(
        AppScope(
          controllers: controllers,
          child: const MaterialApp(home: KycVerificationScreen()),
        ),
      );
      expect(find.text('Menunggu Persetujuan Admin'), findsOneWidget);
      expect(find.text('Simulasikan Persetujuan Admin'), findsOneWidget);

      await tester.tap(find.text('Simulasikan Persetujuan Admin'));
      await tester.pumpAndSettle();
      expect(find.text('Pengajuan Toko Disetujui & Aktif'), findsOneWidget);
      expect(find.text('Buka Dashboard Seller'), findsOneWidget);
    });
  });
}
